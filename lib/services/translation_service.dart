import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Contrato de tradução usado pelas ViewModels (facilita testes sem rede).
abstract interface class Translator {
  Future<String?> translate(String text);
  Future<List<String?>> translateAll(List<String> texts);
}

/// Tradutor que não traduz nada: usado em testes.
class NoopTranslator implements Translator {
  const NoopTranslator();

  @override
  Future<String?> translate(String text) async => null;

  @override
  Future<List<String?>> translateAll(List<String> texts) async =>
      List<String?>.filled(texts.length, null);
}

/// Tradução automática inglês → português pela API pública MyMemory.
///
/// - Sem chave; o limite gratuito é de ~5 mil caracteres por dia por rede.
/// - Cada tradução fica salva no aparelho: rever uma receita não gasta limite.
/// - Se a API falhar ou o limite acabar, devolve `null` e o app mostra o
///   texto original em inglês.
class TranslationService implements Translator {
  TranslationService._({http.Client? client})
    : _client = client ?? http.Client();

  static final TranslationService instance = TranslationService._();

  static const _endpoint = 'https://api.mymemory.translated.net/get';
  static const _cachePrefix = 'mt:en-pt:';

  /// A MyMemory aceita até 500 bytes por pedido; sobra margem para acentos.
  static const _maxChunk = 420;

  final http.Client _client;
  final Map<String, String> _memory = {};
  SharedPreferences? _prefs;
  bool _quotaExhausted = false;

  /// Traduz um texto, preservando as quebras de parágrafo.
  @override
  Future<String?> translate(String text) async {
    final source = text.trim();
    if (source.isEmpty) return text;

    // Cada parágrafo vira uma ou mais frases; todas são pedidas em paralelo.
    final paragraphs = source
        .split(RegExp(r'\r?\n'))
        .map((paragraph) => _chunks(paragraph.trim()).toList())
        .toList();
    final results = await Future.wait([
      for (final chunks in paragraphs) Future.wait(chunks.map(_translateChunk)),
    ]);

    final translated = <String>[];
    for (final parts in results) {
      if (parts.any((part) => part == null)) return null;
      translated.add(parts.join(' '));
    }
    return translated.join('\n');
  }

  /// Traduz uma lista de textos curtos (ex.: nomes de pratos) de uma vez só,
  /// juntando-os em poucos pedidos. A lista devolvida tem o mesmo tamanho;
  /// itens que falharem ficam `null`.
  @override
  Future<List<String?>> translateAll(List<String> texts) async {
    final results = List<String?>.filled(texts.length, null);
    final pending = <int>[];

    for (var i = 0; i < texts.length; i++) {
      final cached = await _cached(texts[i].trim());
      if (cached != null) {
        results[i] = cached;
      } else {
        pending.add(i);
      }
    }

    // Agrupa vários nomes por pedido, separados por quebra de linha.
    var batch = <int>[];
    var batchLength = 0;
    Future<void> flush() async {
      if (batch.isEmpty) return;
      final current = batch;
      batch = [];
      batchLength = 0;

      final joined = current.map((i) => texts[i].trim()).join('\n');
      final response = await _request(joined);
      final lines = response?.split(RegExp(r'\r?\n'));
      if (lines != null && lines.length == current.length) {
        for (var j = 0; j < current.length; j++) {
          final value = lines[j].trim();
          results[current[j]] = value;
          await _store(texts[current[j]].trim(), value);
        }
        return;
      }
      // A API juntou ou quebrou linhas: traduz um por um.
      for (final i in current) {
        results[i] = await _translateChunk(texts[i].trim());
      }
    }

    for (final i in pending) {
      final length = texts[i].length + 1;
      if (batchLength + length > _maxChunk) await flush();
      batch.add(i);
      batchLength += length;
    }
    await flush();
    return results;
  }

  Future<String?> _translateChunk(String chunk) async {
    if (chunk.trim().isEmpty) return chunk;
    final cached = await _cached(chunk);
    if (cached != null) return cached;

    final result = await _request(chunk);
    if (result != null) await _store(chunk, result);
    return result;
  }

  Future<String?> _request(String text) async {
    if (_quotaExhausted) return null;
    try {
      final uri = Uri.parse(_endpoint)
          .replace(queryParameters: {'q': text, 'langpair': 'en|pt-BR'});
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;

      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is! Map<String, dynamic>) return null;

      final status = json['responseStatus'];
      final translated = (json['responseData'] as Map?)?['translatedText'];
      if (translated is! String || translated.isEmpty) return null;

      // Quando o limite diário acaba, a API devolve um aviso no lugar da
      // tradução. Para não insistir, paramos até o app reiniciar.
      if (status == 429 || translated.startsWith('MYMEMORY WARNING')) {
        _quotaExhausted = true;
        return null;
      }
      if (status != 200 && status != '200') return null;

      return _decodeEntities(translated);
    } catch (error) {
      debugPrint('Tradução indisponível: $error');
      return null;
    }
  }

  /// Quebra um parágrafo em frases que caibam no limite da API.
  Iterable<String> _chunks(String paragraph) sync* {
    if (paragraph.length <= _maxChunk) {
      yield paragraph;
      return;
    }
    final sentences = paragraph.split(RegExp(r'(?<=[.!?])\s+'));
    var current = StringBuffer();
    for (final sentence in sentences) {
      if (current.length + sentence.length + 1 > _maxChunk &&
          current.isNotEmpty) {
        yield current.toString();
        current = StringBuffer();
      }
      if (sentence.length > _maxChunk) {
        // Frase gigante: corta em pedaços fixos.
        for (var i = 0; i < sentence.length; i += _maxChunk) {
          final end = (i + _maxChunk).clamp(0, sentence.length);
          yield sentence.substring(i, end);
        }
        continue;
      }
      if (current.isNotEmpty) current.write(' ');
      current.write(sentence);
    }
    if (current.isNotEmpty) yield current.toString();
  }

  Future<String?> _cached(String key) async {
    final inMemory = _memory[key];
    if (inMemory != null) return inMemory;
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final stored = _prefs!.getString('$_cachePrefix$key');
      if (stored != null) _memory[key] = stored;
      return stored;
    } catch (_) {
      return null;
    }
  }

  Future<void> _store(String key, String value) async {
    _memory[key] = value;
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setString('$_cachePrefix$key', value);
    } catch (_) {
      // Sem armazenamento local: fica só na memória.
    }
  }

  static String _decodeEntities(String text) => text
      .replaceAll('&#39;', "'")
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
}

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Idiomas usados pelos recursos de voz.
///
/// A TheMealDB só responde em inglês, então as buscas nela são ditadas e
/// lidas em inglês. O conteúdo criado pela comunidade usa português.
enum VoiceLanguage {
  portuguese('pt', 'BR'),
  english('en', 'US');

  const VoiceLanguage(this._language, this._country);

  final String _language;
  final String _country;

  /// Formato BCP-47 (pt-BR), usado pelo navegador e pelo leitor de texto.
  String get bcp47 => '$_language-$_country';

  /// Formato esperado pelo reconhecimento de fala em cada plataforma.
  String get speechLocaleId => kIsWeb ? bcp47 : '${_language}_$_country';
}

/// Ditado: transforma a fala do usuário em texto.
///
/// Usa a Web Speech API no navegador e o reconhecedor do sistema no Android.
class DictationService {
  DictationService._();

  static final DictationService instance = DictationService._();

  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  VoidCallback? _onStopped;

  bool get isListening => _speech.isListening;

  /// Inicializa o reconhecedor (pede permissão de microfone na primeira vez).
  /// Retorna `false` se o dispositivo ou navegador não oferecer ditado.
  Future<bool> ensureReady() async {
    if (_initialized && _speech.isAvailable) return true;
    try {
      _initialized = await _speech.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus ||
              status == SpeechToText.notListeningStatus) {
            _notifyStopped();
          }
        },
        onError: (_) => _notifyStopped(),
      );
    } catch (_) {
      _initialized = false;
    }
    return _initialized;
  }

  /// Começa a ouvir. [onText] recebe o texto reconhecido até o momento e
  /// [onStopped] é chamado quando a escuta termina por qualquer motivo.
  Future<void> listen({
    required VoiceLanguage language,
    required void Function(String text) onText,
    required VoidCallback onStopped,
  }) async {
    await stop();
    _onStopped = onStopped;
    await _speech.listen(
      onResult: (SpeechRecognitionResult result) =>
          onText(result.recognizedWords),
      listenOptions: SpeechListenOptions(
        localeId: language.speechLocaleId,
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: true,
        pauseFor: const Duration(seconds: 4),
        listenFor: const Duration(minutes: 1),
      ),
    );
  }

  Future<void> stop() async {
    if (_speech.isListening) await _speech.stop();
    _notifyStopped();
  }

  void _notifyStopped() {
    final callback = _onStopped;
    _onStopped = null;
    callback?.call();
  }
}

/// Leitura em voz alta: lê receitas para quem não pode ou não quer ler a
/// tela, por exemplo com as mãos ocupadas na cozinha.
class ReadAloudService {
  ReadAloudService._() {
    _tts.setCompletionHandler(_notifyStopped);
    _tts.setCancelHandler(_notifyStopped);
    _tts.setErrorHandler((_) => _notifyStopped());
  }

  static final ReadAloudService instance = ReadAloudService._();

  final FlutterTts _tts = FlutterTts();
  VoidCallback? _onStopped;

  Future<void> speak(
    String text, {
    required VoiceLanguage language,
    required VoidCallback onStopped,
  }) async {
    await stop();
    _onStopped = onStopped;
    await _tts.setLanguage(language.bcp47);
    // No Android 0.5 é a velocidade normal; na web a escala vai até 2.
    await _tts.setSpeechRate(kIsWeb ? 0.9 : 0.45);
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
    _notifyStopped();
  }

  void _notifyStopped() {
    final callback = _onStopped;
    _onStopped = null;
    callback?.call();
  }
}

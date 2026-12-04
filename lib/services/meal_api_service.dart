import 'dart:convert';

import 'package:http/http.dart' as http;

/// Erro de comunicação com a API.
class MealApiException implements Exception {
  final String message;
  MealApiException(this.message);

  @override
  String toString() => message;
}

/// Única camada do app que faz requisições HTTP.
/// Retorna o JSON "cru"; a conversão para models fica no repository.
class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? params,
  ]) async {
    final uri = Uri.parse('$_baseUrl/$endpoint')
        .replace(queryParameters: params);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw MealApiException(
        'A API respondeu com o código ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw MealApiException('Resposta inválida da API.');
    }
    return decoded;
  }

  /// GET `categories.php`
  Future<Map<String, dynamic>> fetchCategories() => _get('categories.php');

  /// GET `filter.php?c=categoria`
  Future<Map<String, dynamic>> filterByCategory(String category) =>
      _get('filter.php', {'c': category});

  /// GET `search.php?s=nome`
  Future<Map<String, dynamic>> searchByName(String name) =>
      _get('search.php', {'s': name});

  /// GET `filter.php?i=ingrediente`
  Future<Map<String, dynamic>> filterByIngredient(String ingredient) =>
      _get('filter.php', {'i': ingredient});

  /// GET `lookup.php?i=id`
  Future<Map<String, dynamic>> lookupById(String id) =>
      _get('lookup.php', {'i': id});
}

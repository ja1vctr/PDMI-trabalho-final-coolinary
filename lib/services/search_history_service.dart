import 'package:shared_preferences/shared_preferences.dart';

import '../models/recent_search.dart';

/// Guarda as últimas buscas da pessoa neste aparelho.
abstract interface class SearchHistory {
  Future<List<RecentSearch>> load();
  Future<void> save(List<RecentSearch> searches);
}

/// Histórico salvo com SharedPreferences (sobrevive ao fechar o app).
class PrefsSearchHistory implements SearchHistory {
  static const _key = 'recent_searches';

  const PrefsSearchHistory();

  @override
  Future<List<RecentSearch>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_key) ?? const [])
          .map(RecentSearch.decode)
          .whereType<RecentSearch>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> save(List<RecentSearch> searches) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _key,
        searches.map((search) => search.encode()).toList(),
      );
    } catch (_) {
      // Sem armazenamento: o histórico vale só nesta sessão.
    }
  }
}

/// Histórico só em memória: usado nos testes.
class MemorySearchHistory implements SearchHistory {
  List<RecentSearch> _items = [];

  @override
  Future<List<RecentSearch>> load() async => List.of(_items);

  @override
  Future<void> save(List<RecentSearch> searches) async =>
      _items = List.of(searches);
}

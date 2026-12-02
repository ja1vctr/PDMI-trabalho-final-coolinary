import 'meals_query.dart';

/// Uma busca feita antes, mostrada como atalho na tela de busca.
class RecentSearch {
  final MealsQueryType type;

  /// O que a pessoa escreveu (ou a categoria escolhida, em inglês).
  final String term;

  const RecentSearch({required this.type, required this.term});

  /// Formato salvo no aparelho: "tipo|termo".
  String encode() => '${type.name}|$term';

  static RecentSearch? decode(String raw) {
    final separator = raw.indexOf('|');
    if (separator <= 0) return null;
    final typeName = raw.substring(0, separator);
    final type = MealsQueryType.values
        .where((value) => value.name == typeName)
        .firstOrNull;
    if (type == null) return null;
    return RecentSearch(type: type, term: raw.substring(separator + 1));
  }

  bool sameAs(RecentSearch other) =>
      other.type == type && other.term.toLowerCase() == term.toLowerCase();
}

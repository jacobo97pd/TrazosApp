import '../models/user_model.dart';

/// Búsqueda local sobre el directorio opt-in de corredores.
///
/// Firestore entrega únicamente usuarios que han activado
/// `social.discoverable`; aquí se normalizan acentos y mayúsculas, se excluye
/// al usuario actual y se priorizan las coincidencias que empiezan por la
/// consulta.
abstract final class RunnerDirectorySearch {
  static List<UserModel> filter({
    required Iterable<UserModel> runners,
    required String query,
    required String currentUserId,
    Set<String> excludedUserIds = const {},
    int limit = 20,
  }) {
    final normalizedQuery = normalize(query);
    if (normalizedQuery.length < 2 || limit <= 0) return const [];

    final matches = runners.where((runner) {
      if (runner.uid == currentUserId || excludedUserIds.contains(runner.uid)) {
        return false;
      }
      return normalize(runner.displayName).contains(normalizedQuery);
    }).toList()
      ..sort((a, b) {
        final aName = normalize(a.displayName);
        final bName = normalize(b.displayName);
        final aStarts = aName.startsWith(normalizedQuery);
        final bStarts = bName.startsWith(normalizedQuery);
        if (aStarts != bStarts) return aStarts ? -1 : 1;
        return aName.compareTo(bName);
      });

    return List.unmodifiable(matches.take(limit));
  }

  static String normalize(String value) {
    const replacements = {
      'á': 'a',
      'à': 'a',
      'ä': 'a',
      'â': 'a',
      'ã': 'a',
      'å': 'a',
      'é': 'e',
      'è': 'e',
      'ë': 'e',
      'ê': 'e',
      'í': 'i',
      'ì': 'i',
      'ï': 'i',
      'î': 'i',
      'ó': 'o',
      'ò': 'o',
      'ö': 'o',
      'ô': 'o',
      'õ': 'o',
      'ú': 'u',
      'ù': 'u',
      'ü': 'u',
      'û': 'u',
      'ñ': 'n',
      'ç': 'c',
    };

    final lower = value.trim().toLowerCase();
    final normalized = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      normalized.write(replacements[char] ?? char);
    }
    return normalized.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

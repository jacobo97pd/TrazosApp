import 'package:flutter_test/flutter_test.dart';
import 'package:runrace/models/user_model.dart';
import 'package:runrace/social/runner_directory_search.dart';

void main() {
  UserModel runner(String uid, String name) => UserModel(
        uid: uid,
        displayName: name,
        email: '$uid@example.com',
      );

  group('RunnerDirectorySearch', () {
    test('normaliza mayúsculas, tildes y espacios', () {
      expect(
        RunnerDirectorySearch.normalize('  JOSÉ   NúÑez  '),
        'jose nunez',
      );
    });

    test('encuentra por nombre sin distinguir tildes ni mayúsculas', () {
      final result = RunnerDirectorySearch.filter(
        runners: [
          runner('1', 'José Núñez'),
          runner('2', 'Lucía Gómez'),
        ],
        query: 'jose',
        currentUserId: 'me',
      );

      expect(result.map((item) => item.uid), ['1']);
    });

    test('excluye al usuario actual y los perfiles bloqueados', () {
      final result = RunnerDirectorySearch.filter(
        runners: [
          runner('me', 'Ana Runner'),
          runner('blocked', 'Ana Bloqueada'),
          runner('visible', 'Ana Visible'),
        ],
        query: 'ana',
        currentUserId: 'me',
        excludedUserIds: {'blocked'},
      );

      expect(result.map((item) => item.uid), ['visible']);
    });

    test('prioriza coincidencias iniciales y respeta el límite', () {
      final result = RunnerDirectorySearch.filter(
        runners: [
          runner('middle', 'María Ana'),
          runner('b', 'Ana Bravo'),
          runner('a', 'Ana Alfa'),
        ],
        query: 'ana',
        currentUserId: 'me',
        limit: 2,
      );

      expect(result.map((item) => item.uid), ['a', 'b']);
    });

    test('requiere al menos dos caracteres', () {
      final result = RunnerDirectorySearch.filter(
        runners: [runner('1', 'Ana')],
        query: 'a',
        currentUserId: 'me',
      );

      expect(result, isEmpty);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:doublev/models/user.dart';
import 'package:doublev/repository/user_repository.dart';

void main() {
  group('UserRepository', () {
    late UserRepository repo;

    setUp(() {
      repo = UserRepository();
    });

    test('agrega y obtiene usuario', () async {
      final user = UserModel(
        id: '1',
        firstName: 'Kevin',
        lastName: 'Palomino',
        birthDate: DateTime(1998, 1, 1),
      );

      await repo.add(user);
      final all = await repo.fetchAll();
      expect(all.length, 1);
      expect(all.first.firstName, 'Kevin');
    });

    test('actualiza usuario', () async {
      final user = UserModel(
        id: '1',
        firstName: 'Kevin',
        lastName: 'Palomino',
        birthDate: DateTime(1998, 1, 1),
      );

      await repo.add(user);
      final updated = user.copyWith(firstName: 'Carlos');
      await repo.update(updated);

      final fetched = await repo.getById('1');
      expect(fetched?.firstName, 'Carlos');
    });

    test('retorna null si no encuentra usuario', () async {
      final result = await repo.getById('99');
      expect(result, isNull);
    });
  });
}

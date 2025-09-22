import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doublev/cubit/users_cubit.dart';
import 'package:doublev/models/address.dart';
import 'package:doublev/models/user.dart';
import 'package:doublev/repository/user_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:mocktail/mocktail.dart';

// 🔹 Creamos un mock del repositorio
class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late UsersCubit cubit;
  late MockUserRepository repo;

  setUpAll(() {
    registerFallbackValue(
      UserModel(
        id: const Uuid().v4(),
        firstName: 'Dummy',
        lastName: 'User',
        birthDate: DateTime(2000, 1, 1),
        addresses: const [],
      ),
    );

    registerFallbackValue(
      Address(
        id: const Uuid().v4(),
        country: 'DummyCountry',
        department: 'DummyDept',
        city: 'DummyCity',
        street: 'DummyStreet',
      ),
    );
  });

  setUp(() {
    repo = MockUserRepository();
    cubit = UsersCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
  });

  blocTest<UsersCubit, UsersState>(
    'emite [UsersLoading, UsersLoaded] cuando se agrega usuario',
    build: () {
      // stub para add
      when(() => repo.add(any())).thenAnswer((_) async => Future.value());
      // stub para fetchAll
      when(() => repo.fetchAll()).thenAnswer((_) async => [
            UserModel(
              id: const Uuid().v4(),
              firstName: 'Kevin',
              lastName: 'Palomino',
              birthDate: DateTime(1998, 1, 1),
              addresses: [],
            ),
          ]);
      return cubit;
    },
    act: (c) async {
      await c.addUser(
        firstName: 'Kevin',
        lastName: 'Palomino',
        birthDate: DateTime(1998, 1, 1),
        addresses: [],
      );
    },
    expect: () => [isA<UsersLoading>(), isA<UsersLoaded>()],
  );

  blocTest<UsersCubit, UsersState>(
    'emite [UsersLoading, UsersError] si agregamos dirección a usuario inexistente',
    build: () {
      when(() => repo.getById(any())).thenAnswer((_) async => null);
      return UsersCubit(repo);
    },
    act: (cubit) async {
      await cubit.addAddressToUser(
        'id_inexistente',
        Address(
          id: const Uuid().v4(),
          country: 'Colombia',
          department: 'Cundinamarca',
          city: 'Bogotá',
          street: 'Calle falsa 123',
        ),
      );
    },
    expect: () => [isA<UsersLoading>(), isA<UsersError>()],
  );
}

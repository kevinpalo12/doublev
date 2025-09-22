import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../models/user.dart';
import '../models/address.dart';
import '../repository/user_repository.dart';

part 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final UserRepository repo;
  final _uuid = const Uuid();
  
  UsersCubit(this.repo) : super(UsersInitial());

  Future<void> loadUsers() async {
    try {
      emit(UsersLoading());
      final list = await repo.fetchAll();
      emit(UsersLoaded(list));
    } catch (e) {
      emit(UsersError('Error cargando usuarios: $e'));
    }
  }

  Future<void> addUser({
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required List<Address> addresses,
  }) async {
    try {
      emit(UsersLoading());
      final user = UserModel(
        id: _uuid.v4(),
        firstName: firstName,
        lastName: lastName,
        birthDate: birthDate,
        addresses: addresses,
      );
      await repo.add(user);
      final list = await repo.fetchAll();
      emit(UsersLoaded(list));
    } catch (e) {
      emit(UsersError('Error guardando usuario: $e'));
    }
  }

  Future<void> addAddressToUser(String userId, Address address) async {
    try {
      emit(UsersLoading()); // 🔥 agregado para consistencia
      final user = await repo.getById(userId);
      if (user == null) {
        emit(UsersError('Usuario no encontrado'));
        return;
      }
      final updated = user.copyWith(addresses: [...user.addresses, address]);
      await repo.update(updated);
      final list = await repo.fetchAll();
      emit(UsersLoaded(list));
    } catch (e) {
      emit(UsersError('Error agregando dirección: $e'));
    }
  }
}

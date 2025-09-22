import '../models/user.dart';

class UserRepository {
  final List<UserModel> _storage = [];

  Future<List<UserModel>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_storage);
  }

  Future<void> add(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _storage.add(user);
  }

  Future<void> update(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final idx = _storage.indexWhere((u) => u.id == user.id);
    if (idx >= 0) _storage[idx] = user;
  }

  Future<UserModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _storage.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }
}
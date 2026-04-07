import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authStateProvider.stream);
});

final userControllerProvider = Provider((ref) {
  return _UserController(ref.watch(authRepositoryProvider));
});

class _UserController {
  final _repo;
  _UserController(this._repo);

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    final current = _repo.currentUser;
    if (current == null) return;
    final updated = current.copyWith(
      fullName: data['fullName'],
      gender: data['gender'],
      email: data['email'],
    );
    await _repo.updateUser(updated);
  }

  Future<void> updateBalance(String uid, double amount) async {
    final current = _repo.currentUser;
    if (current == null) return;
    final updated = current.copyWith(balance: current.balance + amount);
    await _repo.updateUser(updated);
  }
}

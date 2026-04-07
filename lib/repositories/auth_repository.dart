import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthRepository {
  static const _keyUser = 'local_user';
  static const _keyPendingPhone = 'pending_phone';

  final _authController = StreamController<UserModel?>.broadcast();

  Stream<UserModel?> get authStateChanges async* {
    yield _currentUser;
    yield* _authController.stream;
  }

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  AuthRepository() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyUser);
    if (json != null) {
      _currentUser = UserModel.fromJsonString(json);
    }
    _authController.add(_currentUser);
  }

  // Телефон нөмірін сақтау (SMS имитациясы)
  Future<void> sendOtp(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPendingPhone, phone);
  }

  // Кез келген 4+ символды код қабылдайды
  Future<bool> verifyOtp(String otp) async {
    if (otp.length < 4) return false;
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_keyPendingPhone) ?? '';
    if (phone.isEmpty) return false;

    final existing = prefs.getString(_keyUser);
    if (existing != null) {
      final user = UserModel.fromJsonString(existing);
      if (user.phone == phone) {
        _currentUser = user;
        _authController.add(_currentUser);
        return true;
      }
    }
    return false;
  }

  // Жаңа пайдаланушы бар ма?
  Future<bool> userExists(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyUser);
    if (json == null) return false;
    final user = UserModel.fromJsonString(json);
    return user.phone == phone;
  }

  // Жаңа пайдаланушы жасау
  Future<void> createUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, user.toJsonString());
    _currentUser = user;
    _authController.add(_currentUser);
  }

  // Пайдаланушыны жаңарту
  Future<void> updateUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, user.toJsonString());
    _currentUser = user;
    _authController.add(_currentUser);
  }

  // Гость ретінде кіру
  Future<UserModel> signInAnonymously() async {
    final guest = UserModel(
      uid: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      fullName: 'Гость',
      phone: '',
      createdAt: DateTime.now(),
    );
    _currentUser = guest;
    _authController.add(_currentUser);
    return guest;
  }

  // Шығу
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
    _currentUser = null;
    _authController.add(null);
  }

  // Pending phone алу
  Future<String> getPendingPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPendingPhone) ?? '';
  }

  void dispose() {
    _authController.close();
  }
}

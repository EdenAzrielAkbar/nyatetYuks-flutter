import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  Future<List<UserModel>> _getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    return usersJson
        .map((e) => UserModel.fromJson(jsonDecode(e)))
        .toList();
  }

  Future<String?> register({
    required String username,
    required String password,
    required String fullName,
  }) async {
    final users = await _getAllUsers();

    if (users.any((u) => u.username == username)) {
      return 'Username sudah digunakan';
    }

    final newUser = UserModel(
      id: const Uuid().v4(),
      username: username,
      password: password,
      fullName: fullName,
    );

    final prefs = await SharedPreferences.getInstance();
    users.add(newUser);
    await prefs.setStringList(
      _usersKey,
      users.map((e) => jsonEncode(e.toJson())).toList(),
    );
    return null; // sukses
  }

  Future<UserModel?> login({
    required String username,
    required String password,
  }) async {
    final users = await _getAllUsers();
    try {
      final user = users.firstWhere(
        (u) => u.username == username && u.password == password,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);
    if (userJson == null) return null;
    return UserModel.fromJson(jsonDecode(userJson));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
}
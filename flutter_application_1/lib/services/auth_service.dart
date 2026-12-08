import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get('/users/me');

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  static const String _currentUserKey = 'current_user';
  static const String _tokenKey = 'access_token';

  final Dio _dio = ApiClient().dio;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Mengambil pesan error dari backend
  String _getErrorMessage(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final message = responseData['message'];

      if (message is List) {
        return message.join(', ');
      }

      if (message is String) {
        return message;
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke server';
    }

    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  // MEMPERBARUI PROFIL PENGGUNA
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String username,
    String? password,
  }) async {
    try {
      final response = await _dio.patch(
        '/users/me',
        data: {
          'fullName': fullName.trim(),
          'username': username.trim(),
          if (password != null && password.isNotEmpty) 'password': password,
        },
      );

      final profile = Map<String, dynamic>.from(response.data);
      final user = UserModel.fromJson(profile);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));

      return profile;
    } on DioException catch (error) {
      throw Exception(_getErrorMessage(error));
    }
  }

  // REGISTER
  Future<String?> register({
    required String username,
    required String password,
    required String fullName,
  }) async {
    try {
      await _dio.post(
        '/auth/register',
        data: {
          'fullName': fullName,
          'username': username,
          'password': password,
        },
      );

      return null;
    } on DioException catch (error) {
      return _getErrorMessage(error);
    }
  }

  // LOGIN
  Future<UserModel?> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );

      final responseData = Map<String, dynamic>.from(response.data);

      final token = responseData['accessToken'] as String;

      final userData = Map<String, dynamic>.from(responseData['user']);

      final user = UserModel.fromJson(userData);

      // Simpan JWT
      await _secureStorage.write(key: _tokenKey, value: token);

      // Simpan profil pengguna tanpa password
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));

      return user;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        return null;
      }

      throw Exception(_getErrorMessage(error));
    }
  }

  // MENGAMBIL USER YANG SEDANG LOGIN
  Future<UserModel?> getCurrentUser() async {
    final token = await _secureStorage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      return null;
    }

    final prefs = await SharedPreferences.getInstance();

    final userJson = prefs.getString(_currentUserKey);

    if (userJson == null) {
      return null;
    }

    return UserModel.fromJson(jsonDecode(userJson));
  }

  // LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await _secureStorage.delete(key: _tokenKey);
    await prefs.remove(_currentUserKey);
  }

  // CEK STATUS LOGIN
  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.read(key: _tokenKey);

    return token != null && token.isNotEmpty;
  }

  // MENGAMBIL JWT
  Future<String?> getToken() async {
    return _secureStorage.read(key: _tokenKey);
  }
}

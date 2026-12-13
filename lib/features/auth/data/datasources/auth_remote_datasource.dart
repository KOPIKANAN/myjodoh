import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';

class AuthRemoteDatasource {
  // 1. Register ke MySQL
  Future<Map<String, dynamic>> register({
    required String name,
    String? username,
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      '/auth/register',
      body: {
        'name': name,
        if (username != null && username.isNotEmpty) 'username': username,
        'email': email,
        'password': password,
      },
      withAuth: false,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', response['token']);
    await prefs.setString('user', jsonEncode(response['user']));
    return response;
  }

  // 2. Login ke MySQL
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      withAuth: false,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', response['token']);
    await prefs.setString('user', jsonEncode(response['user']));
    return response;
  }

  // 3. Lengkapi Profil, Username & Tag Minat
  Future<void> completeProfile({
    String? username,
    required int age,
    required String gender,
    required String city,
    required String bio,
    required List<String> interests,
  }) async {
    await ApiClient.put(
      '/auth/complete-profile',
      body: {
        if (username != null && username.isNotEmpty) 'username': username,
        'age': age,
        'gender': gender,
        'city': city,
        'bio': bio,
        'interests': interests,
      },
    );
  }

  // 4. Logout (Hapus sesi lokal)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }
}

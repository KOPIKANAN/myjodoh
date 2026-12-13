import 'dart:typed_data';

import '../../../../core/network/api_client.dart';

class ProfileRemoteDatasource {
  Future<Map<String, dynamic>> getMyProfile() async {
    final res = await ApiClient.get('/profile/me');
    return res['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getUserProfile(int userId) async {
    final res = await ApiClient.get('/profile/$userId');
    return res['data'] as Map<String, dynamic>;
  }

  Future<void> updateProfile({
    required String name,
    String? username,
    required int age,
    required String city,
    required String bio,
    required List<String> interests,
  }) async {
    await ApiClient.put(
      '/profile/update',
      body: {
        'name': name,
        if (username != null && username.isNotEmpty) 'username': username,
        'age': age,
        'city': city,
        'bio': bio,
        'interests': interests,
      },
    );
  }

  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    final res = await ApiClient.postMultipart(
      '/profile/photo',
      fieldName: 'photo',
      bytes: bytes,
      filename: filename,
    );
    final data = res['data'] as Map<String, dynamic>;
    return data['photo_url'] as String;
  }

  Future<List<String>> uploadGalleryPhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    final res = await ApiClient.postMultipart(
      '/profile/gallery',
      fieldName: 'photo',
      bytes: bytes,
      filename: filename,
    );
    final data = res['data'] as Map<String, dynamic>;
    return List<String>.from(data['gallery'] ?? []);
  }
}

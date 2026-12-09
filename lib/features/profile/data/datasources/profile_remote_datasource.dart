import '../../../../core/network/api_client.dart';

class ProfileRemoteDatasource {
  Future<Map<String, dynamic>> getMyProfile() async {
    final res = await ApiClient.get('/profile/me');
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
}

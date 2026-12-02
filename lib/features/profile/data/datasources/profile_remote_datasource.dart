import '../../../../core/network/api_client.dart';

class ProfileRemoteDatasource {
  // Ambil profil user yang sedang login
  Future<Map<String, dynamic>> getMyProfile() async {
    final res = await ApiClient.get('/profile/me');
    return Map<String, dynamic>.from(res['data']);
  }

  // Update biodata & tag minat (dari tombol Ubah Info)
  Future<void> updateProfile({
    required String name,
    required int age,
    required String city,
    required String bio,
    required List<String> interests,
  }) async {
    await ApiClient.put(
      '/profile/update',
      body: {
        'name': name,
        'age': age,
        'city': city,
        'bio': bio,
        'interests': interests,
      },
    );
  }
}

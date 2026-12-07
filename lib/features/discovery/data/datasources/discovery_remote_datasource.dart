import '../../../../core/network/api_client.dart';

class DiscoveryRemoteDatasource {
  // Ambil profil kandidat untuk Guest Landing Page (tanpa token)
  Future<List<Map<String, dynamic>>> getPublicCandidates() async {
    final res = await ApiClient.get('/discovery/public');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Ambil daftar kandidat yang belum pernah di-swipe
  Future<List<Map<String, dynamic>>> getCandidates() async {
    final res = await ApiClient.get('/discovery/candidates');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Kirim aksi swipe ('like' atau 'pass')
  Future<Map<String, dynamic>> swipeUser({
    required int targetId,
    required String action,
  }) async {
    final res = await ApiClient.post(
      '/discovery/swipe',
      body: {'targetId': targetId, 'action': action},
    );
    if (res['data'] is Map<String, dynamic>) {
      return res['data'] as Map<String, dynamic>;
    }
    return Map<String, dynamic>.from(res);
  }

  // Reset riwayat swipe agar profil muncul kembali
  Future<void> resetSwipes() async {
    await ApiClient.post('/discovery/reset');
  }
}

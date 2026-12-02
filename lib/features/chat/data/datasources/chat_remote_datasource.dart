import '../../../../core/network/api_client.dart';

class ChatRemoteDatasource {
  // Ambil daftar user yang sudah Match
  Future<List<Map<String, dynamic>>> getMatches() async {
    final res = await ApiClient.get('/chat/matches');
    return List<Map<String, dynamic>>.from(res['data']);
  }

  // Ambil riwayat pesan dalam room match
  Future<List<Map<String, dynamic>>> getMessages(int matchId) async {
    final res = await ApiClient.get('/chat/messages/$matchId');
    return List<Map<String, dynamic>>.from(res['data']);
  }

  // Kirim pesan baru ke MySQL
  Future<Map<String, dynamic>> sendMessage({
    required int matchId,
    required String message,
  }) async {
    final res = await ApiClient.post(
      '/chat/messages',
      body: {'matchId': matchId, 'message': message},
    );
    return res['data'] as Map<String, dynamic>;
  }
}

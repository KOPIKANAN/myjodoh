import '../../../../core/network/api_client.dart';

class ChatRemoteDatasource {
  // Ambil daftar user yang sudah Match
  Future<List<Map<String, dynamic>>> getMatches() async {
    final res = await ApiClient.get('/chat/matches');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Ambil riwayat pesan dalam room match
  Future<List<Map<String, dynamic>>> getMessages(int matchId) async {
    final res = await ApiClient.get('/chat/messages/$matchId');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Kirim pesan baru ke MySQL (Personal Match)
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

  // Cari user di database berdasarkan @username atau nama
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final encoded = Uri.encodeQueryComponent(query);
    final res = await ApiClient.get('/chat/search-users?q=$encoded');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Tambah teman via username & langsung buat room obrolan
  Future<int> addFriend(int targetId) async {
    final res = await ApiClient.post(
      '/chat/add-friend',
      body: {'targetId': targetId},
    );
    return res['data']['matchId'] as int;
  }

  // Ambil semua komunitas real dari MySQL
  Future<List<Map<String, dynamic>>> getCommunities() async {
    final res = await ApiClient.get('/communities');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Buat komunitas baru di MySQL
  Future<Map<String, dynamic>> createCommunity({
    required String name,
    required String description,
  }) async {
    final res = await ApiClient.post(
      '/communities',
      body: {'name': name, 'description': description},
    );
    return res['data'] as Map<String, dynamic>;
  }

  // Gabung ke komunitas
  Future<Map<String, dynamic>> joinCommunity(int communityId) async {
    final res = await ApiClient.post('/communities/$communityId/join');
    return res['data'] as Map<String, dynamic>;
  }

  // Ambil riwayat pesan komunitas
  Future<List<Map<String, dynamic>>> getCommunityMessages(
    int communityId,
  ) async {
    final res = await ApiClient.get('/communities/$communityId/messages');
    return List<Map<String, dynamic>>.from(res['data'] ?? []);
  }

  // Kirim pesan baru ke komunitas
  Future<Map<String, dynamic>> sendCommunityMessage({
    required int communityId,
    required String message,
  }) async {
    final res = await ApiClient.post(
      '/communities/$communityId/messages',
      body: {'message': message},
    );
    return res['data'] as Map<String, dynamic>;
  }

  Future<void> deleteMessage(int messageId) async {
    await ApiClient.delete('/chat/messages/$messageId');
  }

  Future<void> deleteChatRoom(int matchId) async {
    await ApiClient.delete('/chat/matches/$matchId');
  }
}

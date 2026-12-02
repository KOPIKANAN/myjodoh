import 'package:flutter/material.dart';

import '../../data/datasources/chat_remote_datasource.dart';
import 'chat_room_page.dart';

class MatchesListPage extends StatefulWidget {
  const MatchesListPage({super.key});

  @override
  State<MatchesListPage> createState() => _MatchesListPageState();
}

class _MatchesListPageState extends State<MatchesListPage> {
  final _chatDatasource = ChatRemoteDatasource();
  List<Map<String, dynamic>> _personalChats = [];
  bool _isLoading = true;

  final List<Color> _avatarPalette = const [
    Color(0xFFFF758F),
    Color(0xFFFF4D6D),
    Color(0xFFFF8FA3),
    Color(0xFFFF6B8B),
  ];

  final List<Map<String, dynamic>> _communities = [
    {
      'name': 'Kopi & Senja Surabaya ☕',
      'members': '128 anggota',
      'lastMessage': 'Raka: Akhir pekan ini ada rencana nongkrong?',
      'time': '18:22',
      'color': const Color(0xFFFF8FA3),
    },
    {
      'name': 'Movie & Chill Indie 🎬',
      'members': '84 anggota',
      'lastMessage': 'Clarissa: Rekomendasi film weekend dong!',
      'time': '15:10',
      'color': const Color(0xFFFF758F),
    },
    {
      'name': 'Kuliner Hidden Gem 🍜',
      'members': '215 anggota',
      'lastMessage': 'Dimas: Mie ayam legendaris dekat kampus wajib coba',
      'time': 'Kemarin',
      'color': const Color(0xFFFF4D6D),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    try {
      final matches = await _chatDatasource.getMatches();
      if (!mounted) return;
      setState(() {
        _personalChats = matches;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.55, 1.0],
            colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(22, 14, 22, 8),
                child: Text(
                  'Chat',
                  style: TextStyle(
                    fontFamily: 'Pacifico',
                    fontSize: 28,
                    color: Color(0xFFFF4D6D),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFFCCD5),
                    width: 1.2,
                  ),
                ),
                child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: const Color(0xFFFF4D6D),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: const Color(0xFF2D3142),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'Obrolan'),
                    Tab(text: 'Komunitas'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: [
                    // TAB OBROLAN (DARI MYSQL MATCHES)
                    _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFF4D6D),
                            ),
                          )
                        : _personalChats.isEmpty
                        ? RefreshIndicator(
                            onRefresh: _loadMatches,
                            color: const Color(0xFFFF4D6D),
                            child: ListView(
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.45,
                                  child: Center(
                                    child: Text(
                                      'Belum ada Match.\nYuk swipe kanan di halaman Discovery!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadMatches,
                            color: const Color(0xFFFF4D6D),
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              itemCount: _personalChats.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final chat = _personalChats[index];
                                final matchId = chat['matchId'] as int?;
                                final partnerName =
                                    chat['partnerName']?.toString() ??
                                    'Pengguna';
                                final partnerCity =
                                    chat['partnerCity']?.toString() ?? 'Online';
                                final lastMsg =
                                    chat['lastMessage']?.toString() ??
                                    'Baru saja match! Sapa sekarang 👋';
                                final avatarColor =
                                    _avatarPalette[index %
                                        _avatarPalette.length];

                                return _buildChatTile(
                                  context: context,
                                  matchId: matchId,
                                  title: partnerName,
                                  subtitle: lastMsg,
                                  time: 'Match',
                                  unreadCount: 0,
                                  avatarColor: avatarColor,
                                  isGroup: false,
                                  roomSubtitle: partnerCity,
                                );
                              },
                            ),
                          ),

                    // TAB KOMUNITAS
                    ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      itemCount: _communities.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final group = _communities[index];
                        return _buildChatTile(
                          context: context,
                          matchId: null,
                          title: group['name'] as String,
                          subtitle: group['lastMessage'] as String,
                          time: group['time'] as String,
                          unreadCount: 0,
                          avatarColor: group['color'] as Color,
                          isGroup: true,
                          roomSubtitle: group['members'] as String,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatTile({
    required BuildContext context,
    required int? matchId,
    required String title,
    required String subtitle,
    required String time,
    required int unreadCount,
    required Color avatarColor,
    required bool isGroup,
    required String roomSubtitle,
  }) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatRoomPage(
              matchId: matchId,
              title: title,
              subtitle: roomSubtitle,
              avatarColor: avatarColor,
              isGroup: isGroup,
            ),
          ),
        );
        if (!isGroup) {
          _loadMatches();
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4D6D).withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: avatarColor,
              child: Icon(
                isGroup ? Icons.groups_rounded : Icons.person_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: unreadCount > 0
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: unreadCount > 0
                          ? const Color(0xFF2D3142)
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: unreadCount > 0
                        ? const Color(0xFFFF4D6D)
                        : Colors.grey.shade500,
                    fontWeight: unreadCount > 0
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                if (unreadCount > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D6D),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

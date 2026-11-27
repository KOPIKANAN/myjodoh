import 'package:flutter/material.dart';

import 'chat_room_page.dart';

class MatchesListPage extends StatelessWidget {
  const MatchesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // PERBAIKAN 1: Mengubah List> menjadi List<Map<String, dynamic>>
    final List<Map<String, dynamic>> personalChats = [
      {
        'name': 'Nadia Putri',
        'lastMessage': 'Hai! Senang bisa match sama kamu 😊',
        'time': '18:30',
        'unread': 1,
        'color': const Color(0xFFFF758F),
      },
      {
        'name': 'Alya Rahma',
        'lastMessage': 'Suka dengerin musik akustik juga ya?',
        'time': 'Kemarin',
        'unread': 0,
        'color': const Color(0xFFFF4D6D),
      },
    ];

    // PERBAIKAN 2: Mengubah List> menjadi List<Map<String, dynamic>>
    final List<Map<String, dynamic>> communities = [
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
                    ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      itemCount: personalChats.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final chat = personalChats[index];
                        return _buildChatTile(
                          context: context,
                          title: chat['name'] as String,
                          subtitle: chat['lastMessage'] as String,
                          time: chat['time'] as String,
                          unreadCount: chat['unread'] as int,
                          avatarColor: chat['color'] as Color,
                          isGroup: false,
                          roomSubtitle: 'Online',
                        );
                      },
                    ),
                    ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      itemCount: communities.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final group = communities[index];
                        return _buildChatTile(
                          context: context,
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
    required String title,
    required String subtitle,
    required String time,
    required int unreadCount,
    required Color avatarColor,
    required bool isGroup,
    required String roomSubtitle,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatRoomPage(
              title: title,
              subtitle: roomSubtitle,
              avatarColor: avatarColor,
              isGroup: isGroup,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              // Catatan: Jika error di .withValues, ganti menjadi .withOpacity(0.06)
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
                ], // penutup if (unreadCount > 0)
              ], // penutup children Column (waktu & badge)
            ), // penutup Column
          ], // penutup children Row
        ), // penutup Row
      ), // penutup Container
    ); // penutup return InkWell
  } // penutup Widget _buildChatTile
} // penutup class MatchesListPage

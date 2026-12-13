import 'dart:async';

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
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _personalChats = [];
  List<Map<String, dynamic>> _allCommunities = [];
  List<Map<String, dynamic>> _searchedUsers = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSearchingUsers = false;
  Timer? _searchDebounce;

  final List<Color> _avatarPalette = const [
    Color(0xFFFF758F),
    Color(0xFFFF4D6D),
    Color(0xFFFF8FA3),
    Color(0xFFFF6B8B),
  ];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    try {
      final results = await Future.wait([
        _chatDatasource.getMatches(),
        _chatDatasource.getCommunities(),
      ]);
      if (!mounted) return;
      setState(() {
        _personalChats = results[0];
        _allCommunities = results[1];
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

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _searchedUsers = [];
        _isSearchingUsers = false;
      });
      return;
    }

    if (trimmed.startsWith('@') || trimmed.length >= 2) {
      setState(() => _isSearchingUsers = true);
      _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
        try {
          final users = await _chatDatasource.searchUsers(trimmed);
          if (!mounted) return;
          setState(() {
            _searchedUsers = users;
            _isSearchingUsers = false;
          });
        } catch (_) {
          if (!mounted) return;
          setState(() => _isSearchingUsers = false);
        }
      });
    }
  }

  Future<void> _handleAddAndOpenChat(Map<String, dynamic> user) async {
    final targetId = user['id'] as int;
    final name = user['name']?.toString() ?? 'Pengguna';
    final city = user['city']?.toString() ?? 'Online';
    final photoUrl = user['photoUrl']?.toString();

    try {
      int? matchId = user['matchId'] as int?;
      matchId ??= await _chatDatasource.addFriend(targetId);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatRoomPage(
            matchId: matchId,
            partnerId: targetId,
            title: name,
            subtitle: city,
            avatarColor: const Color(0xFFFF4D6D),
            avatarUrl: photoUrl,
            isGroup: false,
          ),
        ),
      );
      _loadAllData();
      if (_searchQuery.trim().isNotEmpty) {
        _onSearchChanged(_searchQuery);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  Widget _buildUserAvatar({
    required double radius,
    required Color bgColor,
    String? photoUrl,
    bool isGroup = false,
  }) {
    final hasPhoto = !isGroup && photoUrl != null && photoUrl.trim().isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
      child: !hasPhoto
          ? Icon(
              isGroup ? Icons.groups_rounded : Icons.person_rounded,
              color: Colors.white,
              size: radius * 1.05,
            )
          : null,
    );
  }

  void _showAddFriendDialog() {
    final userSearchController = TextEditingController();
    List<Map<String, dynamic>> dialogResults = [];
    bool isSearching = false;
    Timer? debounce;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Cari Teman',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            debounce?.cancel();
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close_rounded, size: 22),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: userSearchController,
                      autofocus: true,
                      onChanged: (val) {
                        debounce?.cancel();
                        final q = val.trim();
                        if (q.isEmpty) {
                          setDialogState(() {
                            dialogResults = [];
                            isSearching = false;
                          });
                          return;
                        }
                        setDialogState(() => isSearching = true);
                        debounce = Timer(
                          const Duration(milliseconds: 350),
                          () async {
                            try {
                              final res = await _chatDatasource.searchUsers(q);
                              if (!context.mounted) return;
                              setDialogState(() {
                                dialogResults = res;
                                isSearching = false;
                              });
                            } catch (_) {
                              if (!context.mounted) return;
                              setDialogState(() => isSearching = false);
                            }
                          },
                        );
                      },
                      decoration: InputDecoration(
                        hintText: 'Ketik @username atau nama...',
                        prefixIcon: const Icon(
                          Icons.alternate_email_rounded,
                          color: Color(0xFFFF4D6D),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFFFF0F3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 240,
                      child: isSearching
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFFF4D6D),
                              ),
                            )
                          : dialogResults.isEmpty
                          ? Center(
                              child: Text(
                                userSearchController.text.trim().isEmpty
                                    ? 'Masukkan @username untuk menemukan teman'
                                    : 'Pengguna tidak ditemukan',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: dialogResults.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 12),
                              itemBuilder: (context, idx) {
                                final u = dialogResults[idx];
                                final bool isFriend = u['isFriend'] == true;
                                return Row(
                                  children: [
                                    _buildUserAvatar(
                                      radius: 20,
                                      bgColor:
                                          _avatarPalette[idx %
                                              _avatarPalette.length],
                                      photoUrl: u['photoUrl']?.toString(),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            u['name'] ?? 'Pengguna',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: Color(0xFF2D3142),
                                            ),
                                          ),
                                          Text(
                                            '${u['username']} • ${u['city']}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () {
                                        debounce?.cancel();
                                        Navigator.pop(context);
                                        _handleAddAndOpenChat(u);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isFriend
                                            ? const Color(0xFFFFE5EC)
                                            : const Color(0xFFFF4D6D),
                                        foregroundColor: isFriend
                                            ? const Color(0xFFFF4D6D)
                                            : Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        isFriend ? 'Chat' : '+ Tambah',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _joinCommunity(int communityId, String name) async {
    try {
      await _chatDatasource.joinCommunity(communityId);
      await _loadAllData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil bergabung ke $name! 🎉'),
          backgroundColor: const Color(0xFFFF4D6D),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  void _showCreateCommunityDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String selectedEmoji = '🌸';
    final emojis = ['🌸', '☕', '🎬', '🍜', '🎮', '📚', '🎵', '🏃'];
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Buat Komunitas Baru',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded, size: 22),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Pilih Ikon Komunitas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: emojis.map((emoji) {
                        final isSelected = selectedEmoji == emoji;
                        return GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedEmoji = emoji),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFFFE5EC)
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFFF4D6D)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Komunitas',
                        hintText: 'Contoh: Pecinta Kucing Surabaya',
                        filled: true,
                        fillColor: const Color(0xFFFFF0F3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Topik / Pesan Pembuka',
                        hintText: 'Yuk kenalan & sharing bareng!',
                        filled: true,
                        fillColor: const Color(0xFFFFF0F3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final rawName = nameController.text.trim();
                                if (rawName.isEmpty) return;

                                setDialogState(() => isSubmitting = true);
                                try {
                                  await _chatDatasource.createCommunity(
                                    name: '$rawName $selectedEmoji',
                                    description: descController.text.trim(),
                                  );
                                  if (!context.mounted) return;
                                  Navigator.pop(context);
                                  await _loadAllData();
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(
                                    this.context,
                                  ).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Komunitas "$rawName" berhasil dibuat!',
                                      ),
                                      backgroundColor: const Color(0xFFFF4D6D),
                                    ),
                                  );
                                } catch (e) {
                                  setDialogState(() => isSubmitting = false);
                                }
                              },
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: Text(
                          isSubmitting ? 'Menyimpan...' : 'Buat Komunitas',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4D6D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final isUsernameSearch = query.startsWith('@');

    final filteredPersonalChats = query.isEmpty
        ? _personalChats
        : _personalChats.where((chat) {
            final name = (chat['partnerName'] ?? '').toString().toLowerCase();
            final lastMsg = (chat['lastMessage'] ?? '')
                .toString()
                .toLowerCase();
            return name.contains(query) || lastMsg.contains(query);
          }).toList();

    final filteredCommunities = query.isEmpty
        ? _allCommunities
        : _allCommunities.where((group) {
            final name = (group['name'] ?? '').toString().toLowerCase();
            final lastMsg = (group['lastMessage'] ?? '')
                .toString()
                .toLowerCase();
            return name.contains(query) || lastMsg.contains(query);
          }).toList();

    final joinedCommunities = filteredCommunities
        .where((c) => c['isJoined'] == true)
        .toList();
    final suggestedCommunities = filteredCommunities
        .where((c) => c['isJoined'] != true)
        .toList();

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
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Chat',
                      style: TextStyle(
                        fontFamily: 'Pacifico',
                        fontSize: 28,
                        color: Color(0xFFFF4D6D),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showAddFriendDialog,
                      icon: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 18,
                      ),
                      label: const Text(
                        'Cari Temanmu',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFFF4D6D),
                        elevation: 0,
                        side: const BorderSide(
                          color: Color(0xFFFFCCD5),
                          width: 1.2,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari @username, nama, atau riwayat pesan...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFFFF4D6D),
                      size: 21,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              color: Colors.grey.shade500,
                              size: 19,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFFFFCCD5),
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFFFF4D6D),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // TAB 1: OBROLAN + HASIL PENCARIAN AKUN (@USERNAME)
                    _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFF4D6D),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAllData,
                            color: const Color(0xFFFF4D6D),
                            child: ListView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              children: [
                                if (query.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.person_search_rounded,
                                        size: 18,
                                        color: Color(0xFFFF4D6D),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Hasil Pencarian Pengguna (${_searchedUsers.length})',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF2D3142),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (_isSearchingUsers)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Center(
                                        child: SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Color(0xFFFF4D6D),
                                          ),
                                        ),
                                      ),
                                    )
                                  else if (_searchedUsers.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Text(
                                        'Tidak ada pengguna dengan username/nama "$_searchQuery"',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    )
                                  else
                                    ..._searchedUsers.asMap().entries.map((e) {
                                      final idx = e.key;
                                      final u = e.value;
                                      final bool isFriend =
                                          u['isFriend'] == true;
                                      return Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFFFCCD5),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            _buildUserAvatar(
                                              radius: 22,
                                              bgColor:
                                                  _avatarPalette[idx %
                                                      _avatarPalette.length],
                                              photoUrl: u['photoUrl']
                                                  ?.toString(),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    u['name'] ?? 'Pengguna',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 14.5,
                                                      color: Color(0xFF2D3142),
                                                    ),
                                                  ),
                                                  Text(
                                                    '${u['username']} • ${u['city']}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () =>
                                                  _handleAddAndOpenChat(u),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: isFriend
                                                    ? const Color(0xFFFFE5EC)
                                                    : const Color(0xFFFF4D6D),
                                                foregroundColor: isFriend
                                                    ? const Color(0xFFFF4D6D)
                                                    : Colors.white,
                                                elevation: 0,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: Text(
                                                isFriend
                                                    ? 'Buka Chat'
                                                    : '+ Tambah & Chat',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  if (!isUsernameSearch &&
                                      filteredPersonalChats.isNotEmpty) ...[
                                    const Divider(height: 20),
                                    const Text(
                                      'Riwayat Obrolan',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF2D3142),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ],

                                if (!isUsernameSearch &&
                                    filteredPersonalChats.isEmpty &&
                                    query.isEmpty)
                                  SizedBox(
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.42,
                                    child: Center(
                                      child: Text(
                                        'Belum ada Match.\nYuk swipe kanan di Discover atau cari @username!',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  )
                                else if (!isUsernameSearch)
                                  ...filteredPersonalChats.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final chat = entry.value;
                                    final matchId = chat['matchId'] as int?;
                                    final partnerId = chat['partnerId'] as int?;
                                    final partnerName =
                                        chat['partnerName']?.toString() ??
                                        'Pengguna';
                                    final partnerCity =
                                        chat['partnerCity']?.toString() ??
                                        'Online';
                                    final partnerPhoto = chat['partnerPhoto']
                                        ?.toString();
                                    final lastMsg =
                                        chat['lastMessage']?.toString() ??
                                        'Baru saja match! Sapa sekarang 👋';
                                    final avatarColor =
                                        _avatarPalette[index %
                                            _avatarPalette.length];

                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: _buildChatTile(
                                        context: context,
                                        matchId: matchId,
                                        partnerId: partnerId,
                                        title: partnerName,
                                        subtitle: lastMsg,
                                        time: 'Match',
                                        avatarColor: avatarColor,
                                        avatarUrl: partnerPhoto,
                                        isGroup: false,
                                        roomSubtitle: partnerCity,
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),

                    // TAB 2: KOMUNITAS REAL
                    _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFF4D6D),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAllData,
                            color: const Color(0xFFFF4D6D),
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: Color(0xFFFF4D6D),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Komunitasku (${joinedCommunities.length})',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF2D3142),
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: _showCreateCommunityDialog,
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: 18,
                                      ),
                                      label: const Text(
                                        'Buat Komunitas',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFFF4D6D,
                                        ),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (joinedCommunities.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: const Color(0xFFFFCCD5),
                                      ),
                                    ),
                                    child: Text(
                                      query.isNotEmpty
                                          ? 'Komunitas yang diikuti tidak cocok dengan "$query"'
                                          : 'Kamu belum bergabung ke komunitas mana pun.\nGabung komunitas disarankan di bawah atau buat baru!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                    ),
                                  )
                                else
                                  ...joinedCommunities.asMap().entries.map((e) {
                                    final idx = e.key;
                                    final group = e.value;
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: _buildChatTile(
                                        context: context,
                                        communityId: group['id'] as int,
                                        isJoined: true,
                                        title: group['name'] as String,
                                        subtitle:
                                            group['lastMessage'] as String,
                                        time: '',
                                        avatarColor:
                                            _avatarPalette[idx %
                                                _avatarPalette.length],
                                        isGroup: true,
                                        roomSubtitle:
                                            group['members'] as String,
                                        isOwner: group['isOwner'] == true,
                                      ),
                                    );
                                  }),

                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: const Color(0xFFFF4D6D)
                                              .withValues(alpha: 0.35),
                                          thickness: 1.2,
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.85,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFFFCCD5),
                                          ),
                                        ),
                                        child: const Text(
                                          'Komunitas Disarankan',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFFF4D6D),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: const Color(0xFFFF4D6D)
                                              .withValues(alpha: 0.35),
                                          thickness: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (suggestedCommunities.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Text(
                                        'Semua komunitas yang tersedia sudah kamu ikuti! 🎉',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ...suggestedCommunities.asMap().entries.map((
                                    e,
                                  ) {
                                    final idx = e.key;
                                    final group = e.value;
                                    final commId = group['id'] as int;
                                    final commName = group['name'] as String;
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: _buildChatTile(
                                        context: context,
                                        communityId: commId,
                                        isJoined: false,
                                        title: commName,
                                        subtitle:
                                            group['lastMessage'] as String,
                                        time: '',
                                        avatarColor:
                                            _avatarPalette[(idx + 1) %
                                                _avatarPalette.length],
                                        isGroup: true,
                                        roomSubtitle:
                                            group['members'] as String,
                                        onJoinTap: () =>
                                            _joinCommunity(commId, commName),
                                      ),
                                    );
                                  }),
                              ],
                            ),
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
    int? matchId,
    int? partnerId,
    int? communityId,
    bool isJoined = true,
    required String title,
    required String subtitle,
    required String time,
    required Color avatarColor,
    String? avatarUrl,
    required bool isGroup,
    required String roomSubtitle,
    bool isOwner = false,
    VoidCallback? onJoinTap,
  }) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatRoomPage(
              matchId: matchId,
              partnerId: partnerId,
              communityId: communityId,
              isJoined: isJoined,
              title: title,
              subtitle: roomSubtitle,
              avatarColor: avatarColor,
              avatarUrl: avatarUrl,
              isGroup: isGroup,
            ),
          ),
        );
        _loadAllData();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isOwner
              ? Border.all(
                  color: const Color(0xFFFF4D6D).withValues(alpha: 0.35),
                  width: 1.2,
                )
              : null,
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
            _buildUserAvatar(
              radius: 26,
              bgColor: avatarColor,
              photoUrl: avatarUrl,
              isGroup: isGroup,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                      ),
                      if (isOwner) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE5EC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Admin',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFF4D6D),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isGroup && !isJoined && onJoinTap != null)
              OutlinedButton(
                onPressed: onJoinTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF4D6D),
                  side: const BorderSide(color: Color(0xFFFF4D6D), width: 1.4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Gabung',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              )
            else if (time.isNotEmpty)
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

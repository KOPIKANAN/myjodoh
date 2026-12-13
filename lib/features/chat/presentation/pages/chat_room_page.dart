import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/datasources/chat_remote_datasource.dart';
import 'user_profile_detail_page.dart';

class ChatRoomPage extends StatefulWidget {
  final int? matchId;
  final int? partnerId;
  final int? communityId;
  final bool isJoined;
  final String title;
  final String subtitle;
  final Color avatarColor;
  final String? avatarUrl;
  final bool isGroup;

  const ChatRoomPage({
    super.key,
    this.matchId,
    this.partnerId,
    this.communityId,
    this.isJoined = true,
    required this.title,
    required this.subtitle,
    required this.avatarColor,
    this.avatarUrl,
    this.isGroup = false,
  });

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final _chatDatasource = ChatRemoteDatasource();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  bool _isJoining = false;
  late bool _hasJoined;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _hasJoined = widget.isJoined;
    _loadMessages(isInitial: true);
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!_isSending) {
        _loadMessages(isInitial: false);
      }
    });
  }

  Future<void> _loadMessages({bool isInitial = false}) async {
    try {
      final List<Map<String, dynamic>> data;
      if (widget.isGroup && widget.communityId != null) {
        data = await _chatDatasource.getCommunityMessages(widget.communityId!);
      } else if (widget.matchId != null) {
        data = await _chatDatasource.getMessages(widget.matchId!);
      } else {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      if (!mounted) return;

      final mappedMessages = data.map((msg) {
        return {
          'id': msg['id'],
          'sender': msg['senderName'] ?? widget.title,
          'text': msg['message'] ?? '',
          'isMe': msg['isMe'] == true,
          'time': _formatTime(msg['createdAt']?.toString()),
        };
      }).toList();

      final hasChanged =
          mappedMessages.length != _messages.length ||
          (mappedMessages.isNotEmpty &&
              _messages.isNotEmpty &&
              mappedMessages.last['id'] != _messages.last['id']);

      if (isInitial || hasChanged) {
        final isNewArrival = mappedMessages.length > _messages.length;
        setState(() {
          _messages = mappedMessages;
          _isLoading = false;
        });
        if (isInitial || isNewArrival) {
          _scrollToBottom();
        }
      }
    } catch (e) {
      if (!mounted) return;
      if (isInitial) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmDeleteSingleMessage(Map<String, dynamic> msg) async {
    if (msg['isMe'] != true || msg['id'] == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Pesan?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D3142),
          ),
        ),
        content: Text(
          'Pesan "${msg['text']}" akan dihapus secara permanen untuk kedua pihak.',
          style: const TextStyle(color: Color(0xFF4F5D75)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final msgId = int.parse(msg['id'].toString());
      await _chatDatasource.deleteMessage(msgId);
      if (!mounted) return;
      setState(() {
        _messages.removeWhere((m) => m['id'] == msg['id']);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesan dihapus'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFFFF4D6D),
          duration: Duration(seconds: 2),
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

  Future<void> _confirmDeleteEntireChat() async {
    if (widget.isGroup || widget.matchId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Obrolan?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D3142),
          ),
        ),
        content: Text(
          'Seluruh riwayat pesan dengan ${widget.title} akan dihapus dan obrolan ini akan hilang dari daftar chat.',
          style: const TextStyle(color: Color(0xFF4F5D75)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Hapus Obrolan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _chatDatasource.deleteChatRoom(widget.matchId!);
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Obrolan dengan ${widget.title} telah dihapus'),
          behavior: SnackBarBehavior.floating,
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

  Future<void> _handleJoinCommunity() async {
    if (widget.communityId == null || _isJoining) return;
    setState(() => _isJoining = true);
    try {
      await _chatDatasource.joinCommunity(widget.communityId!);
      if (!mounted) return;
      setState(() {
        _hasJoined = true;
        _isJoining = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil bergabung ke ${widget.title}! 🎉'),
          backgroundColor: const Color(0xFFFF4D6D),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isJoining = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  String _formatTime(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Baru saja';
    final dt = DateTime.tryParse(isoString)?.toLocal();
    if (dt == null) return 'Baru saja';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    _messageController.clear();
    setState(() => _isSending = true);

    try {
      final Map<String, dynamic> saved;
      if (widget.isGroup && widget.communityId != null) {
        saved = await _chatDatasource.sendCommunityMessage(
          communityId: widget.communityId!,
          message: text,
        );
      } else if (widget.matchId != null) {
        saved = await _chatDatasource.sendMessage(
          matchId: widget.matchId!,
          message: text,
        );
      } else {
        setState(() => _isSending = false);
        return;
      }

      if (!mounted) return;
      setState(() {
        _messages.add({
          'id': saved['id'],
          'sender': 'Saya',
          'text': saved['message'] ?? text,
          'isMe': true,
          'time': _formatTime(saved['createdAt']?.toString()),
        });
        _isSending = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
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
    final hasPhoto =
        !widget.isGroup &&
        widget.avatarUrl != null &&
        widget.avatarUrl!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: const Color(0xFF2D3142),
        titleSpacing: 0,
        title: InkWell(
          onTap: (!widget.isGroup && widget.partnerId != null)
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserProfileDetailPage(
                        userId: widget.partnerId!,
                        initialName: widget.title,
                        initialCity: widget.subtitle,
                        initialPhotoUrl: widget.avatarUrl,
                      ),
                    ),
                  );
                }
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: widget.avatarColor,
                  backgroundImage: hasPhoto
                      ? NetworkImage(widget.avatarUrl!)
                      : null,
                  child: !hasPhoto
                      ? Icon(
                          widget.isGroup
                              ? Icons.groups_rounded
                              : Icons.person_rounded,
                          color: Colors.white,
                          size: 20,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (!widget.isGroup && widget.matchId != null)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: Color(0xFF2D3142),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onSelected: (value) {
                if (value == 'delete_chat') {
                  _confirmDeleteEntireChat();
                } else if (value == 'view_profile' &&
                    widget.partnerId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserProfileDetailPage(
                        userId: widget.partnerId!,
                        initialName: widget.title,
                        initialCity: widget.subtitle,
                        initialPhotoUrl: widget.avatarUrl,
                      ),
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                if (widget.partnerId != null)
                  const PopupMenuItem(
                    value: 'view_profile',
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 19,
                          color: Color(0xFF2D3142),
                        ),
                        SizedBox(width: 10),
                        Text('Lihat Profil'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete_chat',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: Color(0xFFFF4D6D),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Hapus Obrolan',
                        style: TextStyle(
                          color: Color(0xFFFF4D6D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.55, 1.0],
            colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFF4D6D),
                      ),
                    )
                  : _messages.isEmpty
                  ? Center(
                      child: Text(
                        'Kirim pesan pertama ke ${widget.title} 👋',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final bool isMe = msg['isMe'] == true;

                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onLongPress: isMe
                                  ? () => _confirmDeleteSingleMessage(msg)
                                  : null,
                              onSecondaryTap: isMe
                                  ? () => _confirmDeleteSingleMessage(msg)
                                  : null,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isMe ? 16 : 4),
                                bottomRight: Radius.circular(isMe ? 4 : 16),
                              ),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.75,
                                ),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? const Color(0xFFFF4D6D)
                                      : Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft: Radius.circular(isMe ? 16 : 4),
                                    bottomRight: Radius.circular(isMe ? 4 : 16),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (widget.isGroup && !isMe) ...[
                                      Text(
                                        msg['sender'] as String,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFFF4D6D),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                    ],
                                    Text(
                                      msg['text'] as String,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isMe
                                            ? Colors.white
                                            : const Color(0xFF2D3142),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      msg['time'] as String,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isMe
                                            ? Colors.white70
                                            : Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: (widget.isGroup && !_hasJoined)
                    ? SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isJoining ? null : _handleJoinCommunity,
                          icon: const Icon(Icons.group_add_rounded, size: 20),
                          label: Text(
                            _isJoining
                                ? 'Memproses...'
                                : 'Gabung Komunitas untuk Ikut Mengobrol',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF4D6D),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              onSubmitted: (_) => _sendMessage(),
                              decoration: InputDecoration(
                                hintText: 'Tulis pesan...',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade400,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFFFF0F3),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _sendMessage,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF4D6D),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

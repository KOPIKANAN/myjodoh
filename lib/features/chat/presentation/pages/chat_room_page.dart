import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/datasources/chat_remote_datasource.dart';

class ChatRoomPage extends StatefulWidget {
  final int? matchId;
  final int? communityId;
  final bool isJoined;
  final String title;
  final String subtitle;
  final Color avatarColor;
  final bool isGroup;

  const ChatRoomPage({
    super.key,
    this.matchId,
    this.communityId,
    this.isJoined = true,
    required this.title,
    required this.subtitle,
    required this.avatarColor,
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

      final hasNewMessage = mappedMessages.length != _messages.length;

      if (isInitial || hasNewMessage) {
        setState(() {
          _messages = mappedMessages;
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (!mounted) return;
      if (isInitial) {
        setState(() => _isLoading = false);
      }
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: const Color(0xFF2D3142),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: widget.avatarColor,
              child: Icon(
                widget.isGroup ? Icons.groups_rounded : Icons.person_rounded,
                color: Colors.white,
                size: 20,
              ),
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
                        final bool isMe = msg['isMe'] as bool;

                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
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
                                  color: Colors.black.withValues(alpha: 0.05),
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

// lib/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../constants/app_theme.dart';
import '../constants/app_constants.dart';
import '../models/chat_message_model.dart';
import '../models/device_model.dart';
import '../services/chat_service.dart';
import '../widgets/app_widgets.dart';

class ChatScreen extends StatefulWidget {
  final DeviceModel device;
  const ChatScreen({super.key, required this.device});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<ChatMessage> _messages = [];
  bool _loading    = true;
  bool _sending    = false;
  String _myEmail  = '';
  String _myRole   = '';
  final _messageCtrl = TextEditingController();
  final _scrollCtrl  = ScrollController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _myEmail = prefs.getString(AppConstants.userEmailKey) ?? '';
    _myRole  = prefs.getString(AppConstants.roleKey) ?? 'User';
    await _load();
  }

  Future<void> _load() async {
    final result = await ChatService.getMessages(widget.device.id);
    if (mounted) {
      setState(() {
        _messages = result.data ?? [];
        _loading  = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty) return;
    _messageCtrl.clear();

    // Optimistic update
    final optimistic = ChatMessage(
      id:        'temp_${DateTime.now().millisecondsSinceEpoch}',
      deviceId:  widget.device.id,
      sender:    _myEmail,
      text:      text,
      timestamp: DateTime.now(),
    );
    setState(() {
      _messages.add(optimistic);
      _sending = false;
    });
    _scrollToBottom();

    // POST { sender: email, text: message }
    final result = await ChatService.sendMessage(
      deviceId: widget.device.id,
      sender:   _myEmail,
      text:     text,
    );

    if (!result.success && mounted) {
      setState(() => _messages.remove(optimistic));
      showAppSnackbar(context, result.error ?? 'Failed to send', isError: true);
    }
  }

  bool _isMe(ChatMessage msg) => msg.sender == _myEmail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        title: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppTheme.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.devices, color: AppTheme.white, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.device.name,
                      style: const TextStyle(fontSize: 15)),
                  Text(
                    widget.device.isOnline ? 'Online' : 'Offline',
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.device.isOnline
                          ? AppTheme.success
                          : AppTheme.darkGray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Messages list ───────────────────────────────────
          Expanded(
            child: _loading
                ? const LoadingState()
                : _messages.isEmpty
                    ? const EmptyState(
                        icon: Icons.chat_bubble_outline,
                        title: 'No Messages Yet',
                        subtitle: 'Be the first to send a message',
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) {
                          final msg      = _messages[i];
                          final isMe     = _isMe(msg);
                          final showName = i == 0 ||
                              _messages[i - 1].sender != msg.sender;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _MessageBubble(
                              message:    msg,
                              isMe:       isMe,
                              showAvatar: showName,
                            ),
                          ).animate(delay: (i * 20).ms).fadeIn(duration: 200.ms);
                        },
                      ),
          ),
          // ── Input bar ───────────────────────────────────────
          Container(
            color: AppTheme.white,
            padding: EdgeInsets.only(
              left: 16, right: 16, top: 12,
              bottom: MediaQuery.of(context).padding.bottom + 12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.lightGray,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _messageCtrl,
                      style: Theme.of(context).textTheme.bodyLarge,
                      decoration: const InputDecoration(
                        hintText: 'Message...',
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 44, height: 44,
                    decoration: const BoxDecoration(
                      color: AppTheme.black,
                      shape: BoxShape.circle,
                    ),
                    child: _sending
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.white),
                            ),
                          )
                        : const Icon(Icons.send_rounded,
                            color: AppTheme.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final bool showAvatar;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.showAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('h:mm a').format(message.timestamp);
    return Row(
      mainAxisAlignment:
          isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMe) ...[
          showAvatar
              ? AppAvatar(name: message.displayName, size: 28)
              : const SizedBox(width: 28),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (showAvatar && !isMe)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3, left: 2),
                  child: Text(
                    message.displayName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkGray,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isMe ? AppTheme.black : AppTheme.white,
                  borderRadius: BorderRadius.only(
                    topLeft:     const Radius.circular(16),
                    topRight:    const Radius.circular(16),
                    bottomLeft:  Radius.circular(isMe ? 16 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 16),
                  ),
                  border: isMe ? null : Border.all(color: AppTheme.divider),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: TextStyle(
                    fontSize: 14,
                    color: isMe ? AppTheme.white : AppTheme.black,
                    height: 1.4,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 3, left: 2, right: 2),
                child: Text(timeStr,
                    style: const TextStyle(
                        fontSize: 10, color: AppTheme.darkGray)),
              ),
            ],
          ),
        ),
        if (isMe) const SizedBox(width: 4),
      ],
    );
  }
}

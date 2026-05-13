import 'package:flutter/material.dart';
import '../../models/chat_model.dart';
import '../../services/chat_service.dart';
import '../../utils/token_storage.dart';
import '../../utils/date_helpers.dart';

class ChatRoomScreen extends StatefulWidget {
  final ChatModel chat;
  const ChatRoomScreen({super.key, required this.chat});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _service = ChatService();
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<MessageModel> _messages = [];
  bool _loading = true;
  String? _myUserId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final user = await TokenStorage.getUser();
    _myUserId = user['userId'];
    await _loadMessages();
    await _service.markAsRead(widget.chat.chatId);
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    try {
      final msgs = await _service.getChatHistory(widget.chat.chatId);
      setState(() => _messages = msgs);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    try {
      await _service.sendMessage(
        receiverId: _myUserId == widget.chat.ownerId ? widget.chat.renterId : widget.chat.ownerId,
        propertyId: widget.chat.propertyId,
        content: text,
      );
      await _loadMessages();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to send: $e')));
    }
  }

  @override
  void dispose() { _msgCtrl.dispose(); _scrollCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF8F9FA),
    appBar: AppBar(
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.chat.otherUserName ?? 'Chat', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        if (widget.chat.propertyName != null)
          Text(widget.chat.propertyName!, style: const TextStyle(fontSize: 12, color: Color(0xFFDCA73E), fontWeight: FontWeight.w500)),
      ]),
      leading: const BackButton(),
    ),
    body: Column(children: [
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
            : ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) => _buildBubble(_messages[i]),
              ),
      ),
      _buildInputBar(),
    ]),
  );

  Widget _buildBubble(MessageModel msg) {
    final isMe = msg.senderId == _myUserId;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFDCA73E) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
        ),
        child: Column(crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
          Text(msg.content, style: TextStyle(color: isMe ? Colors.white : const Color(0xFF1A1A2E), fontSize: 14, height: 1.4)),
          const SizedBox(height: 4),
          if (msg.createdAt != null)
            Text(DateHelpers.timeAgo(msg.createdAt!), style: TextStyle(color: (isMe ? Colors.white : Colors.grey).withOpacity(0.7), fontSize: 10)),
        ]),
      ),
    );
  }

  Widget _buildInputBar() => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    decoration: const BoxDecoration(color: Colors.white),
    child: Row(children: [
      Expanded(
        child: TextField(
          controller: _msgCtrl,
          decoration: InputDecoration(
            hintText: 'Type a message...',
            fillColor: const Color(0xFFF0F2F5),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          ),
          onSubmitted: (_) => _sendMessage(),
        ),
      ),
      const SizedBox(width: 10),
      GestureDetector(
        onTap: _sendMessage,
        child: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: const Color(0xFFDCA73E), shape: BoxShape.circle),
          child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
        ),
      ),
    ]),
  );
}

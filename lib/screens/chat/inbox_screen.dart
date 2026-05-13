import 'package:flutter/material.dart';
import '../../models/chat_model.dart';
import '../../services/chat_service.dart';
import '../../utils/date_helpers.dart';
import 'chat_room_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _service = ChatService();
  List<ChatModel> _chats = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final chats = await _service.getInbox();
      setState(() => _chats = chats);
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF8F9FA),
    appBar: AppBar(title: const Text('Messages'), centerTitle: false),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
        : _chats.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 70, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                const Text('No conversations yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ]))
            : RefreshIndicator(
                onRefresh: _load,
                color: const Color(0xFFDCA73E),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _chats.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 80),
                  itemBuilder: (_, i) => _buildChatTile(_chats[i]),
                ),
              ),
  );

  Widget _buildChatTile(ChatModel chat) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    leading: CircleAvatar(
      radius: 26,
      backgroundColor: const Color(0xFFDCA73E),
      child: Text(
        (chat.otherUserName ?? '?')[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
      ),
    ),
    title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(child: Text(chat.otherUserName ?? 'User', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), overflow: TextOverflow.ellipsis)),
      if (chat.lastMessageAt != null)
        Text(DateHelpers.timeAgo(chat.lastMessageAt!), style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
    ]),
    subtitle: Row(children: [
      Expanded(child: Text(chat.lastMessage ?? 'No messages yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 13), overflow: TextOverflow.ellipsis)),
      if (chat.unreadCount > 0)
        Container(
          margin: const EdgeInsets.only(left: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: const Color(0xFFDCA73E), borderRadius: BorderRadius.circular(10)),
          child: Text('${chat.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
    ]),
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatRoomScreen(chat: chat))).then((_) => _load()),
  );
}

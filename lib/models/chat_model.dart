class ChatModel {
  final String chatId;
  final String ownerId;
  final String renterId;
  final int propertyId;
  final DateTime? createdAt;

  // Populated from join
  final String? otherUserName;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final String? propertyName;

  ChatModel({
    required this.chatId,
    required this.ownerId,
    required this.renterId,
    required this.propertyId,
    this.createdAt,
    this.otherUserName,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.propertyName,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json['chat_id'] ?? '',
      ownerId: json['owner_id'] ?? '',
      renterId: json['renter_id'] ?? '',
      propertyId: int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      otherUserName: json['other_user_name'] ??
          ((json['other_first_name'] != null)
              ? '${json['other_first_name']} ${json['other_second_name'] ?? ''}'
              : null),
      lastMessage: json['last_message'],
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.tryParse(json['last_message_at'])
          : null,
      unreadCount: int.tryParse(json['unread_count']?.toString() ?? '0') ?? 0,
      propertyName: json['property_name'],
    );
  }
}

class MessageModel {
  final String messageId;
  final String chatId;
  final String senderId;
  final String content;
  final bool isRead;
  final DateTime? createdAt;

  MessageModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.isRead = false,
    this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      messageId: json['message_id'] ?? '',
      chatId: json['chat_id'] ?? '',
      senderId: json['sender_id'] ?? '',
      content: json['content'] ?? '',
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }
}

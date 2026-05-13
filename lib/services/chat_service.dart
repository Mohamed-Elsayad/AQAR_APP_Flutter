import '../config/app_config.dart';
import '../models/chat_model.dart';
import 'api_service.dart';

class ChatService {
  final ApiService _api = ApiService();

  Future<List<ChatModel>> getInbox() async {
    final response = await _api.get(AppConfig.chatInbox);
    final List data = response.data is List ? response.data : response.data['chats'] ?? [];
    return data.map((e) => ChatModel.fromJson(e)).toList();
  }

  Future<List<MessageModel>> getChatHistory(String chatId) async {
    final response = await _api.get('${AppConfig.chatHistory}/$chatId');
    final List data = response.data is List ? response.data : response.data['messages'] ?? [];
    return data.map((e) => MessageModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> sendMessage({
    required String receiverId,
    required int propertyId,
    required String content,
  }) async {
    final response = await _api.post(
      AppConfig.chatSend,
      data: {
        'receiver_id': receiverId,
        'property_id': propertyId,
        'content': content,
      },
    );
    return response.data;
  }

  Future<void> markAsRead(String chatId) async {
    await _api.patch('${AppConfig.chatRead}/$chatId');
  }
}

import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../utils/token_storage.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  io.Socket? _socket;
  final _notificationController = StreamController<Map<String, dynamic>>.broadcast();
  final _chatController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get notifications => _notificationController.stream;
  Stream<Map<String, dynamic>> get chatMessages => _chatController.stream;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    if (_socket != null && _socket!.connected) return;

    final token = await TokenStorage.getToken();
    if (token == null) return;

    _socket = io.io(AppConfig.baseUrl, io.OptionBuilder()
      .setTransports(['websocket'])
      .setAuth({'token': token})
      .enableAutoConnect()
      .build());

    _socket!.onConnect((_) {
      print('✅ Connected to Socket.IO server');
    });

    _socket!.onDisconnect((_) {
      print('❌ Disconnected from Socket.IO server');
    });

    _socket!.onConnectError((err) {
      print('⚠️ Connection Error: $err');
    });

    // Listen for notifications
    _socket!.on('new_notification', (data) {
      _notificationController.add(data);
    });

    // Listen for chat messages
    _socket!.on('new_chat_message', (data) {
      _chatController.add(data);
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  void dispose() {
    _notificationController.close();
    _chatController.close();
    disconnect();
  }
}

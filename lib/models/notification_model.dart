class NotificationModel {
  final String notificationId;
  final String sender;
  final String receiver;
  final String eventType;
  final String title;
  final String? body;
  final Map<String, dynamic>? metadata;
  final bool viewed;
  final DateTime? createdAt;

  NotificationModel({
    required this.notificationId,
    required this.sender,
    required this.receiver,
    required this.eventType,
    required this.title,
    this.body,
    this.metadata,
    this.viewed = false,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notification_id'] ?? '',
      sender: json['sender'] ?? '',
      receiver: json['receiver'] ?? '',
      eventType: json['event_type'] ?? '',
      title: json['notification_title'] ?? '',
      body: json['notification_body'],
      metadata: json['metadata'] is Map
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      viewed: json['viewed'] == true || json['viewed'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  NotificationModel copyWith({
    String? notificationId,
    String? sender,
    String? receiver,
    String? eventType,
    String? title,
    String? body,
    Map<String, dynamic>? metadata,
    bool? viewed,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      notificationId: notificationId ?? this.notificationId,
      sender: sender ?? this.sender,
      receiver: receiver ?? this.receiver,
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      body: body ?? this.body,
      metadata: metadata ?? this.metadata,
      viewed: viewed ?? this.viewed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

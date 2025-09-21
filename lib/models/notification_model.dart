enum NotificationType {
  payment,
  request,
  invoice,
  system,
}
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String message;  // Add message property
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? userId;
  final Map<String, dynamic>? data;
  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.message,  // Add message parameter
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.userId,
    this.data,
  });
  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? message,
    NotificationType? type,
    DateTime? createdAt,
    bool? isRead,
    String? userId,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      message: message ?? this.message,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      userId: userId ?? this.userId,
      data: data ?? this.data,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'message': message,
      'type': type.name,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
      'user_id': userId,
      'data': data,
    };
  }
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      message: json['message'] ?? json['body'], // Use body as fallback
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.system,
      ),
      createdAt: DateTime.parse(json['created_at']),
      isRead: json['is_read'] ?? false,
      userId: json['user_id'],
      data: json['data'],
    );
  }
}

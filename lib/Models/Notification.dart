class Notification {
  final int? notificationId;
  final int accountId;
  final String message;
  final String? createdDate;
  final int isRead; // 0 for false, 1 for true

  Notification({
    this.notificationId,
    required this.accountId,
    required this.message,
    this.createdDate,
    this.isRead = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'account_id': accountId,
      'message': message,
      'created_date': createdDate,
      'is_read': isRead,
    };
  }

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      notificationId: json['notification_id'] as int?,
      accountId: json['account_id'] as int,
      message: json['message'] as String,
      createdDate: json['created_date'] as String?,
      isRead: json['is_read'] as int? ?? 0,
    );
  }
}

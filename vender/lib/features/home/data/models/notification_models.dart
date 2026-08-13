class NotificationModel {
  final int id;
  final int? restaurantId;
  final String type; // new_order, settlement_completed, review_received, menu_reminder, restaurant_approval, system_announcement
  final String priority; // high, normal
  final String? actionType; // order, earnings, review, menu, system
  final String? actionId;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;

  NotificationModel({
    required this.id,
    this.restaurantId,
    required this.type,
    required this.priority,
    this.actionType,
    this.actionId,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      restaurantId: json['restaurant_id'] != null ? int.tryParse(json['restaurant_id'].toString()) : null,
      type: json['type'] ?? 'system_announcement',
      priority: json['priority'] ?? 'normal',
      actionType: json['action_type'],
      actionId: json['action_id']?.toString(),
      title: json['title'] ?? 'Notification',
      message: json['message'] ?? '',
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'type': type,
      'priority': priority,
      'action_type': actionType,
      'action_id': actionId,
      'title': title,
      'message': message,
      'is_read': isRead,
      'created_at': createdAt,
    };
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      restaurantId: restaurantId,
      type: type,
      priority: priority,
      actionType: actionType,
      actionId: actionId,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

class NotificationFilterModel {
  final String timeRange; // All, Today, Yesterday, Last 7 Days
  final String status; // All, Unread, Read
  final bool highPriorityOnly;
  final String category; // All, Orders, Settlements, Reviews, System

  NotificationFilterModel({
    this.timeRange = 'All',
    this.status = 'All',
    this.highPriorityOnly = false,
    this.category = 'All',
  });

  NotificationFilterModel copyWith({
    String? timeRange,
    String? status,
    bool? highPriorityOnly,
    String? category,
  }) {
    return NotificationFilterModel(
      timeRange: timeRange ?? this.timeRange,
      status: status ?? this.status,
      highPriorityOnly: highPriorityOnly ?? this.highPriorityOnly,
      category: category ?? this.category,
    );
  }
}

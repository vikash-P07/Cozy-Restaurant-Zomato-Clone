class NotificationModel {
  final int id;
  final String title;
  final String description;
  final String type; // orders, offers, payments, wallet, system
  final DateTime createdAt;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      type: json['type'] as String? ?? 'system',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      isRead: json['is_read'] == true || json['is_read'] == 1,
    );
  }
}

class NotificationSettingsModel {
  final bool orderNotifications;
  final bool offerNotifications;
  final bool paymentNotifications;
  final bool walletNotifications;
  final bool smsNotifications;
  final bool emailNotifications;
  final bool pushNotifications;

  const NotificationSettingsModel({
    this.orderNotifications = true,
    this.offerNotifications = true,
    this.paymentNotifications = true,
    this.walletNotifications = true,
    this.smsNotifications = false,
    this.emailNotifications = true,
    this.pushNotifications = true,
  });

  NotificationSettingsModel copyWith({
    bool? orderNotifications,
    bool? offerNotifications,
    bool? paymentNotifications,
    bool? walletNotifications,
    bool? smsNotifications,
    bool? emailNotifications,
    bool? pushNotifications,
  }) {
    return NotificationSettingsModel(
      orderNotifications: orderNotifications ?? this.orderNotifications,
      offerNotifications: offerNotifications ?? this.offerNotifications,
      paymentNotifications: paymentNotifications ?? this.paymentNotifications,
      walletNotifications: walletNotifications ?? this.walletNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
    );
  }
}

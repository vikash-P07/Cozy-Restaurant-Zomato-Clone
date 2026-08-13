class RecentOrder {
  final int id;
  final String orderCode;
  final String customerName;
  final double amount;
  final String paymentStatus;
  final String status;
  final String createdAtFormatted;

  RecentOrder({
    required this.id,
    required this.orderCode,
    required this.customerName,
    required this.amount,
    required this.paymentStatus,
    required this.status,
    required this.createdAtFormatted,
  });

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    return RecentOrder(
      id: json['id'] as int? ?? 0,
      orderCode: json['order_code'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? 'Customer',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['payment_status'] as String? ?? 'Unpaid',
      status: json['status'] as String? ?? 'Pending',
      createdAtFormatted: json['created_at_formatted'] as String? ?? 'just now',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_code': orderCode,
      'customer_name': customerName,
      'amount': amount,
      'payment_status': paymentStatus,
      'status': status,
      'created_at_formatted': createdAtFormatted,
    };
  }
}

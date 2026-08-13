class EarningsPeriod {
  final double gross;
  final double commission;
  final double gst;
  final double net;

  EarningsPeriod({
    required this.gross,
    required this.commission,
    required this.gst,
    required this.net,
  });

  factory EarningsPeriod.fromJson(Map<String, dynamic> json) {
    return EarningsPeriod(
      gross: (json['gross'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      gst: (json['gst'] as num?)?.toDouble() ?? 0.0,
      net: (json['net'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class EarningsDashboardModel {
  final EarningsPeriod today;
  final EarningsPeriod weekly;
  final EarningsPeriod monthly;
  final EarningsPeriod lifetime;
  final int completedOrders;
  final double averageOrderValue;

  EarningsDashboardModel({
    required this.today,
    required this.weekly,
    required this.monthly,
    required this.lifetime,
    required this.completedOrders,
    required this.averageOrderValue,
  });

  factory EarningsDashboardModel.fromJson(Map<String, dynamic> json) {
    final metrics = json['metrics'] as Map<String, dynamic>? ?? {};
    return EarningsDashboardModel(
      today: EarningsPeriod.fromJson(json['today'] as Map<String, dynamic>? ?? {}),
      weekly: EarningsPeriod.fromJson(json['weekly'] as Map<String, dynamic>? ?? {}),
      monthly: EarningsPeriod.fromJson(json['monthly'] as Map<String, dynamic>? ?? {}),
      lifetime: EarningsPeriod.fromJson(json['lifetime'] as Map<String, dynamic>? ?? {}),
      completedOrders: metrics['completed_orders'] as int? ?? 0,
      averageOrderValue: (metrics['average_order_value'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SettlementModel {
  final int id;
  final String settlementCode;
  final String settlementDate;
  final double grossAmount;
  final double commission;
  final double gst;
  final double netAmount;
  final String status;
  final String type;
  final int ordersCount;

  SettlementModel({
    required this.id,
    required this.settlementCode,
    required this.settlementDate,
    required this.grossAmount,
    required this.commission,
    required this.gst,
    required this.netAmount,
    required this.status,
    required this.type,
    required this.ordersCount,
  });

  factory SettlementModel.fromJson(Map<String, dynamic> json) {
    return SettlementModel(
      id: json['id'] as int? ?? 0,
      settlementCode: json['settlement_code'] as String? ?? '',
      settlementDate: json['settlement_date'] as String? ?? '',
      grossAmount: (json['gross_amount'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      gst: (json['gst'] as num?)?.toDouble() ?? 0.0,
      netAmount: (json['net_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Pending',
      type: json['type'] as String? ?? '',
      ordersCount: json['orders_count'] as int? ?? 0,
    );
  }
}

class EarningsTransactionModel {
  final int id;
  final String orderCode;
  final double amount;
  final double subtotal;
  final double commission;
  final double gst;
  final double net;
  final String status;
  final String createdAt;

  EarningsTransactionModel({
    required this.id,
    required this.orderCode,
    required this.amount,
    required this.subtotal,
    required this.commission,
    required this.gst,
    required this.net,
    required this.status,
    required this.createdAt,
  });

  factory EarningsTransactionModel.fromJson(Map<String, dynamic> json) {
    return EarningsTransactionModel(
      id: json['id'] as int? ?? 0,
      orderCode: json['order_code'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      gst: (json['gst'] as num?)?.toDouble() ?? 0.0,
      net: (json['net'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Settled',
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class CommissionModel {
  final double commissionRate;
  final double gstRate;
  final double packagingChargeDefault;
  final double deliveryChargeDefault;

  CommissionModel({
    required this.commissionRate,
    required this.gstRate,
    required this.packagingChargeDefault,
    required this.deliveryChargeDefault,
  });

  factory CommissionModel.fromJson(Map<String, dynamic> json) {
    return CommissionModel(
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 12.0,
      gstRate: (json['gst_rate'] as num?)?.toDouble() ?? 18.0,
      packagingChargeDefault: (json['packaging_charge_default'] as num?)?.toDouble() ?? 20.0,
      deliveryChargeDefault: (json['delivery_charge_default'] as num?)?.toDouble() ?? 30.0,
    );
  }
}

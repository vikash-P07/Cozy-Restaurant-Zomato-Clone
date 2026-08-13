// ── Order Data Models ──────────────────────────────────────────────────────

class OrderRestaurant {
  final int id;
  final String name;
  final String? image;

  const OrderRestaurant({required this.id, required this.name, this.image});

  factory OrderRestaurant.fromJson(Map<String, dynamic> j) => OrderRestaurant(
        id: j['id'] as int? ?? 0,
        name: j['name'] as String? ?? 'Restaurant',
        image: j['image'] as String?,
      );
}

class OrderItemModel {
  final int id;
  final int foodId;
  final String name;
  final int quantity;
  final double price;
  final String? image;
  final String? variant;
  final List<String> addons;

  const OrderItemModel({
    required this.id,
    required this.foodId,
    required this.name,
    required this.quantity,
    required this.price,
    this.image,
    this.variant,
    this.addons = const [],
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
        id: j['id'] as int? ?? 0,
        foodId: j['food_id'] as int? ?? 0,
        name: j['name'] as String? ?? '',
        quantity: j['quantity'] as int? ?? 1,
        price: double.tryParse(j['price']?.toString() ?? '0') ?? 0,
        image: j['image'] as String?,
        variant: j['variant'] as String?,
        addons: (j['addons'] as List<dynamic>?)?.cast<String>() ?? const [],
      );
}

class OrderStatusEntry {
  final String status;
  final String? note;
  final String? actor;
  final DateTime? createdAt;

  const OrderStatusEntry({
    required this.status,
    this.note,
    this.actor,
    this.createdAt,
  });

  factory OrderStatusEntry.fromJson(Map<String, dynamic> j) => OrderStatusEntry(
        status: j['status'] as String? ?? '',
        note: j['note'] as String?,
        actor: j['actor'] as String?,
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'].toString())
            : null,
      );
}

class DeliveryPartnerInfo {
  final int id;
  final String name;
  final String? phone;

  const DeliveryPartnerInfo({required this.id, required this.name, this.phone});

  factory DeliveryPartnerInfo.fromJson(Map<String, dynamic> j) =>
      DeliveryPartnerInfo(
        id: j['id'] as int? ?? 0,
        name: j['name'] as String? ?? 'Driver',
        phone: j['phone'] as String?,
      );
}

class OrderModel {
  final int id;
  final String orderCode;
  final String status;
  final double amount;
  final double subtotal;
  final double deliveryTip;
  final double discountAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String? deliveryAddress;
  final String? eta;
  final bool isCancellable;
  final String? cancellationReason;
  final String? refundStatus;
  final double? refundAmount;
  final DateTime? createdAt;
  final OrderRestaurant restaurant;
  final List<OrderItemModel> items;
  final List<OrderStatusEntry> statusHistory;
  final DeliveryPartnerInfo? deliveryPartner;

  const OrderModel({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.amount,
    required this.subtotal,
    required this.deliveryTip,
    required this.discountAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.deliveryAddress,
    this.eta,
    required this.isCancellable,
    this.cancellationReason,
    this.refundStatus,
    this.refundAmount,
    this.createdAt,
    required this.restaurant,
    this.items = const [],
    this.statusHistory = const [],
    this.deliveryPartner,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: j['id'] as int? ?? 0,
        orderCode: j['order_code'] as String? ?? '',
        status: j['status'] as String? ?? 'Pending',
        amount: double.tryParse(j['amount']?.toString() ?? '0') ?? 0,
        subtotal: double.tryParse(j['subtotal']?.toString() ?? '0') ?? 0,
        deliveryTip: double.tryParse(j['delivery_tip']?.toString() ?? '0') ?? 0,
        discountAmount:
            double.tryParse(j['discount_amount']?.toString() ?? '0') ?? 0,
        paymentMethod: j['payment_method'] as String? ?? 'Cash on Delivery',
        paymentStatus: j['payment_status'] as String? ?? 'Pending',
        deliveryAddress: j['delivery_address'] as String?,
        eta: j['eta'] as String?,
        isCancellable: j['is_cancellable'] == true,
        cancellationReason: j['cancellation_reason'] as String?,
        refundStatus: j['refund_status'] as String?,
        refundAmount:
            j['refund_amount'] != null
                ? double.tryParse(j['refund_amount'].toString())
                : null,
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'].toString())
            : null,
        restaurant: j['restaurant'] != null
            ? OrderRestaurant.fromJson(
                Map<String, dynamic>.from(j['restaurant'] as Map))
            : const OrderRestaurant(id: 0, name: 'Restaurant'),
        items: (j['items'] as List<dynamic>?)
                ?.map((i) =>
                    OrderItemModel.fromJson(Map<String, dynamic>.from(i as Map)))
                .toList() ??
            [],
        statusHistory: (j['status_history'] as List<dynamic>?)
                ?.map((h) => OrderStatusEntry.fromJson(
                    Map<String, dynamic>.from(h as Map)))
                .toList() ??
            [],
        deliveryPartner: j['delivery_partner'] != null
            ? DeliveryPartnerInfo.fromJson(
                Map<String, dynamic>.from(j['delivery_partner'] as Map))
            : null,
      );

  // Convenience status checks
  bool get isActive => [
        'Pending', 'Restaurant Accepted', 'Preparing',
        'Ready For Pickup', 'Assigned To Driver', 'Picked Up', 'On The Way'
      ].contains(status);

  bool get isCompleted => status == 'Delivered';
  bool get isCancelled =>
      ['Cancelled', 'Rejected', 'Refunded'].contains(status);
}


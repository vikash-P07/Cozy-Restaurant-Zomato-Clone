class ActiveDeliveryModel {
  final String orderId;
  final String orderNumber;
  final String status; // 'out_for_delivery', 'picked_up', 'delivered', 'cancelled'
  final String deliveryStep; // 'navigate_to_restaurant', 'pickup_confirmation', 'navigate_to_customer', 'delivery_confirmation', 'success', 'failed'
  
  // Restaurant Details
  final String restaurantName;
  final String restaurantAddress;
  final String? restaurantPhone;
  final double restaurantLatitude;
  final double restaurantLongitude;

  // Customer Details
  final String customerName;
  final String customerAddress;
  final String? customerPhone;
  final double customerLatitude;
  final double customerLongitude;

  // Payment Info
  final String paymentMethod;
  final double orderAmount;
  final double deliveryFee;

  // Order Items
  final List<ActiveOrderItemModel> items;
  final String? specialInstructions;

  // OTP Verification
  final String? pickupOtp; // OTP expected from rider at restaurant
  final String? deliveryOtp; // OTP expected from rider at customer
  final String? failureReason;

  ActiveDeliveryModel({
    required this.orderId,
    required this.orderNumber,
    required this.status,
    required this.deliveryStep,
    required this.restaurantName,
    required this.restaurantAddress,
    this.restaurantPhone,
    required this.restaurantLatitude,
    required this.restaurantLongitude,
    required this.customerName,
    required this.customerAddress,
    this.customerPhone,
    required this.customerLatitude,
    required this.customerLongitude,
    required this.paymentMethod,
    required this.orderAmount,
    required this.deliveryFee,
    this.items = const [],
    this.specialInstructions,
    this.pickupOtp,
    this.deliveryOtp,
    this.failureReason,
  });

  ActiveDeliveryModel copyWith({
    String? status,
    String? deliveryStep,
    String? failureReason,
    List<ActiveOrderItemModel>? items,
  }) {
    return ActiveDeliveryModel(
      orderId: orderId,
      orderNumber: orderNumber,
      status: status ?? this.status,
      deliveryStep: deliveryStep ?? this.deliveryStep,
      restaurantName: restaurantName,
      restaurantAddress: restaurantAddress,
      restaurantPhone: restaurantPhone,
      restaurantLatitude: restaurantLatitude,
      restaurantLongitude: restaurantLongitude,
      customerName: customerName,
      customerAddress: customerAddress,
      customerPhone: customerPhone,
      customerLatitude: customerLatitude,
      customerLongitude: customerLongitude,
      paymentMethod: paymentMethod,
      orderAmount: orderAmount,
      deliveryFee: deliveryFee,
      items: items ?? this.items,
      specialInstructions: specialInstructions,
      pickupOtp: pickupOtp,
      deliveryOtp: deliveryOtp,
      failureReason: failureReason ?? this.failureReason,
    );
  }

  factory ActiveDeliveryModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['order_items'] as List? ?? [];
    
    // Determine the step based on order status if not explicitly sent
    String calculatedStep = 'navigate_to_restaurant';
    final statusStr = json['status']?.toString() ?? 'out_for_delivery';
    if (statusStr == 'picked_up') {
      calculatedStep = 'navigate_to_customer';
    } else if (statusStr == 'delivered') {
      calculatedStep = 'success';
    } else if (statusStr == 'cancelled' || statusStr == 'failed') {
      calculatedStep = 'failed';
    }

    return ActiveDeliveryModel(
      orderId: json['id']?.toString() ?? '',
      orderNumber: json['order_number'] ?? '#CD-0000',
      status: statusStr,
      deliveryStep: json['delivery_step'] ?? calculatedStep,
      restaurantName: json['restaurant_name'] ?? json['restaurant']?['name'] ?? 'Restaurant',
      restaurantAddress: json['pickup_address'] ?? json['restaurant']?['address'] ?? 'Pickup Address',
      restaurantPhone: json['restaurant_phone'] ?? json['restaurant']?['phone'],
      restaurantLatitude: double.tryParse(json['restaurant_lat']?.toString() ?? json['restaurant']?['latitude']?.toString() ?? '28.6139') ?? 28.6139,
      restaurantLongitude: double.tryParse(json['restaurant_lng']?.toString() ?? json['restaurant']?['longitude']?.toString() ?? '77.2090') ?? 77.2090,
      customerName: json['customer_name'] ?? 'Customer',
      customerAddress: json['delivery_address'] ?? 'Delivery Address',
      customerPhone: json['customer_phone'] ?? json['phone']?.toString(),
      customerLatitude: double.tryParse(json['customer_lat']?.toString() ?? json['latitude']?.toString() ?? '28.6149') ?? 28.6149,
      customerLongitude: double.tryParse(json['customer_lng']?.toString() ?? json['longitude']?.toString() ?? '77.2100') ?? 77.2100,
      paymentMethod: json['payment_method'] ?? 'Online Payment',
      orderAmount: double.tryParse(json['order_amount']?.toString() ?? json['total_amount']?.toString() ?? '0.0') ?? 0.0,
      deliveryFee: double.tryParse(json['earnings']?.toString() ?? json['delivery_fee']?.toString() ?? '40.0') ?? 40.0,
      items: rawItems.map((i) => ActiveOrderItemModel.fromJson(i)).toList(),
      specialInstructions: json['special_instructions'],
      pickupOtp: json['pickup_otp']?.toString() ?? '1234', // default fallback for testing
      deliveryOtp: json['delivery_otp']?.toString() ?? '5678', // default fallback for testing
      failureReason: json['failure_reason'],
    );
  }
}

class ActiveOrderItemModel {
  final String name;
  final int qty;
  final double price;
  final bool isChecked;

  ActiveOrderItemModel({
    required this.name,
    required this.qty,
    required this.price,
    this.isChecked = false,
  });

  ActiveOrderItemModel copyWith({bool? isChecked}) {
    return ActiveOrderItemModel(
      name: name,
      qty: qty,
      price: price,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  factory ActiveOrderItemModel.fromJson(Map<String, dynamic> json) {
    return ActiveOrderItemModel(
      name: json['name'] ?? 'Item',
      qty: int.tryParse(json['qty']?.toString() ?? json['quantity']?.toString() ?? '1') ?? 1,
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      isChecked: false,
    );
  }
}

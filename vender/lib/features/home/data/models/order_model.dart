class OrderModel {
  final int id;
  final String orderCode;
  final String status;
  final String eta;
  final String? specialInstructions;
  final String? cancellationReason;
  final String? createdAt;
  final String createdAtFormatted;
  final double distanceKm;
  final double amount;
  final String customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String deliveryAddress;
  final double latitude;
  final double longitude;
  final String paymentMethod;
  final String paymentStatus;
  final String? pickupOtp;
  final String? deliveryOtp;
  final FinancialsModel? financials;
  final List<OrderItemModel>? items;
  final List<OrderHistoryModel>? timeline;
  final RiderModel? rider;

  OrderModel({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.eta,
    this.specialInstructions,
    this.cancellationReason,
    this.createdAt,
    required this.createdAtFormatted,
    required this.distanceKm,
    required this.amount,
    required this.customerName,
    this.customerPhone,
    this.customerEmail,
    required this.deliveryAddress,
    required this.latitude,
    required this.longitude,
    required this.paymentMethod,
    required this.paymentStatus,
    this.pickupOtp,
    this.deliveryOtp,
    this.financials,
    this.items,
    this.timeline,
    this.rider,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List?;
    var timelineList = json['timeline'] as List?;
    
    return OrderModel(
      id: json['id'] as int? ?? 0,
      orderCode: json['order_code'] as String? ?? '',
      status: json['status'] as String? ?? '',
      eta: json['eta'] as String? ?? '',
      specialInstructions: json['special_instructions'] as String?,
      cancellationReason: json['cancellation_reason'] as String?,
      createdAt: json['created_at'] as String?,
      createdAtFormatted: json['created_at_formatted'] as String? ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      customerName: json['customer_name'] as String? ?? (json['customer']?['name'] as String? ?? ''),
      customerPhone: json['customer_phone'] as String? ?? (json['customer']?['phone'] as String?),
      customerEmail: json['customer_email'] as String? ?? (json['customer']?['email'] as String?),
      deliveryAddress: json['delivery_address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['payment_method'] as String? ?? 'Cash on Delivery',
      paymentStatus: json['payment_status'] as String? ?? 'Pending',
      pickupOtp: json['pickup_otp'] as String?,
      deliveryOtp: json['delivery_otp'] as String?,
      financials: json['financials'] != null 
          ? FinancialsModel.fromJson(json['financials'] as Map<String, dynamic>)
          : null,
      items: itemsList?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>)).toList(),
      timeline: timelineList?.map((e) => OrderHistoryModel.fromJson(e as Map<String, dynamic>)).toList(),
      rider: json['rider'] != null
          ? RiderModel.fromJson(json['rider'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_code': orderCode,
      'status': status,
      'eta': eta,
      'special_instructions': specialInstructions,
      'cancellation_reason': cancellationReason,
      'created_at': createdAt,
      'created_at_formatted': createdAtFormatted,
      'distance_km': distanceKm,
      'amount': amount,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'delivery_address': deliveryAddress,
      'latitude': latitude,
      'longitude': longitude,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'pickup_otp': pickupOtp,
      'delivery_otp': deliveryOtp,
      'financials': financials?.toJson(),
      'items': items?.map((e) => e.toJson()).toList(),
      'timeline': timeline?.map((e) => e.toJson()).toList(),
      'rider': rider?.toJson(),
    };
  }

  OrderModel copyWith({
    int? id,
    String? orderCode,
    String? status,
    String? eta,
    String? specialInstructions,
    String? cancellationReason,
    String? createdAt,
    String? createdAtFormatted,
    double? distanceKm,
    double? amount,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? deliveryAddress,
    double? latitude,
    double? longitude,
    String? paymentMethod,
    String? paymentStatus,
    String? pickupOtp,
    String? deliveryOtp,
    FinancialsModel? financials,
    List<OrderItemModel>? items,
    List<OrderHistoryModel>? timeline,
    RiderModel? rider,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderCode: orderCode ?? this.orderCode,
      status: status ?? this.status,
      eta: eta ?? this.eta,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt ?? this.createdAt,
      createdAtFormatted: createdAtFormatted ?? this.createdAtFormatted,
      distanceKm: distanceKm ?? this.distanceKm,
      amount: amount ?? this.amount,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      pickupOtp: pickupOtp ?? this.pickupOtp,
      deliveryOtp: deliveryOtp ?? this.deliveryOtp,
      financials: financials ?? this.financials,
      items: items ?? this.items,
      timeline: timeline ?? this.timeline,
      rider: rider ?? this.rider,
    );
  }
}

class OrderItemModel {
  final int id;
  final int foodId;
  final String name;
  final int quantity;
  final double price;
  final String? image;
  final bool isVeg;
  final String? variant;

  OrderItemModel({
    required this.id,
    required this.foodId,
    required this.name,
    required this.quantity,
    required this.price,
    this.image,
    required this.isVeg,
    this.variant,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as int? ?? 0,
      foodId: json['food_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      image: json['image'] as String?,
      isVeg: json['is_veg'] as bool? ?? true,
      variant: json['variant'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food_id': foodId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'image': image,
      'is_veg': isVeg,
      'variant': variant,
    };
  }
}

class OrderHistoryModel {
  final String status;
  final String? note;
  final String? actor;
  final String? createdAt;
  final String timeFormatted;

  OrderHistoryModel({
    required this.status,
    this.note,
    this.actor,
    this.createdAt,
    required this.timeFormatted,
  });

  factory OrderHistoryModel.fromJson(Map<String, dynamic> json) {
    return OrderHistoryModel(
      status: json['status'] as String? ?? '',
      note: json['note'] as String?,
      actor: json['actor'] as String?,
      createdAt: json['created_at'] as String?,
      timeFormatted: json['time_formatted'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'note': note,
      'actor': actor,
      'created_at': createdAt,
      'time_formatted': timeFormatted,
    };
  }
}

class RiderModel {
  final int id;
  final String name;
  final String phone;
  final String vehicleNumber;
  final String vehicleType;
  final double rating;

  RiderModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.rating,
  });

  factory RiderModel.fromJson(Map<String, dynamic> json) {
    return RiderModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      vehicleNumber: json['vehicle_number'] as String? ?? '',
      vehicleType: json['vehicle_type'] as String? ?? 'bike',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'vehicle_number': vehicleNumber,
      'vehicle_type': vehicleType,
      'rating': rating,
    };
  }
}

class FinancialsModel {
  final double subtotal;
  final double deliveryFee;
  final double platformFee;
  final double packagingFee;
  final double tax;
  final double deliveryTip;
  final double discount;
  final double total;

  FinancialsModel({
    required this.subtotal,
    required this.deliveryFee,
    required this.platformFee,
    required this.packagingFee,
    required this.tax,
    required this.deliveryTip,
    required this.discount,
    required this.total,
  });

  factory FinancialsModel.fromJson(Map<String, dynamic> json) {
    return FinancialsModel(
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platform_fee'] as num?)?.toDouble() ?? 0.0,
      packagingFee: (json['packaging_fee'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      deliveryTip: (json['delivery_tip'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'platform_fee': platformFee,
      'packaging_fee': packagingFee,
      'tax': tax,
      'delivery_tip': deliveryTip,
      'discount': discount,
      'total': total,
    };
  }
}

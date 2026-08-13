import 'package:customer_app/core/config/constants.dart';

class RestaurantDetailModel {
  final int id;
  final String name;
  final String logo;
  final String cuisine;
  final String city;
  final double rating;
  final int deliveryTime;
  final double distance;
  final double minimumOrder;
  final bool isOpen;
  final bool isFavorite;
  final int reviewsCount;
  final String? coverImage;
  final bool hasVeg;
  final bool hasNonVeg;

  // New details
  final String description;
  final String address;
  final String contactNumber;
  final double averageCost;
  final String openingHours;
  final List<String> services; // Delivery, Pickup, Dine In
  final List<String> paymentMethods;
  final String fssaiLicense;
  final List<String> photos;
  final double latitude;
  final double longitude;

  RestaurantDetailModel({
    required this.id,
    required this.name,
    required this.logo,
    required this.cuisine,
    required this.city,
    required this.rating,
    required this.deliveryTime,
    required this.distance,
    required this.minimumOrder,
    required this.isOpen,
    required this.isFavorite,
    required this.reviewsCount,
    this.coverImage,
    required this.hasVeg,
    required this.hasNonVeg,
    required this.description,
    required this.address,
    required this.contactNumber,
    required this.averageCost,
    required this.openingHours,
    required this.services,
    required this.paymentMethods,
    required this.fssaiLicense,
    required this.photos,
    required this.latitude,
    required this.longitude,
  });

  static String sanitizeUrl(String? url) {
    return AppConstants.sanitizeUrl(url, fallback: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500');
  }

  factory RestaurantDetailModel.fromJson(Map<String, dynamic> json) {
    return RestaurantDetailModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      logo: sanitizeUrl(json['logo'] as String?),
      cuisine: json['cuisine'] as String? ?? 'Cuisine',
      city: json['city'] as String? ?? 'City',
      rating: double.tryParse(json['rating']?.toString() ?? '4.0') ?? 4.0,
      deliveryTime: json['delivery_time'] as int? ?? 30,
      distance: double.tryParse(json['distance']?.toString() ?? '1.0') ?? 1.0,
      minimumOrder: double.tryParse(json['minimum_order']?.toString() ?? '0.0') ?? 0.0,
      isOpen: json['is_open'] == true || json['is_open'] == 1,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      reviewsCount: json['reviews_count'] as int? ?? 0,
      coverImage: sanitizeUrl(json['cover_image'] as String? ?? json['image'] as String?),
      hasVeg: json['has_veg'] == true || json['has_veg'] == 1,
      hasNonVeg: json['has_non_veg'] == true || json['has_non_veg'] == 1,
      description: json['description'] as String? ?? 'A premium culinary experience.',
      address: json['address'] as String? ?? 'Not Available',
      contactNumber: json['contact_number'] as String? ?? 'Not Available',
      averageCost: double.tryParse(json['average_cost']?.toString() ?? '200') ?? 200.0,
      openingHours: json['opening_hours'] as String? ?? '10:00 AM - 11:00 PM',
      services: (json['services'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Delivery', 'Pickup'],
      paymentMethods: (json['payment_methods'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Cards', 'UPI', 'Cash'],
      fssaiLicense: json['fssai_license'] as String? ?? '12345678901234',
      photos: (json['photos'] as List<dynamic>?)?.map((e) => sanitizeUrl(e.toString())).toList() ?? [],
      latitude: double.tryParse(json['latitude']?.toString() ?? '0.0') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}

class ReviewModel {
  final int id;
  final String customerName;
  final double rating;
  final String comment;
  final String date;
  final List<String> orderedItems;
  final bool isVerified;
  final List<String> customerPhotos;

  ReviewModel({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.date,
    required this.orderedItems,
    required this.isVerified,
    required this.customerPhotos,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as int? ?? 0,
      customerName: json['customer_name'] as String? ?? 'Anonymous',
      rating: double.tryParse(json['rating']?.toString() ?? '5.0') ?? 5.0,
      comment: json['comment'] as String? ?? '',
      date: json['date'] as String? ?? '',
      orderedItems: (json['ordered_items'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      customerPhotos: (json['customer_photos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class RestaurantOfferModel {
  final int id;
  final String couponCode;
  final String discount;
  final String terms;
  final String type; // Discount, Free Delivery, BOGO, Bank, Festival

  RestaurantOfferModel({
    required this.id,
    required this.couponCode,
    required this.discount,
    required this.terms,
    required this.type,
  });

  factory RestaurantOfferModel.fromJson(Map<String, dynamic> json) {
    return RestaurantOfferModel(
      id: json['id'] as int? ?? 0,
      couponCode: json['coupon_code'] as String? ?? '',
      discount: json['discount'] as String? ?? '',
      terms: json['terms'] as String? ?? '',
      type: json['type'] as String? ?? 'Discount',
    );
  }
}

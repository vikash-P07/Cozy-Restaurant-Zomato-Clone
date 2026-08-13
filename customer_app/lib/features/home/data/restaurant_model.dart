import 'package:customer_app/core/config/constants.dart';

class RestaurantModel {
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
  final String coverImage;
  final bool hasVeg;
  final bool hasNonVeg;

  RestaurantModel({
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
    required this.coverImage,
    required this.hasVeg,
    required this.hasNonVeg,
  });

  static String sanitizeUrl(String? url) {
    return AppConstants.sanitizeUrl(url, fallback: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500');
  }

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      logo: sanitizeUrl(json['logo'] as String?),
      cuisine: json['cuisine'] as String? ?? 'Cuisine',
      city: json['city'] as String? ?? 'City',
      rating: double.tryParse(json['rating']?.toString() ?? '4.0') ?? 4.0,
      deliveryTime: json['delivery_time'] as int? ?? json['delivery_time_mins'] as int? ?? 30,
      distance: double.tryParse(json['distance']?.toString() ?? '1.5') ?? 1.5,
      minimumOrder: double.tryParse(json['minimum_order']?.toString() ?? '0.0') ?? 0.0,
      isOpen: json['is_open'] == true || json['is_open'] == 1 || json['open'] == true,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      reviewsCount: json['reviews_count'] as int? ?? 0,
      coverImage: sanitizeUrl(json['cover_image'] as String? ?? json['image'] as String?),
      hasVeg: json['has_veg'] == true || json['has_veg'] == 1 || json['veg'] == true,
      hasNonVeg: json['has_non_veg'] == true || json['has_non_veg'] == 1 || json['non_veg'] == true,
    );
  }
}

import 'package:customer_app/core/config/constants.dart';

class FoodModel {
  final int id;
  final int restaurantId;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String image;
  final bool isVeg;
  final bool isBestseller;
  final int preparationTime;
  final bool isFavorite;

  final String? categoryName;
  final String restaurantName;

  FoodModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.image,
    required this.isVeg,
    this.isBestseller = false,
    this.preparationTime = 20,
    this.isFavorite = false,
    this.categoryName,
    this.restaurantName = 'Restaurant',
  });

  static String sanitizeUrl(String? url) {
    return AppConstants.sanitizeUrl(url);
  }

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] as int,
      restaurantId: json['restaurant_id'] as int? ?? 1,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      discountPrice: json['discount_price'] != null ? double.tryParse(json['discount_price'].toString()) : null,
      image: sanitizeUrl(json['image'] as String?),
      isVeg: json['is_veg'] == true || json['is_veg'] == 1,
      isBestseller: json['is_bestseller'] == true || json['is_bestseller'] == 1,
      preparationTime: json['preparation_time'] as int? ?? 20,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      categoryName: json['category_name'] as String?,
      restaurantName: json['restaurant_name'] as String? ?? 'Restaurant',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'image': image,
      'is_veg': isVeg,
      'is_bestseller': isBestseller,
      'preparation_time': preparationTime,
      'is_favorite': isFavorite,
      'category_name': categoryName,
      'restaurant_name': restaurantName,
    };
  }
}


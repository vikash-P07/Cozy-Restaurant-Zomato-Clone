import 'package:customer_app/core/config/constants.dart';

class FoodDetailModel {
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

  // Additional detail parameters
  final String category;
  final double rating;
  final int reviewsCount;
  final int calories;
  final List<String> ingredients;
  final List<String> allergens;
  final int stock;
  final int estimatedDeliveryTime;
  final String restaurantName;
  final double restaurantRating;

  FoodDetailModel({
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
    required this.category,
    required this.rating,
    required this.reviewsCount,
    required this.calories,
    required this.ingredients,
    required this.allergens,
    required this.stock,
    required this.estimatedDeliveryTime,
    required this.restaurantName,
    required this.restaurantRating,
  });

  static String sanitizeUrl(String? url) {
    return AppConstants.sanitizeUrl(url);
  }

  factory FoodDetailModel.fromJson(Map<String, dynamic> json) {
    return FoodDetailModel(
      id: json['id'] as int? ?? 0,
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
      category: json['category'] as String? ?? 'Burgers',
      rating: double.tryParse(json['rating']?.toString() ?? '4.5') ?? 4.5,
      reviewsCount: json['reviews_count'] as int? ?? 0,
      calories: json['calories'] as int? ?? 250,
      ingredients: (json['ingredients'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Lettuce', 'Cheese', 'Onion'],
      allergens: (json['allergens'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Gluten', 'Dairy'],
      stock: json['stock'] as int? ?? 50,
      estimatedDeliveryTime: json['estimated_delivery_time'] as int? ?? 30,
      restaurantName: json['restaurant_name'] as String? ?? 'The Burger Club',
      restaurantRating: double.tryParse(json['restaurant_rating']?.toString() ?? '4.5') ?? 4.5,
    );
  }
}

class FoodVariantModel {
  final int id;
  final String name;
  final double price;
  final double? originalPrice;
  final double discount;
  final int stock;

  FoodVariantModel({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.discount,
    required this.stock,
  });

  factory FoodVariantModel.fromJson(Map<String, dynamic> json) {
    return FoodVariantModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Regular',
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      originalPrice: json['original_price'] != null ? double.tryParse(json['original_price'].toString()) : null,
      discount: double.tryParse(json['discount']?.toString() ?? '0.0') ?? 0.0,
      stock: json['stock'] as int? ?? 10,
    );
  }
}

class FoodAddonModel {
  final int id;
  final String name;
  final double price;
  final int stock;

  FoodAddonModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
  });

  factory FoodAddonModel.fromJson(Map<String, dynamic> json) {
    return FoodAddonModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      stock: json['stock'] as int? ?? 10,
    );
  }
}

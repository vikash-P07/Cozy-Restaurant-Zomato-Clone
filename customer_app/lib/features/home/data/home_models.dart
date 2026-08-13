import 'package:customer_app/core/config/constants.dart';

class CategoryModel {
  final int id;
  final String name;
  final String icon;
  final String slug;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.slug,
  });

  static String sanitizeUrl(String? url, {String fallback = 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300'}) {
    return AppConstants.sanitizeUrl(url, fallback: fallback);
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      icon: sanitizeUrl(json['icon'] as String?),
      slug: json['slug'] as String? ?? '',
    );
  }
}

class BannerModel {
  final int id;
  final String imageUrl;
  final String redirectType; // restaurant, offer, category, campaign
  final int? redirectId;

  BannerModel({
    required this.id,
    required this.imageUrl,
    required this.redirectType,
    this.redirectId,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int? ?? 0,
      imageUrl: CategoryModel.sanitizeUrl(json['image_url'] as String? ?? json['image'] as String?),
      redirectType: json['redirect_type'] as String? ?? 'restaurant',
      redirectId: json['redirect_id'] as int?,
    );
  }
}

class OfferModel {
  final int id;
  final String couponCode;
  final String discount;
  final String restaurantName;
  final String expiryDate;

  OfferModel({
    required this.id,
    required this.couponCode,
    required this.discount,
    required this.restaurantName,
    required this.expiryDate,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] as int? ?? 0,
      couponCode: json['coupon_code'] as String? ?? '',
      discount: json['discount'] as String? ?? '',
      restaurantName: json['restaurant_name'] as String? ?? '',
      expiryDate: json['expiry_date'] as String? ?? '',
    );
  }
}

class BrandModel {
  final int id;
  final String name;
  final String logoUrl;
  final double rating;

  BrandModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.rating,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      logoUrl: CategoryModel.sanitizeUrl(json['logo_url'] as String? ?? json['logo'] as String?),
      rating: double.tryParse(json['rating']?.toString() ?? '4.0') ?? 4.0,
    );
  }
}

class AddressModel {
  final int? id;
  final String city;
  final String pincode;
  final String formattedAddress;
  final double latitude;
  final double longitude;
  final String tag; // Home, Work, Other

  AddressModel({
    this.id,
    required this.city,
    required this.pincode,
    required this.formattedAddress,
    required this.latitude,
    required this.longitude,
    required this.tag,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as int?,
      city: json['city'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      formattedAddress: json['formatted_address'] as String? ?? json['address'] as String? ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? '0.0') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '0.0') ?? 0.0,
      tag: json['tag'] as String? ?? 'Home',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city': city,
      'pincode': pincode,
      'formatted_address': formattedAddress,
      'latitude': latitude,
      'longitude': longitude,
      'tag': tag,
    };
  }
}

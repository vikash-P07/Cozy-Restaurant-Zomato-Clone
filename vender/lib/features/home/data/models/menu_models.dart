class FoodCategoryModel {
  final int id;
  final int restaurantId;
  final String name;
  final String? description;
  final List<FoodItemModel> foods;

  FoodCategoryModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.description,
    required this.foods,
  });

  factory FoodCategoryModel.fromJson(Map<String, dynamic> json) {
    var foodsList = json['foods'] as List? ?? [];
    return FoodCategoryModel(
      id: json['id'] as int? ?? 0,
      restaurantId: json['restaurant_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      foods: foodsList.map((e) => FoodItemModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'name': name,
      'description': description,
      'foods': foods.map((e) => e.toJson()).toList(),
    };
  }
}

class FoodItemModel {
  final int id;
  final int restaurantId;
  final int foodCategoryId;
  final String name;
  final String? description;
  final double price;
  final double discountPrice;
  final int preparationTime;
  final double gst;
  final double packingCharges;
  final String? ingredients;
  final String? image;
  final bool isVeg;
  final bool isAvailable;
  final List<FoodVariantModel> variants;
  final List<FoodAddonModel> addons;
  final List<FoodImageModel> images;

  FoodItemModel({
    required this.id,
    required this.restaurantId,
    required this.foodCategoryId,
    required this.name,
    this.description,
    required this.price,
    required this.discountPrice,
    required this.preparationTime,
    required this.gst,
    required this.packingCharges,
    this.ingredients,
    this.image,
    required this.isVeg,
    required this.isAvailable,
    required this.variants,
    required this.addons,
    required this.images,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    var varList = json['variants'] as List? ?? [];
    var addList = json['addons'] as List? ?? [];
    var imgList = json['images'] as List? ?? [];

    return FoodItemModel(
      id: json['id'] as int? ?? 0,
      restaurantId: json['restaurant_id'] as int? ?? 0,
      foodCategoryId: json['food_category_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discount_price'] as num?)?.toDouble() ?? 0.0,
      preparationTime: json['preparation_time'] as int? ?? 15,
      gst: (json['gst'] as num?)?.toDouble() ?? 0.0,
      packingCharges: (json['packing_charges'] as num?)?.toDouble() ?? 0.0,
      ingredients: json['ingredients'] as String?,
      image: json['image'] as String?,
      isVeg: json['is_veg'] is bool ? json['is_veg'] : (json['is_veg'] == 1 || json['is_veg'] == '1'),
      isAvailable: json['is_available'] is bool ? json['is_available'] : (json['is_available'] == 1 || json['is_available'] == '1'),
      variants: varList.map((e) => FoodVariantModel.fromJson(e as Map<String, dynamic>)).toList(),
      addons: addList.map((e) => FoodAddonModel.fromJson(e as Map<String, dynamic>)).toList(),
      images: imgList.map((e) => FoodImageModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'food_category_id': foodCategoryId,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'preparation_time': preparationTime,
      'gst': gst,
      'packing_charges': packingCharges,
      'ingredients': ingredients,
      'image': image,
      'is_veg': isVeg,
      'is_available': isAvailable,
      'variants': variants.map((e) => e.toJson()).toList(),
      'addons': addons.map((e) => e.toJson()).toList(),
      'images': images.map((e) => e.toJson()).toList(),
    };
  }
}

class FoodVariantModel {
  final int id;
  final int foodId;
  final String name;
  final double price;
  final bool isAvailable;

  FoodVariantModel({
    required this.id,
    required this.foodId,
    required this.name,
    required this.price,
    required this.isAvailable,
  });

  factory FoodVariantModel.fromJson(Map<String, dynamic> json) {
    return FoodVariantModel(
      id: json['id'] as int? ?? 0,
      foodId: json['food_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isAvailable: json['is_available'] is bool ? json['is_available'] : (json['is_available'] == 1 || json['is_available'] == '1'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food_id': foodId,
      'name': name,
      'price': price,
      'is_available': isAvailable,
    };
  }
}

class FoodAddonModel {
  final int id;
  final int foodId;
  final String name;
  final double price;
  final bool isAvailable;

  FoodAddonModel({
    required this.id,
    required this.foodId,
    required this.name,
    required this.price,
    required this.isAvailable,
  });

  factory FoodAddonModel.fromJson(Map<String, dynamic> json) {
    return FoodAddonModel(
      id: json['id'] as int? ?? 0,
      foodId: json['food_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isAvailable: json['is_available'] is bool ? json['is_available'] : (json['is_available'] == 1 || json['is_available'] == '1'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food_id': foodId,
      'name': name,
      'price': price,
      'is_available': isAvailable,
    };
  }
}

class FoodImageModel {
  final int id;
  final int foodId;
  final String imagePath;

  FoodImageModel({
    required this.id,
    required this.foodId,
    required this.imagePath,
  });

  factory FoodImageModel.fromJson(Map<String, dynamic> json) {
    return FoodImageModel(
      id: json['id'] as int? ?? 0,
      foodId: json['food_id'] as int? ?? 0,
      imagePath: json['image_path'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food_id': foodId,
      'image_path': imagePath,
    };
  }
}

import '../../home/data/restaurant_model.dart';
import '../../restaurants/data/food_model.dart';
import '../../home/data/home_models.dart';

class SearchResultModel {
  final List<RestaurantModel> restaurants;
  final List<FoodModel> foods;
  final List<CategoryModel> categories;

  SearchResultModel({
    required this.restaurants,
    required this.foods,
    required this.categories,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    final restaurantsJson = json['restaurants'] as List<dynamic>? ?? [];
    final foodsJson = json['foods'] as List<dynamic>? ?? [];
    final categoriesJson = json['categories'] as List<dynamic>? ?? [];

    return SearchResultModel(
      restaurants: restaurantsJson.map((e) => RestaurantModel.fromJson(e)).toList(),
      foods: foodsJson.map((e) => FoodModel.fromJson(e)).toList(),
      categories: categoriesJson.map((e) => CategoryModel.fromJson(e)).toList(),
    );
  }
}

class RecentSearchModel {
  final int id;
  final String keyword;
  final String date;

  RecentSearchModel({
    required this.id,
    required this.keyword,
    required this.date,
  });

  factory RecentSearchModel.fromJson(Map<String, dynamic> json) {
    return RecentSearchModel(
      id: json['id'] as int? ?? 0,
      keyword: json['keyword'] as String? ?? json['query'] as String? ?? '',
      date: json['date'] as String? ?? '',
    );
  }
}

class TrendingSearchModel {
  final int id;
  final String keyword;
  final String type; // food, restaurant, category

  TrendingSearchModel({
    required this.id,
    required this.keyword,
    required this.type,
  });

  factory TrendingSearchModel.fromJson(Map<String, dynamic> json) {
    return TrendingSearchModel(
      id: json['id'] as int? ?? 0,
      keyword: json['keyword'] as String? ?? '',
      type: json['type'] as String? ?? 'food',
    );
  }
}

import '../../../core/config/constants.dart';
import '../../../core/network/dio_client.dart';
import '../../restaurants/data/food_model.dart';
import 'home_models.dart';
import 'restaurant_model.dart';
import '../../../core/cache/hive_cache_manager.dart';

class RestaurantRepository {
  final DioClient _dioClient;

  RestaurantRepository(this._dioClient);

  Future<List<RestaurantModel>> getRestaurants() async {
    final response = await _dioClient.get(AppConstants.restaurantsEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.restaurantsBoxName, 'all', list);
    return list.map((item) => RestaurantModel.fromJson(item)).toList();
  }

  Future<List<RestaurantModel>> getFeaturedRestaurants() async {
    final response = await _dioClient.get(AppConstants.featuredRestaurantsEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.restaurantsBoxName, 'featured', list);
    return list.map((item) => RestaurantModel.fromJson(item)).toList();
  }

  Future<List<RestaurantModel>> getNearbyRestaurants(double lat, double lng, {String? sortBy, int page = 1}) async {
    final response = await _dioClient.get(
      AppConstants.nearbyRestaurantsEndpoint,
      queryParameters: {
        'latitude': lat,
        'longitude': lng,
        'sort_by': sortBy,
        'page': page,
      },
    );
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.restaurantsBoxName, 'nearby_${sortBy}_$page', list);
    return list.map((item) => RestaurantModel.fromJson(item)).toList();
  }

  Future<List<RestaurantModel>> getRecommendedRestaurants() async {
    final response = await _dioClient.get(AppConstants.recommendedRestaurantsEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.restaurantsBoxName, 'recommended', list);
    return list.map((item) => RestaurantModel.fromJson(item)).toList();
  }

  Future<List<FoodModel>> getTrendingFoods() async {
    final response = await _dioClient.get(AppConstants.trendingFoodsEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.foodsBoxName, 'trending', list);
    return list.map((item) => FoodModel.fromJson(item)).toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _dioClient.get(AppConstants.categoriesEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.homeBoxName, 'categories', list);
    return list.map((item) => CategoryModel.fromJson(item)).toList();
  }

  Future<List<OfferModel>> getOffers() async {
    final response = await _dioClient.get(AppConstants.offersEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.offersBoxName, 'all', list);
    return list.map((item) => OfferModel.fromJson(item)).toList();
  }

  Future<List<BannerModel>> getBanners() async {
    final response = await _dioClient.get(AppConstants.bannersEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.homeBoxName, 'banners', list);
    return list.map((item) => BannerModel.fromJson(item)).toList();
  }

  Future<List<BrandModel>> getPopularBrands() async {
    final response = await _dioClient.get(AppConstants.popularBrandsEndpoint);
    final list = response.data['data'] as List<dynamic>;
    await HiveCacheManager.putList(HiveCacheManager.homeBoxName, 'brands', list);
    return list.map((item) => BrandModel.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> searchAll(String query, {String? filter}) async {
    final response = await _dioClient.get(
      AppConstants.searchEndpoint,
      queryParameters: {'query': query, 'filter': filter},
    );
    return response.data as Map<String, dynamic>;
  }
}

import '../../../core/network/dio_client.dart';
import 'food_model.dart';
import 'restaurant_models.dart';

class MenuRepository {
  final DioClient _dioClient;

  MenuRepository(this._dioClient);

  Future<List<FoodModel>> getMenu(int restaurantId) async {
    final response = await _dioClient.get('/customer/restaurants/$restaurantId/menu');
    final list = response.data['data'] as List<dynamic>;
    return list.map((item) => FoodModel.fromJson(item)).toList();
  }

  Future<RestaurantDetailModel> getRestaurantDetails(int restaurantId) async {
    final response = await _dioClient.get('/customer/restaurants/$restaurantId');
    return RestaurantDetailModel.fromJson(response.data['data']);
  }

  Future<List<ReviewModel>> getReviews(int restaurantId) async {
    final response = await _dioClient.get('/customer/restaurants/$restaurantId/reviews');
    final list = response.data['data'] as List<dynamic>;
    return list.map((item) => ReviewModel.fromJson(item)).toList();
  }

  Future<List<RestaurantOfferModel>> getOffers(int restaurantId) async {
    final response = await _dioClient.get('/customer/restaurants/$restaurantId/offers');
    final list = response.data['data'] as List<dynamic>;
    return list.map((item) => RestaurantOfferModel.fromJson(item)).toList();
  }

  Future<List<FoodModel>> getRecommendedItems(int restaurantId) async {
    final response = await _dioClient.get('/customer/restaurants/$restaurantId/recommended-items');
    final list = response.data['data'] as List<dynamic>;
    return list.map((item) => FoodModel.fromJson(item)).toList();
  }

  Future<bool> toggleFavorite(int restaurantId, bool status) async {
    try {
      if (status) {
        await _dioClient.post('/customer/restaurants/favorite', data: {'restaurant_id': restaurantId});
      } else {
        await _dioClient.post('/customer/restaurants/favorite/delete', data: {'restaurant_id': restaurantId});
      }
      return true;
    } catch (e) {
      return true; // Return simulated success
    }
  }
}

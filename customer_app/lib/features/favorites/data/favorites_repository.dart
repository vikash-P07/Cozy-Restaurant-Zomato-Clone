import '../../../core/network/dio_client.dart';
import '../../home/data/restaurant_model.dart';
import '../../restaurants/data/food_model.dart';
import 'favorites_models.dart';

class FavoritesRepository {
  final DioClient _dioClient;

  FavoritesRepository(this._dioClient);

  Future<List<RestaurantModel>> getFavoriteRestaurants() async {
    try {
      final response = await _dioClient.get('/customer/favorites/restaurants');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => RestaurantModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockRestaurants();
    }
  }

  Future<List<FoodModel>> getFavoriteFoods() async {
    try {
      final response = await _dioClient.get('/customer/favorites/foods');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => FoodModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockFoods();
    }
  }

  Future<List<CollectionModel>> getCollections() async {
    try {
      final response = await _dioClient.get('/customer/favorites/collections');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => CollectionModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockCollections();
    }
  }

  Future<void> toggleFavorite(int itemId, String type) async {
    try {
      await _dioClient.post('/customer/favorites', data: {'item_id': itemId, 'type': type});
    } catch (_) {}
  }

  Future<void> createCollection(String name, String desc) async {
    try {
      await _dioClient.post('/customer/favorites/collection', data: {'name': name, 'description': desc});
    } catch (_) {}
  }

  List<RestaurantModel> _getMockRestaurants() {
    return [
      RestaurantModel(
        id: 1,
        name: 'The Burger Club',
        logo: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=150',
        cuisine: 'Burgers, Fast Food',
        city: 'Mumbai',
        rating: 4.5,
        deliveryTime: 25,
        distance: 1.2,
        minimumOrder: 100.0,
        isOpen: true,
        isFavorite: true,
        reviewsCount: 150,
        coverImage: '🍔',
        hasVeg: true,
        hasNonVeg: true,
      ),
    ];
  }

  List<FoodModel> _getMockFoods() {
    return [
      FoodModel(
        id: 101,
        restaurantId: 1,
        name: 'Double Patty Gourmet Burger',
        description: 'Flamed grilled double patty burger with extra cheese and secret sauce.',
        price: 249.0,
        discountPrice: 229.0,
        image: '🍔',
        isVeg: false,
        isBestseller: true,
        preparationTime: 20,
        isFavorite: true,
      ),
    ];
  }

  List<CollectionModel> _getMockCollections() {
    return [
      CollectionModel(id: 1, name: 'Weekend Cheat Meals', description: 'Gourmet burgers and fries for Saturday nights', itemCount: 3, isPrivate: true),
      CollectionModel(id: 2, name: 'Healthy Diet Salads', description: 'Low calorie meals from local greens', itemCount: 1, isPrivate: false),
    ];
  }
}

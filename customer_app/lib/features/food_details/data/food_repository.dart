import '../../../core/network/dio_client.dart';
import '../../restaurants/data/food_model.dart';
import '../../restaurants/data/restaurant_models.dart';
import 'food_details_models.dart';

class FoodRepository {
  final DioClient _dioClient;

  FoodRepository(this._dioClient);

  Future<FoodDetailModel> getFoodDetails(int id) async {
    try {
      final response = await _dioClient.get('/customer/foods/$id');
      return FoodDetailModel.fromJson(response.data['data']);
    } catch (e) {
      return _getMockFoodDetail(id);
    }
  }

  Future<List<FoodVariantModel>> getVariants(int id) async {
    try {
      final response = await _dioClient.get('/customer/foods/$id/variants');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => FoodVariantModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockVariants();
    }
  }

  Future<List<FoodAddonModel>> getAddons(int id) async {
    try {
      final response = await _dioClient.get('/customer/foods/$id/addons');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => FoodAddonModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockAddons();
    }
  }

  Future<List<FoodModel>> getRecommended(int id) async {
    try {
      final response = await _dioClient.get('/customer/foods/$id/recommended');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => FoodModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockRecommended(id);
    }
  }

  Future<List<ReviewModel>> getReviews(int id) async {
    try {
      final response = await _dioClient.get('/customer/foods/$id/reviews');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => ReviewModel.fromJson(e)).toList();
    } catch (e) {
      return _getMockReviews();
    }
  }

  FoodDetailModel _getMockFoodDetail(int id) {
    return FoodDetailModel(
      id: id,
      restaurantId: 1,
      name: 'Double Patty Gourmet Burger',
      description: 'Flamed grilled double patty burger with extra dynamic cheese slices, lettuce, and secret sauce.',
      price: 249.0,
      discountPrice: 229.0,
      image: '🍔',
      isVeg: false,
      isBestseller: true,
      preparationTime: 20,
      isFavorite: false,
      category: 'Burgers',
      rating: 4.8,
      reviewsCount: 142,
      calories: 450,
      ingredients: ['Buns', 'Beef Patties', 'Cheddar Cheese', 'Mayo', 'Lettuce', 'Onion'],
      allergens: ['Gluten', 'Dairy'],
      stock: 45,
      estimatedDeliveryTime: 25,
      restaurantName: 'The Burger Club',
      restaurantRating: 4.5,
    );
  }

  List<FoodVariantModel> _getMockVariants() {
    return [
      FoodVariantModel(id: 1, name: 'Regular Sized', price: 249.0, discount: 0.0, stock: 10),
      FoodVariantModel(id: 2, name: 'Large Size (Double Cheese)', price: 299.0, originalPrice: 329.0, discount: 30.0, stock: 5),
    ];
  }

  List<FoodAddonModel> _getMockAddons() {
    return [
      FoodAddonModel(id: 10, name: 'Extra Cheddar Cheese Slice', price: 30.0, stock: 20),
      FoodAddonModel(id: 11, name: 'French Fries Side', price: 79.0, stock: 15),
      FoodAddonModel(id: 12, name: 'Chilled Pepsi Cup', price: 49.0, stock: 25),
    ];
  }

  List<FoodModel> _getMockRecommended(int foodId) {
    return [
      FoodModel(
        id: 203,
        restaurantId: 1,
        name: 'Classic Fries (Large)',
        description: 'Salted golden potato fingers served hot with ketchup dip.',
        price: 99.0,
        discountPrice: 89.0,
        image: '🍟',
        isVeg: true,
        isBestseller: false,
        preparationTime: 10,
        isFavorite: false,
      ),
    ];
  }

  List<ReviewModel> _getMockReviews() {
    return [
      ReviewModel(
        id: 1,
        customerName: 'Rohit Sen',
        rating: 5.0,
        comment: 'Absolutely spectacular burger! Massive patties and plenty of cheese. Will definitely order again.',
        date: '2026-07-22',
        orderedItems: ['Double Patty Gourmet Burger'],
        isVerified: true,
        customerPhotos: [],
      ),
    ];
  }
}

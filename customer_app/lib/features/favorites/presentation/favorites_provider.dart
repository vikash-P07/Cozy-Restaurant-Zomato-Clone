import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../../home/data/restaurant_model.dart';
import '../../restaurants/data/food_model.dart';
import '../data/favorites_models.dart';
import '../data/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return FavoritesRepository(dioClient);
});

class FavoritesState {
  final List<RestaurantModel> restaurants;
  final List<FoodModel> foods;
  final List<CollectionModel> collections;
  final bool isLoading;
  final String searchQuery;
  final String selectedTab;

  FavoritesState({
    this.restaurants = const [],
    this.foods = const [],
    this.collections = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.selectedTab = 'Restaurants',
  });

  FavoritesState copyWith({
    List<RestaurantModel>? restaurants,
    List<FoodModel>? foods,
    List<CollectionModel>? collections,
    bool? isLoading,
    String? searchQuery,
    String? selectedTab,
  }) {
    return FavoritesState(
      restaurants: restaurants ?? this.restaurants,
      foods: foods ?? this.foods,
      collections: collections ?? this.collections,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}

class FavoritesNotifier extends StateNotifier<FavoritesState> {
  final FavoritesRepository _repository;

  FavoritesNotifier(this._repository) : super(FavoritesState()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    state = state.copyWith(isLoading: true);
    try {
      final listRest = await _repository.getFavoriteRestaurants();
      final listFoods = await _repository.getFavoriteFoods();
      final listCol = await _repository.getCollections();

      state = state.copyWith(
        restaurants: listRest,
        foods: listFoods,
        collections: listCol,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void selectTab(String tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void updateSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void removeRestaurant(int id) async {
    final nextList = List<RestaurantModel>.from(state.restaurants)..removeWhere((r) => r.id == id);
    state = state.copyWith(restaurants: nextList);
    await _repository.toggleFavorite(id, 'restaurant');
  }

  void removeFood(int id) async {
    final nextList = List<FoodModel>.from(state.foods)..removeWhere((f) => f.id == id);
    state = state.copyWith(foods: nextList);
    await _repository.toggleFavorite(id, 'food');
  }

  void addCollection(String name, String desc) async {
    final newCol = CollectionModel(id: DateTime.now().millisecond, name: name, description: desc);
    state = state.copyWith(collections: [...state.collections, newCol]);
    await _repository.createCollection(name, desc);
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, FavoritesState>((ref) {
  final repo = ref.read(favoritesRepositoryProvider);
  return FavoritesNotifier(repo);
});

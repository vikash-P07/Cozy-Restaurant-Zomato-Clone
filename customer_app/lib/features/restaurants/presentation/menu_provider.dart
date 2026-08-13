import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../data/food_model.dart';
import '../data/menu_repository.dart';
import '../data/restaurant_models.dart';

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return MenuRepository(dioClient);
});

class MenuState {
  final RestaurantDetailModel? restaurantDetails;
  final List<FoodModel> items;
  final List<FoodModel> filteredItems;
  final List<ReviewModel> reviews;
  final List<RestaurantOfferModel> offers;
  final List<FoodModel> recommendedItems;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final String activeFilter; // 'All', 'Veg', 'Non-Veg', 'Bestsellers', 'Price Low to High', 'Price High to Low', 'Rating'
  final Set<String> expandedCategories;

  MenuState({
    this.restaurantDetails,
    this.items = const [],
    this.filteredItems = const [],
    this.reviews = const [],
    this.offers = const [],
    this.recommendedItems = const [],
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
    this.activeFilter = 'All',
    this.expandedCategories = const {'Burgers', 'Pizza', 'Sides', 'Beverages'},
  });

  MenuState copyWith({
    RestaurantDetailModel? restaurantDetails,
    List<FoodModel>? items,
    List<FoodModel>? filteredItems,
    List<ReviewModel>? reviews,
    List<RestaurantOfferModel>? offers,
    List<FoodModel>? recommendedItems,
    bool? isLoading,
    String? errorMessage,
    String? searchQuery,
    String? activeFilter,
    Set<String>? expandedCategories,
  }) {
    return MenuState(
      restaurantDetails: restaurantDetails ?? this.restaurantDetails,
      items: items ?? this.items,
      filteredItems: filteredItems ?? this.filteredItems,
      reviews: reviews ?? this.reviews,
      offers: offers ?? this.offers,
      recommendedItems: recommendedItems ?? this.recommendedItems,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      activeFilter: activeFilter ?? this.activeFilter,
      expandedCategories: expandedCategories ?? this.expandedCategories,
    );
  }
}

class MenuNotifier extends StateNotifier<MenuState> {
  final MenuRepository _repository;
  final int _restaurantId;

  MenuNotifier(this._repository, this._restaurantId) : super(MenuState()) {
    fetchRestaurantData();
  }

  Future<void> fetchRestaurantData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final details = await _repository.getRestaurantDetails(_restaurantId);
      final rawMenu = await _repository.getMenu(_restaurantId);
      final reviews = await _repository.getReviews(_restaurantId);
      final offers = await _repository.getOffers(_restaurantId);
      final rawRecommended = await _repository.getRecommendedItems(_restaurantId);

      final seenMenuIds = <int>{};
      final menu = rawMenu.where((item) => seenMenuIds.add(item.id)).toList();

      final seenRecIds = <int>{};
      final recommended = rawRecommended.where((item) => seenRecIds.add(item.id)).toList();

      final uniqueCategories = menu
          .map((item) => item.categoryName ?? 'Specialties')
          .toSet();

      state = state.copyWith(
        restaurantDetails: details,
        items: menu,
        filteredItems: menu,
        reviews: reviews,
        offers: offers,
        recommendedItems: recommended,
        expandedCategories: uniqueCategories.isNotEmpty ? uniqueCategories : state.expandedCategories,
        isLoading: false,
      );
      _applyFiltersAndSort();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void toggleCategory(String category) {
    final nextExpanded = Set<String>.from(state.expandedCategories);
    if (nextExpanded.contains(category)) {
      nextExpanded.remove(category);
    } else {
      nextExpanded.add(category);
    }
    state = state.copyWith(expandedCategories: nextExpanded);
  }

  void searchMenu(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFiltersAndSort();
  }

  void applyFilter(String filter) {
    state = state.copyWith(activeFilter: filter);
    _applyFiltersAndSort();
  }

  Future<void> toggleFavoriteRestaurant() async {
    final details = state.restaurantDetails;
    if (details == null) return;

    final nextStatus = !details.isFavorite;
    
    // Optimistic Update
    final updatedDetails = RestaurantDetailModel(
      id: details.id,
      name: details.name,
      logo: details.logo,
      cuisine: details.cuisine,
      city: details.city,
      rating: details.rating,
      deliveryTime: details.deliveryTime,
      distance: details.distance,
      minimumOrder: details.minimumOrder,
      isOpen: details.isOpen,
      isFavorite: nextStatus,
      reviewsCount: details.reviewsCount,
      coverImage: details.coverImage,
      hasVeg: details.hasVeg,
      hasNonVeg: details.hasNonVeg,
      description: details.description,
      address: details.address,
      contactNumber: details.contactNumber,
      averageCost: details.averageCost,
      openingHours: details.openingHours,
      services: details.services,
      paymentMethods: details.paymentMethods,
      fssaiLicense: details.fssaiLicense,
      photos: details.photos,
      latitude: details.latitude,
      longitude: details.longitude,
    );

    state = state.copyWith(restaurantDetails: updatedDetails);
    
    try {
      await _repository.toggleFavorite(_restaurantId, nextStatus);
    } catch (e) {
      // Revert if API fails
      state = state.copyWith(restaurantDetails: details);
    }
  }

  void _applyFiltersAndSort() {
    var filtered = state.items.where((f) {
      final matchesSearch = f.name.toLowerCase().contains(state.searchQuery.toLowerCase()) ||
          f.description.toLowerCase().contains(state.searchQuery.toLowerCase());
      
      final matchesVeg = state.activeFilter != 'Veg' || f.isVeg;
      final matchesNonVeg = state.activeFilter != 'Non-Veg' || !f.isVeg;
      final matchesBestseller = state.activeFilter != 'Bestsellers' || f.isBestseller;

      return matchesSearch && matchesVeg && matchesNonVeg && matchesBestseller;
    }).toList();

    // Sorting
    if (state.activeFilter == 'Price Low to High') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (state.activeFilter == 'Price High to Low') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }

    state = state.copyWith(filteredItems: filtered);
  }
}

final menuProvider = StateNotifierProvider.family<MenuNotifier, MenuState, int>((ref, restaurantId) {
  final repo = ref.read(menuRepositoryProvider);
  return MenuNotifier(repo, restaurantId);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/location_service.dart';
import '../../../core/cache/hive_cache_manager.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../../restaurants/data/food_model.dart';
import '../data/home_models.dart';
import '../data/restaurant_model.dart';
import '../data/restaurant_repository.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final restaurantRepositoryProvider = Provider<RestaurantRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return RestaurantRepository(dioClient);
});

class HomeState {
  final List<RestaurantModel> restaurants;
  final List<RestaurantModel> featuredRestaurants;
  final List<RestaurantModel> nearbyRestaurants;
  final List<RestaurantModel> recommendedRestaurants;
  final List<BannerModel> banners;
  final List<CategoryModel> categories;
  final List<FoodModel> trendingFoods;
  final List<OfferModel> offers;
  final List<BrandModel> popularBrands;
  
  final AddressModel? currentAddress;
  final List<AddressModel> savedAddresses;
  
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final String selectedCategory;
  final String selectedSort; // Distance, Rating, Delivery Time, Popularity
  final bool isVegOnly;
  final bool isOpenNow;
  
  final int nearbyPage;
  final bool hasMoreNearby;
  final bool isLoadingMoreNearby;

  HomeState({
    this.restaurants = const [],
    this.featuredRestaurants = const [],
    this.nearbyRestaurants = const [],
    this.recommendedRestaurants = const [],
    this.banners = const [],
    this.categories = const [],
    this.trendingFoods = const [],
    this.offers = const [],
    this.popularBrands = const [],
    this.currentAddress,
    this.savedAddresses = const [],
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
    this.selectedCategory = 'All',
    this.selectedSort = 'Distance',
    this.isVegOnly = false,
    this.isOpenNow = false,
    this.nearbyPage = 1,
    this.hasMoreNearby = true,
    this.isLoadingMoreNearby = false,
  });

  HomeState copyWith({
    List<RestaurantModel>? restaurants,
    List<RestaurantModel>? featuredRestaurants,
    List<RestaurantModel>? nearbyRestaurants,
    List<RestaurantModel>? recommendedRestaurants,
    List<BannerModel>? banners,
    List<CategoryModel>? categories,
    List<FoodModel>? trendingFoods,
    List<OfferModel>? offers,
    List<BrandModel>? popularBrands,
    AddressModel? currentAddress,
    List<AddressModel>? savedAddresses,
    bool? isLoading,
    String? errorMessage,
    String? searchQuery,
    String? selectedCategory,
    String? selectedSort,
    bool? isVegOnly,
    bool? isOpenNow,
    int? nearbyPage,
    bool? hasMoreNearby,
    bool? isLoadingMoreNearby,
  }) {
    return HomeState(
      restaurants: restaurants ?? this.restaurants,
      featuredRestaurants: featuredRestaurants ?? this.featuredRestaurants,
      nearbyRestaurants: nearbyRestaurants ?? this.nearbyRestaurants,
      recommendedRestaurants: recommendedRestaurants ?? this.recommendedRestaurants,
      banners: banners ?? this.banners,
      categories: categories ?? this.categories,
      trendingFoods: trendingFoods ?? this.trendingFoods,
      offers: offers ?? this.offers,
      popularBrands: popularBrands ?? this.popularBrands,
      currentAddress: currentAddress ?? this.currentAddress,
      savedAddresses: savedAddresses ?? this.savedAddresses,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSort: selectedSort ?? this.selectedSort,
      isVegOnly: isVegOnly ?? this.isVegOnly,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      nearbyPage: nearbyPage ?? this.nearbyPage,
      hasMoreNearby: hasMoreNearby ?? this.hasMoreNearby,
      isLoadingMoreNearby: isLoadingMoreNearby ?? this.isLoadingMoreNearby,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final RestaurantRepository _repository;
  final LocationService _locationService;

  HomeNotifier(this._repository, this._locationService) : super(HomeState()) {
    _loadSavedAddresses();
    initializeHome();
  }

  void _loadSavedAddresses() {
    try {
      final cached = HiveCacheManager.getList(HiveCacheManager.profileBoxName, 'saved_addresses');
      if (cached.isEmpty) {
        final defaults = [
          AddressModel(
            id: 1,
            city: 'Mumbai',
            pincode: '400053',
            formattedAddress: 'Flat 402, Shiv Link Apartment, Andheri West',
            latitude: 19.1136,
            longitude: 72.8697,
            tag: 'Home',
          ),
          AddressModel(
            id: 2,
            city: 'Mumbai',
            pincode: '400021',
            formattedAddress: 'Maker Chambers, Nariman Point',
            latitude: 18.9272,
            longitude: 72.8224,
            tag: 'Work',
          ),
        ];
        HiveCacheManager.putList(
          HiveCacheManager.profileBoxName,
          'saved_addresses',
          defaults.map((e) => e.toJson()).toList(),
        );
        state = state.copyWith(savedAddresses: defaults);
      } else {
        final list = cached.map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        state = state.copyWith(savedAddresses: list);
      }
    } catch (e) {
      // Fallback
      state = state.copyWith(
        savedAddresses: [
          AddressModel(
            id: 1,
            city: 'Mumbai',
            pincode: '400053',
            formattedAddress: 'Flat 402, Shiv Link Apartment, Andheri West',
            latitude: 19.1136,
            longitude: 72.8697,
            tag: 'Home',
          ),
        ],
      );
    }
  }

  Future<void> addAddress(AddressModel address) async {
    final nextId = (state.savedAddresses.map((e) => e.id ?? 0).fold<int>(0, (max, id) => id > max ? id : max)) + 1;
    final newAddress = AddressModel(
      id: nextId,
      city: address.city,
      pincode: address.pincode,
      formattedAddress: address.formattedAddress,
      latitude: address.latitude,
      longitude: address.longitude,
      tag: address.tag,
    );
    final updated = [...state.savedAddresses, newAddress];
    await HiveCacheManager.putList(
      HiveCacheManager.profileBoxName,
      'saved_addresses',
      updated.map((e) => e.toJson()).toList(),
    );
    state = state.copyWith(savedAddresses: updated);
  }

  Future<void> deleteAddress(int id) async {
    final updated = state.savedAddresses.where((e) => e.id != id).toList();
    await HiveCacheManager.putList(
      HiveCacheManager.profileBoxName,
      'saved_addresses',
      updated.map((e) => e.toJson()).toList(),
    );
    state = state.copyWith(savedAddresses: updated);
    if (state.currentAddress?.id == id) {
      state = state.copyWith(currentAddress: updated.isNotEmpty ? updated.first : null);
    }
  }

  Future<void> initializeHome() async {
    // Set first saved address as default immediately to allow instant loading
    final defaultAddress = state.savedAddresses.isNotEmpty ? state.savedAddresses.first : null;
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      currentAddress: defaultAddress,
    );

    // Load home feed instantly in parallel
    refreshHomeData();

    // Fetch live GPS location in background without awaiting it
    _locationService.getCurrentAddress().then((address) {
      state = state.copyWith(currentAddress: address);
      refreshHomeData();
    }).catchError((_) {
      state = state.copyWith(isLoading: false);
    });
  }

  Future<void> refreshHomeData() async {
    if (state.currentAddress == null) return;
    final showShimmer = state.banners.isEmpty && state.nearbyRestaurants.isEmpty;
    if (showShimmer) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }



    // Call APIs in parallel and update state incrementally for live visual renders
    _repository.getCategories().then((categories) {
      if (mounted) {
        state = state.copyWith(categories: categories);
      }
    }).catchError((_) {});

    _repository.getBanners().then((banners) {
      if (mounted) {
        state = state.copyWith(banners: banners);
      }
    }).catchError((_) {});

    _repository.getFeaturedRestaurants().then((featured) {
      if (mounted) {
        state = state.copyWith(featuredRestaurants: featured);
      }
    }).catchError((_) {});

    _repository.getRecommendedRestaurants().then((recommended) {
      if (mounted) {
        state = state.copyWith(recommendedRestaurants: recommended);
      }
    }).catchError((_) {});

    _repository.getTrendingFoods().then((trending) {
      if (mounted) {
        state = state.copyWith(trendingFoods: trending);
      }
    }).catchError((_) {});

    _repository.getOffers().then((offers) {
      if (mounted) {
        state = state.copyWith(offers: offers);
      }
    }).catchError((_) {});

    _repository.getPopularBrands().then((brands) {
      if (mounted) {
        state = state.copyWith(popularBrands: brands);
      }
    }).catchError((_) {});

    _repository.getNearbyRestaurants(
      state.currentAddress!.latitude,
      state.currentAddress!.longitude,
      sortBy: state.selectedSort,
      page: 1,
    ).then((nearby) {
      if (mounted) {
        state = state.copyWith(
          nearbyRestaurants: nearby,
          nearbyPage: 1,
          hasMoreNearby: nearby.length >= 3,
          isLoading: false,
        );
      }
    }).catchError((e) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to connect to server. Please check your internet connection.',
        );
      }
    });
  }

  Future<void> changeAddress(AddressModel address) async {
    state = state.copyWith(currentAddress: address, isLoading: true);
    await refreshHomeData();
  }

  Future<void> refreshLocation() async {
    state = state.copyWith(isLoading: true);
    try {
      final address = await _locationService.getCurrentAddress();
      state = state.copyWith(currentAddress: address);
      await refreshHomeData();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to update location');
    }
  }

  Future<void> loadMoreNearby() async {
    if (state.isLoadingMoreNearby || !state.hasMoreNearby || state.currentAddress == null) return;
    
    state = state.copyWith(isLoadingMoreNearby: true);
    try {
      final nextPage = state.nearbyPage + 1;
      final extraNearby = await _repository.getNearbyRestaurants(
        state.currentAddress!.latitude,
        state.currentAddress!.longitude,
        sortBy: state.selectedSort,
        page: nextPage,
      );

      final existingIds = state.nearbyRestaurants.map((e) => e.id).toSet();
      final filteredExtra = extraNearby.where((e) => !existingIds.contains(e.id)).toList();

      state = state.copyWith(
        nearbyRestaurants: [...state.nearbyRestaurants, ...filteredExtra],
        nearbyPage: nextPage,
        hasMoreNearby: extraNearby.isNotEmpty && extraNearby.length >= 3,
        isLoadingMoreNearby: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMoreNearby: false);
    }
  }

  void selectCategory(String categoryName) {
    final nextCategory = state.selectedCategory == categoryName ? 'All' : categoryName;
    state = state.copyWith(selectedCategory: nextCategory);
  }

  void toggleVegFilter() {
    state = state.copyWith(isVegOnly: !state.isVegOnly);
  }

  void toggleOpenNowFilter() {
    state = state.copyWith(isOpenNow: !state.isOpenNow);
  }

  void setSort(String sortOption) {
    state = state.copyWith(selectedSort: sortOption);
    refreshHomeData();
  }

  List<RestaurantModel> getFilteredRestaurants() {
    return state.nearbyRestaurants.where((r) {
      // 1. Category Filter
      bool matchesCategory = state.selectedCategory == 'All';
      if (!matchesCategory) {
        final catSelected = state.selectedCategory.toLowerCase();
        final cuisine = r.cuisine.toLowerCase();

        if (cuisine.contains(catSelected) || catSelected.contains(cuisine)) {
          matchesCategory = true;
        } else {
          final rawKeywords = catSelected
              .replaceAll('&', ' ')
              .replaceAll('-', ' ')
              .split(RegExp(r'\s+'))
              .where((k) => k.length > 2)
              .toList();

          final keywords = <String>{};
          for (final k in rawKeywords) {
            keywords.add(k);
            if (k.endsWith('s') && k.length > 3) {
              keywords.add(k.substring(0, k.length - 1));
            }
          }

          for (final kw in keywords) {
            if (cuisine.contains(kw)) {
              matchesCategory = true;
              break;
            }
          }
        }
      }

      // 2. Veg Filter
      final matchesVeg = !state.isVegOnly || r.hasVeg;

      // 3. Open Now Filter
      final matchesOpen = !state.isOpenNow || r.isOpen;

      return matchesCategory && matchesVeg && matchesOpen;
    }).toList();
  }

  List<FoodModel> getFilteredTrendingFoods() {
    return state.trendingFoods.where((food) {
      // 1. Veg Filter
      if (state.isVegOnly && !food.isVeg) {
        return false;
      }

      // 2. Category Filter
      if (state.selectedCategory == 'All') {
        return true;
      }

      final catSelected = state.selectedCategory.toLowerCase();
      final catName = (food.categoryName ?? '').toLowerCase();
      final foodName = food.name.toLowerCase();
      final desc = food.description.toLowerCase();

      // Direct match check
      if (catName.contains(catSelected) || catSelected.contains(catName) ||
          foodName.contains(catSelected) || desc.contains(catSelected)) {
        return true;
      }

      // Keyword token matching with singular/plural support
      final rawKeywords = catSelected
          .replaceAll('&', ' ')
          .replaceAll('-', ' ')
          .split(RegExp(r'\s+'))
          .where((k) => k.length > 2)
          .toList();

      final keywords = <String>{};
      for (final k in rawKeywords) {
        keywords.add(k);
        if (k.endsWith('s') && k.length > 3) {
          keywords.add(k.substring(0, k.length - 1));
        }
      }

      for (final kw in keywords) {
        if (foodName.contains(kw) || desc.contains(kw) || catName.contains(kw)) {
          return true;
        }
      }

      return false;
    }).toList();
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final repo = ref.read(restaurantRepositoryProvider);
  final locationService = ref.read(locationServiceProvider);
  return HomeNotifier(repo, locationService);
});

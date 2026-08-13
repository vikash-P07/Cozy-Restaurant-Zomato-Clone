import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../../restaurants/data/food_model.dart';
import '../../restaurants/data/restaurant_models.dart';
import '../data/food_details_models.dart';
import '../data/food_repository.dart';

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return FoodRepository(dioClient);
});

class FoodDetailsState {
  final FoodDetailModel? food;
  final List<FoodVariantModel> variants;
  final List<FoodAddonModel> addons;
  final List<FoodModel> recommended;
  final List<ReviewModel> reviews;
  final bool isLoading;
  final String? errorMessage;

  // Customizations
  final FoodVariantModel? selectedVariant;
  final Set<int> selectedAddons;
  final String selectedSpiceLevel;
  final String customNotes;
  final int quantity;

  // Math
  final double totalPrice;
  final double gst;
  final double platformFee;

  FoodDetailsState({
    this.food,
    this.variants = const [],
    this.addons = const [],
    this.recommended = const [],
    this.reviews = const [],
    this.isLoading = false,
    this.errorMessage,
    this.selectedVariant,
    this.selectedAddons = const {},
    this.selectedSpiceLevel = 'Medium',
    this.customNotes = '',
    this.quantity = 1,
    this.totalPrice = 0.0,
    this.gst = 0.0,
    this.platformFee = 5.0,
  });

  FoodDetailsState copyWith({
    FoodDetailModel? food,
    List<FoodVariantModel>? variants,
    List<FoodAddonModel>? addons,
    List<FoodModel>? recommended,
    List<ReviewModel>? reviews,
    bool? isLoading,
    String? errorMessage,
    FoodVariantModel? selectedVariant,
    Set<int>? selectedAddons,
    String? selectedSpiceLevel,
    String? customNotes,
    int? quantity,
    double? totalPrice,
    double? gst,
    double? platformFee,
  }) {
    return FoodDetailsState(
      food: food ?? this.food,
      variants: variants ?? this.variants,
      addons: addons ?? this.addons,
      recommended: recommended ?? this.recommended,
      reviews: reviews ?? this.reviews,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedVariant: selectedVariant ?? this.selectedVariant,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      selectedSpiceLevel: selectedSpiceLevel ?? this.selectedSpiceLevel,
      customNotes: customNotes ?? this.customNotes,
      quantity: quantity ?? this.quantity,
      totalPrice: totalPrice ?? this.totalPrice,
      gst: gst ?? this.gst,
      platformFee: platformFee ?? this.platformFee,
    );
  }
}

class FoodDetailsNotifier extends StateNotifier<FoodDetailsState> {
  final FoodRepository _repository;
  final int _foodId;

  FoodDetailsNotifier(this._repository, this._foodId) : super(FoodDetailsState()) {
    loadFoodDetails();
  }

  Future<void> loadFoodDetails() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final details = await _repository.getFoodDetails(_foodId);
      final variants = await _repository.getVariants(_foodId);
      final addons = await _repository.getAddons(_foodId);
      final recommended = await _repository.getRecommended(_foodId);
      final reviews = await _repository.getReviews(_foodId);

      state = state.copyWith(
        food: details,
        variants: variants,
        addons: addons,
        recommended: recommended,
        reviews: reviews,
        selectedVariant: variants.isNotEmpty ? variants.first : null,
        isLoading: false,
      );
      _calculatePrice();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void selectVariant(FoodVariantModel variant) {
    state = state.copyWith(selectedVariant: variant);
    _calculatePrice();
  }

  void toggleAddon(int id) {
    final nextAddons = Set<int>.from(state.selectedAddons);
    if (nextAddons.contains(id)) {
      nextAddons.remove(id);
    } else {
      nextAddons.add(id);
    }
    state = state.copyWith(selectedAddons: nextAddons);
    _calculatePrice();
  }

  void setSpiceLevel(String level) {
    state = state.copyWith(selectedSpiceLevel: level);
  }

  void updateNotes(String notes) {
    state = state.copyWith(customNotes: notes);
  }

  void updateQuantity(int change) {
    final nextQty = state.quantity + change;
    if (nextQty >= 1 && nextQty <= 99) {
      state = state.copyWith(quantity: nextQty);
      _calculatePrice();
    }
  }

  void _calculatePrice() {
    final food = state.food;
    if (food == null) return;

    // Base price from variant or main food item
    final double basePrice = state.selectedVariant?.price ?? food.price;

    // Addons price sum
    double addonsPrice = 0.0;
    for (final addonId in state.selectedAddons) {
      final addon = state.addons.firstWhere((a) => a.id == addonId);
      addonsPrice += addon.price;
    }

    final double itemsTotal = (basePrice + addonsPrice) * state.quantity;
    final double gst = itemsTotal * 0.05; // 5% GST
    final double platformFee = 5.0; // ₹5 platform fee

    state = state.copyWith(
      totalPrice: itemsTotal + gst + platformFee,
      gst: gst,
      platformFee: platformFee,
    );
  }
}

final foodDetailsProvider = StateNotifierProvider.family<FoodDetailsNotifier, FoodDetailsState, int>((ref, foodId) {
  final repo = ref.read(foodRepositoryProvider);
  return FoodDetailsNotifier(repo, foodId);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/menu_models.dart';
import '../data/repositories/menu_repository.dart';

final activeMenuCategoryProvider = StateProvider.autoDispose<int?>((ref) => null);

class MenuState {
  final List<FoodCategoryModel> categories;
  final bool isLoading;
  final String? errorMessage;

  MenuState({
    required this.categories,
    required this.isLoading,
    this.errorMessage,
  });

  MenuState.initial()
      : categories = [],
        isLoading = true,
        errorMessage = null;

  MenuState copyWith({
    List<FoodCategoryModel>? categories,
    bool? isLoading,
    String? errorMessage,
  }) {
    return MenuState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class MenuNotifier extends StateNotifier<MenuState> {
  final MenuRepository _repository;

  MenuNotifier(this._repository) : super(MenuState.initial()) {
    loadMenu();
  }

  Future<void> loadMenu() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await _repository.getMenu();
      state = MenuState(categories: data, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // --- Category Actions ---
  Future<void> addCategory(String name, String? description) async {
    try {
      final newCat = await _repository.createCategory(name, description);
      // Construct category with empty food list
      final categoryWithFoods = FoodCategoryModel(
        id: newCat.id,
        restaurantId: newCat.restaurantId,
        name: newCat.name,
        description: newCat.description,
        foods: [],
      );
      state = state.copyWith(categories: [...state.categories, categoryWithFoods]);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateCategory(int id, String name, String? description) async {
    try {
      final updated = await _repository.updateCategory(id, name, description);
      final list = state.categories.map((c) {
        if (c.id == id) {
          return FoodCategoryModel(
            id: c.id,
            restaurantId: c.restaurantId,
            name: updated.name,
            description: updated.description,
            foods: c.foods,
          );
        }
        return c;
      }).toList();
      state = state.copyWith(categories: list);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _repository.deleteCategory(id);
      final list = state.categories.where((c) => c.id != id).toList();
      state = state.copyWith(categories: list);
    } catch (e) {
      rethrow;
    }
  }

  // --- Food Item Actions ---
  Future<void> addFoodItem(Map<String, dynamic> data) async {
    try {
      await _repository.addFoodItem(data);
      // Re-trigger complete reload to align with dynamic nested relations
      await loadMenu();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateFoodItem(int id, Map<String, dynamic> data) async {
    try {
      await _repository.updateFoodItem(id, data);
      await loadMenu();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteFoodItem(int id) async {
    try {
      await _repository.deleteFoodItem(id);
      await loadMenu();
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle food/variant/addon availability
  Future<void> toggleAvailability(String type, int itemId, bool isAvailable) async {
    try {
      // Local optimistic update
      final updatedList = state.categories.map((cat) {
        final updatedFoods = cat.foods.map((food) {
          if (type == 'food' && food.id == itemId) {
            return _updateFoodAvailability(food, isAvailable);
          } else if (type == 'variant') {
            final vars = food.variants.map((v) => v.id == itemId ? _updateVariantAvailability(v, isAvailable) : v).toList();
            return _cloneFoodWithVariants(food, vars);
          } else if (type == 'addon') {
            final addons = food.addons.map((a) => a.id == itemId ? _updateAddonAvailability(a, isAvailable) : a).toList();
            return _cloneFoodWithAddons(food, addons);
          }
          return food;
        }).toList();
        return FoodCategoryModel(
          id: cat.id,
          restaurantId: cat.restaurantId,
          name: cat.name,
          description: cat.description,
          foods: updatedFoods,
        );
      }).toList();
      
      state = state.copyWith(categories: updatedList);

      // Perform remote API call
      await _repository.updateAvailability(type, itemId, isAvailable);
    } catch (e) {
      // Re-trigger load to revert optimistic state on failure
      await loadMenu();
      rethrow;
    }
  }

  FoodItemModel _updateFoodAvailability(FoodItemModel f, bool isAvailable) {
    return FoodItemModel(
      id: f.id,
      restaurantId: f.restaurantId,
      foodCategoryId: f.foodCategoryId,
      name: f.name,
      description: f.description,
      price: f.price,
      discountPrice: f.discountPrice,
      preparationTime: f.preparationTime,
      gst: f.gst,
      packingCharges: f.packingCharges,
      ingredients: f.ingredients,
      image: f.image,
      isVeg: f.isVeg,
      isAvailable: isAvailable,
      variants: f.variants,
      addons: f.addons,
      images: f.images,
    );
  }

  FoodVariantModel _updateVariantAvailability(FoodVariantModel v, bool isAvailable) {
    return FoodVariantModel(
      id: v.id,
      foodId: v.foodId,
      name: v.name,
      price: v.price,
      isAvailable: isAvailable,
    );
  }

  FoodItemModel _cloneFoodWithVariants(FoodItemModel f, List<FoodVariantModel> vars) {
    return FoodItemModel(
      id: f.id,
      restaurantId: f.restaurantId,
      foodCategoryId: f.foodCategoryId,
      name: f.name,
      description: f.description,
      price: f.price,
      discountPrice: f.discountPrice,
      preparationTime: f.preparationTime,
      gst: f.gst,
      packingCharges: f.packingCharges,
      ingredients: f.ingredients,
      image: f.image,
      isVeg: f.isVeg,
      isAvailable: f.isAvailable,
      variants: vars,
      addons: f.addons,
      images: f.images,
    );
  }

  FoodAddonModel _updateAddonAvailability(FoodAddonModel a, bool isAvailable) {
    return FoodAddonModel(
      id: a.id,
      foodId: a.foodId,
      name: a.name,
      price: a.price,
      isAvailable: isAvailable,
    );
  }

  FoodItemModel _cloneFoodWithAddons(FoodItemModel f, List<FoodAddonModel> addons) {
    return FoodItemModel(
      id: f.id,
      restaurantId: f.restaurantId,
      foodCategoryId: f.foodCategoryId,
      name: f.name,
      description: f.description,
      price: f.price,
      discountPrice: f.discountPrice,
      preparationTime: f.preparationTime,
      gst: f.gst,
      packingCharges: f.packingCharges,
      ingredients: f.ingredients,
      image: f.image,
      isVeg: f.isVeg,
      isAvailable: f.isAvailable,
      variants: f.variants,
      addons: addons,
      images: f.images,
    );
  }
}

final menuListProvider = StateNotifierProvider<MenuNotifier, MenuState>((ref) {
  final repo = ref.watch(menuRepositoryProvider);
  return MenuNotifier(repo);
});

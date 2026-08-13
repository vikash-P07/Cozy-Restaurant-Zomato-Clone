import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../../restaurants/data/food_model.dart';

class CartItem {
  final FoodModel food;
  int quantity;
  final String? variantName;
  final List<String> addonNames;
  final String spiceLevel;
  final String specialInstructions;

  CartItem({
    required this.food,
    this.quantity = 1,
    this.variantName,
    this.addonNames = const [],
    this.spiceLevel = 'Medium',
    this.specialInstructions = '',
  });

  double get unitPrice {
    // Add dummy markup if variant or toppings exist to show pricing variance
    double extra = 0.0;
    if (variantName == 'Large Size (Double Cheese)' || variantName == 'Family Pack') {
      extra += 50.0;
    }
    extra += addonNames.length * 30.0;
    return food.price + extra;
  }
}

class CartState {
  final Map<int, CartItem> items;
  final Map<int, CartItem> savedForLaterItems;
  final String couponCode;
  final double discountAmount;
  final double deliveryTip;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final int? lastPlacedOrderId;
  final double? lastPlacedOrderAmount;

  // New fields populated from backend response
  final double backendSubtotal;
  final double backendDeliveryFee;
  final double backendPlatformFee;
  final double backendPackagingCharges;
  final double backendTaxAmount;
  final double backendDiscountAmount;
  final double backendTotal;

  CartState({
    this.items = const {},
    this.savedForLaterItems = const {},
    this.couponCode = '',
    this.discountAmount = 0.0,
    this.deliveryTip = 0.0,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.lastPlacedOrderId,
    this.lastPlacedOrderAmount,
    this.backendSubtotal = 0.0,
    this.backendDeliveryFee = 0.0,
    this.backendPlatformFee = 0.0,
    this.backendPackagingCharges = 0.0,
    this.backendTaxAmount = 0.0,
    this.backendDiscountAmount = 0.0,
    this.backendTotal = 0.0,
  });

  // Calculate fields only from backend response, using local values as initial fallback
  double get subtotal => items.isEmpty ? 0.0 : (backendSubtotal > 0 ? backendSubtotal : items.values.fold(0.0, (sum, item) => sum + (item.unitPrice * item.quantity)));
  double get deliveryFee => items.isEmpty ? 0.0 : (backendDeliveryFee > 0 ? backendDeliveryFee : (subtotal > 0 ? 40.0 : 0.0));
  double get platformFee => items.isEmpty ? 0.0 : (backendPlatformFee > 0 ? backendPlatformFee : (subtotal > 0 ? 5.0 : 0.0));
  double get packagingCharges => items.isEmpty ? 0.0 : (backendPackagingCharges > 0 ? backendPackagingCharges : (subtotal > 0 ? 15.0 : 0.0));
  double get taxAmount => items.isEmpty ? 0.0 : (backendTaxAmount > 0 ? backendTaxAmount : subtotal * 0.05);
  double get total => items.isEmpty ? 0.0 : (backendTotal > 0 ? backendTotal : subtotal + deliveryFee + platformFee + packagingCharges + taxAmount + deliveryTip - discountAmount);

  CartState copyWith({
    Map<int, CartItem>? items,
    Map<int, CartItem>? savedForLaterItems,
    String? couponCode,
    double? discountAmount,
    double? deliveryTip,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    int? lastPlacedOrderId,
    double? lastPlacedOrderAmount,
    double? backendSubtotal,
    double? backendDeliveryFee,
    double? backendPlatformFee,
    double? backendPackagingCharges,
    double? backendTaxAmount,
    double? backendDiscountAmount,
    double? backendTotal,
  }) {
    return CartState(
      items: items ?? this.items,
      savedForLaterItems: savedForLaterItems ?? this.savedForLaterItems,
      couponCode: couponCode ?? this.couponCode,
      discountAmount: discountAmount ?? this.discountAmount,
      deliveryTip: deliveryTip ?? this.deliveryTip,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      successMessage: successMessage,
      lastPlacedOrderId: lastPlacedOrderId ?? this.lastPlacedOrderId,
      lastPlacedOrderAmount: lastPlacedOrderAmount ?? this.lastPlacedOrderAmount,
      backendSubtotal: backendSubtotal ?? this.backendSubtotal,
      backendDeliveryFee: backendDeliveryFee ?? this.backendDeliveryFee,
      backendPlatformFee: backendPlatformFee ?? this.backendPlatformFee,
      backendPackagingCharges: backendPackagingCharges ?? this.backendPackagingCharges,
      backendTaxAmount: backendTaxAmount ?? this.backendTaxAmount,
      backendDiscountAmount: backendDiscountAmount ?? this.backendDiscountAmount,
      backendTotal: backendTotal ?? this.backendTotal,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  final Ref _ref;
  static const _cartKey = 'persisted_cart_items';

  CartNotifier(this._ref) : super(CartState()) {
    _loadCart(); // Restore cart on startup
  }

  // ── Sync Pricing Summary from Backend ───────────────────────
  Future<void> syncCartSummary() async {
    if (state.items.isEmpty) {
      state = state.copyWith(
        backendSubtotal: 0.0,
        backendDeliveryFee: 0.0,
        backendPlatformFee: 0.0,
        backendPackagingCharges: 0.0,
        backendTaxAmount: 0.0,
        backendDiscountAmount: 0.0,
        backendTotal: 0.0,
      );
      return;
    }

    try {
      final auth = _ref.read(authProvider);
      if (auth.user == null) return;

      final dio = _ref.read(dioClientProvider);
      final restaurantId = state.items.values.first.food.restaurantId;

      final itemsPayload = state.items.values.map((item) {
        return {
          'food_id': item.food.id,
          'quantity': item.quantity,
          if (item.variantName != null) 'variant': item.variantName,
          if (item.addonNames.isNotEmpty) 'addons': item.addonNames,
          if (item.specialInstructions.isNotEmpty) 'instructions': item.specialInstructions,
        };
      }).toList();

      final response = await dio.post(
        '/customer/cart/summary',
        data: {
          'restaurant_id': restaurantId,
          'items': itemsPayload,
          'coupon_code': state.couponCode.isNotEmpty ? state.couponCode : null,
          'delivery_tip': state.deliveryTip,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        state = state.copyWith(
          backendSubtotal: double.tryParse(data['subtotal']?.toString() ?? '0.0') ?? 0.0,
          backendDeliveryFee: double.tryParse(data['delivery_fee']?.toString() ?? '0.0') ?? 0.0,
          backendPlatformFee: double.tryParse(data['platform_fee']?.toString() ?? '0.0') ?? 0.0,
          backendPackagingCharges: double.tryParse(data['packaging_fee']?.toString() ?? '0.0') ?? 0.0,
          backendTaxAmount: double.tryParse(data['tax_amount']?.toString() ?? '0.0') ?? 0.0,
          backendDiscountAmount: double.tryParse(data['discount_amount']?.toString() ?? '0.0') ?? 0.0,
          backendTotal: double.tryParse(data['total']?.toString() ?? '0.0') ?? 0.0,
        );
      }
    } catch (e) {
      if (state.couponCode.isNotEmpty) {
        final errMsg = e.toString().replaceAll('Exception: ', '');
        state = state.copyWith(
          couponCode: '',
          discountAmount: 0.0,
          backendDiscountAmount: 0.0,
          errorMessage: errMsg,
        );
        await syncCartSummary();
      }
    }
  }

  // ── Persistence ────────────────────────────────────────────
  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final itemsList = state.items.values.map((item) => {
        'food': item.food.toJson(),
        'quantity': item.quantity,
        'variantName': item.variantName,
        'addonNames': item.addonNames,
        'spiceLevel': item.spiceLevel,
        'specialInstructions': item.specialInstructions,
      }).toList();
      await prefs.setString(_cartKey, jsonEncode(itemsList));
    } catch (_) {}
  }

  Future<void> _loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cartKey);
      if (raw == null || raw.isEmpty) return;
      final list = jsonDecode(raw) as List<dynamic>;
      final items = <int, CartItem>{};
      for (final entry in list) {
        final food = FoodModel.fromJson(Map<String, dynamic>.from(entry['food'] as Map));
        final item = CartItem(
          food: food,
          quantity: entry['quantity'] as int? ?? 1,
          variantName: entry['variantName'] as String?,
          addonNames: (entry['addonNames'] as List<dynamic>?)?.cast<String>() ?? [],
          spiceLevel: entry['spiceLevel'] as String? ?? 'Medium',
          specialInstructions: entry['specialInstructions'] as String? ?? '',
        );
        items[food.id] = item;
      }
      if (items.isNotEmpty && mounted) {
        state = state.copyWith(items: items);
        await syncCartSummary();
      }
    } catch (_) {}
  }
  // ───────────────────────────────────────────────────────────

  void addToCart(FoodModel? food, {String? variantName, List<String>? addonNames, String? spiceLevel, String? specialInstructions}) {
    if (food == null) return;
    
    final nextItems = Map<int, CartItem>.from(state.items);
    if (nextItems.containsKey(food.id)) {
      nextItems[food.id]!.quantity += 1;
    } else {
      nextItems[food.id] = CartItem(
        food: food,
        variantName: variantName,
        addonNames: addonNames ?? [],
        spiceLevel: spiceLevel ?? 'Medium',
        specialInstructions: specialInstructions ?? '',
      );
    }
    state = state.copyWith(items: nextItems);
    _saveCart();
    syncCartSummary();
  }

  void updateQuantity(int foodId, int change) {
    final nextItems = Map<int, CartItem>.from(state.items);
    if (nextItems.containsKey(foodId)) {
      final newQty = nextItems[foodId]!.quantity + change;
      if (newQty <= 0) {
        nextItems.remove(foodId);
      } else {
        nextItems[foodId]!.quantity = newQty;
      }
      state = state.copyWith(items: nextItems);
      _saveCart();
      syncCartSummary();
    }
  }

  void removeFromCart(int foodId) {
    final nextItems = Map<int, CartItem>.from(state.items);
    nextItems.remove(foodId);
    state = state.copyWith(items: nextItems);
    _saveCart();
    syncCartSummary();
  }

  void setDeliveryTip(double tip) {
    state = state.copyWith(deliveryTip: tip);
    syncCartSummary();
  }

  void saveForLater(int foodId) {
    final nextItems = Map<int, CartItem>.from(state.items);
    final nextSaved = Map<int, CartItem>.from(state.savedForLaterItems);
    
    if (nextItems.containsKey(foodId)) {
      final item = nextItems.remove(foodId)!;
      nextSaved[foodId] = item;
      state = state.copyWith(items: nextItems, savedForLaterItems: nextSaved);
      _saveCart();
      syncCartSummary();
    }
  }

  void moveToCart(int foodId) {
    final nextItems = Map<int, CartItem>.from(state.items);
    final nextSaved = Map<int, CartItem>.from(state.savedForLaterItems);

    if (nextSaved.containsKey(foodId)) {
      final item = nextSaved.remove(foodId)!;
      nextItems[foodId] = item;
      state = state.copyWith(items: nextItems, savedForLaterItems: nextSaved);
      _saveCart();
      syncCartSummary();
    }
  }

  void clearCart() {
    state = CartState();
    _saveCart(); // Clear persisted cart too
  }

  Future<void> applyCoupon(String code) async {
    state = state.copyWith(
      couponCode: code,
      errorMessage: null,
      successMessage: null,
    );
    await syncCartSummary();
  }

  void removeCoupon() {
    state = state.copyWith(
      couponCode: '',
      discountAmount: 0.0,
      backendDiscountAmount: 0.0,
      errorMessage: null,
      successMessage: null,
    );
    syncCartSummary();
  }

  Future<void> checkout({
    required int restaurantId,
    required String paymentMethod,
    required String deliveryAddress,
    String deliveryInstructions = '',
    String deliveryOption = 'now',
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final auth = _ref.read(authProvider);
      final dio = _ref.read(dioClientProvider);

      if (auth.user == null) {
        throw Exception('User not authenticated. Please login first.');
      }

      final itemsPayload = state.items.values.map((item) {
        return {
          'food_id': item.food.id,
          'quantity': item.quantity,
          if (item.variantName != null) 'variant': item.variantName,
          if (item.addonNames.isNotEmpty) 'addons': item.addonNames,
          if (item.specialInstructions.isNotEmpty) 'instructions': item.specialInstructions,
        };
      }).toList();

      final response = await dio.post(
        '/customer/checkout',
        data: {
          'user_id': auth.user!.id,
          'restaurant_id': restaurantId,
          'items': itemsPayload,
          'payment_method': paymentMethod,
          'delivery_address': deliveryAddress,
          'delivery_instructions': deliveryInstructions,
          'delivery_option': deliveryOption,
          'coupon_code': state.couponCode.isNotEmpty ? state.couponCode : null,
          'delivery_tip': state.deliveryTip,
          'city': 'Mumbai',
        },
      );

      final orderId = response.data['order']['id'] as int;
      final amount = double.tryParse(response.data['order']['amount']?.toString() ?? '0.0') ?? 0.0;
      final orderCode = response.data['order']['code']?.toString() ?? '#$orderId';

      state = state.copyWith(
        isSubmitting: false,
        lastPlacedOrderId: orderId,
        lastPlacedOrderAmount: amount,
        successMessage: 'Order $orderCode placed successfully!',
      );
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(ref);
});

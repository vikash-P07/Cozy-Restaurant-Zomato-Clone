import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../data/repositories/request_repository.dart';

enum RequestListStatus {
  loading,
  loaded,
  error,
}

class DeliveryRequestModel {
  final String id;
  final String orderNumber;
  final String restaurantName;
  final String? restaurantImageUrl;
  final double restaurantRating;
  final int restaurantRatingCount;
  final String restaurantArea;
  final String? badge; // e.g. 'New Request', 'High Demand Area'
  final String pickupAddress;
  final String? restaurantPhone;
  final String customerName;
  final String dropAddress;
  final double distance;
  final double distanceToPickup;
  final double distanceToDrop;
  final double estimatedEarnings;
  final int estimatedDeliveryTimeMinutes;
  final int totalTimeMinutes;
  final String paymentMethod;
  final double orderAmount;
  final int secondsLeft;
  final int itemCount;
  final List<OrderItemModel> orderItems;
  final String? specialInstructions;

  DeliveryRequestModel({
    required this.id,
    required this.orderNumber,
    required this.restaurantName,
    this.restaurantImageUrl,
    this.restaurantRating = 4.5,
    this.restaurantRatingCount = 500,
    this.restaurantArea = '',
    this.badge,
    required this.pickupAddress,
    this.restaurantPhone,
    required this.customerName,
    required this.dropAddress,
    required this.distance,
    this.distanceToPickup = 0.0,
    this.distanceToDrop = 0.0,
    required this.estimatedEarnings,
    required this.estimatedDeliveryTimeMinutes,
    this.totalTimeMinutes = 0,
    required this.paymentMethod,
    required this.orderAmount,
    this.secondsLeft = 30,
    this.itemCount = 0,
    this.orderItems = const [],
    this.specialInstructions,
  });

  DeliveryRequestModel copyWith({int? secondsLeft}) {
    return DeliveryRequestModel(
      id: id,
      orderNumber: orderNumber,
      restaurantName: restaurantName,
      restaurantImageUrl: restaurantImageUrl,
      restaurantRating: restaurantRating,
      restaurantRatingCount: restaurantRatingCount,
      restaurantArea: restaurantArea,
      badge: badge,
      pickupAddress: pickupAddress,
      restaurantPhone: restaurantPhone,
      customerName: customerName,
      dropAddress: dropAddress,
      distance: distance,
      distanceToPickup: distanceToPickup,
      distanceToDrop: distanceToDrop,
      estimatedEarnings: estimatedEarnings,
      estimatedDeliveryTimeMinutes: estimatedDeliveryTimeMinutes,
      totalTimeMinutes: totalTimeMinutes,
      paymentMethod: paymentMethod,
      orderAmount: orderAmount,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      itemCount: itemCount,
      orderItems: orderItems,
      specialInstructions: specialInstructions,
    );
  }

  factory DeliveryRequestModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['order_items'] as List? ?? [];
    return DeliveryRequestModel(
      id: json['id']?.toString() ?? '',
      orderNumber: json['order_number'] ?? '#CD-0000',
      restaurantName: json['restaurant_name'] ?? 'Restaurant',
      restaurantImageUrl: json['restaurant_image'],
      restaurantRating: double.tryParse(json['restaurant_rating']?.toString() ?? '4.5') ?? 4.5,
      restaurantRatingCount: int.tryParse(json['restaurant_rating_count']?.toString() ?? '500') ?? 500,
      restaurantArea: json['restaurant_area'] ?? '',
      badge: json['badge'],
      pickupAddress: json['pickup_address'] ?? '',
      restaurantPhone: json['restaurant_phone'],
      customerName: json['customer_name'] ?? 'Customer',
      dropAddress: json['drop_address'] ?? '',
      distance: double.tryParse(json['distance']?.toString() ?? '0.0') ?? 0.0,
      distanceToPickup: double.tryParse(json['distance_to_pickup']?.toString() ?? '0.0') ?? 0.0,
      distanceToDrop: double.tryParse(json['distance_to_drop']?.toString() ?? '0.0') ?? 0.0,
      estimatedEarnings: double.tryParse(json['earnings']?.toString() ?? '0.0') ?? 0.0,
      estimatedDeliveryTimeMinutes: int.tryParse(json['est_time']?.toString() ?? '30') ?? 30,
      totalTimeMinutes: int.tryParse(json['total_time']?.toString() ?? '0') ?? 0,
      paymentMethod: json['payment_method'] ?? 'Online Payment',
      orderAmount: double.tryParse(json['order_amount']?.toString() ?? '0.0') ?? 0.0,
      secondsLeft: int.tryParse(json['seconds_left']?.toString() ?? '30') ?? 30,
      itemCount: int.tryParse(json['item_count']?.toString() ?? '0') ?? rawItems.length,
      orderItems: rawItems.map((i) => OrderItemModel.fromJson(i)).toList(),
      specialInstructions: json['special_instructions'],
    );
  }
}

class OrderItemModel {
  final String name;
  final int qty;
  final double price;
  final String? addons;

  OrderItemModel({
    required this.name,
    required this.qty,
    required this.price,
    this.addons,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      name: json['name'] ?? 'Item',
      qty: int.tryParse(json['qty']?.toString() ?? '1') ?? 1,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      addons: json['addons'],
    );
  }
}

class RequestState {
  final RequestListStatus status;
  final String? errorMessage;
  final List<DeliveryRequestModel> requests;
  final DeliveryRequestModel? selectedRequest;
  final String searchQuery;
  final String selectedFilter;

  RequestState({
    required this.status,
    this.errorMessage,
    this.requests = const [],
    this.selectedRequest,
    this.searchQuery = '',
    this.selectedFilter = 'Nearby',
  });

  RequestState copyWith({
    RequestListStatus? status,
    String? errorMessage,
    List<DeliveryRequestModel>? requests,
    DeliveryRequestModel? selectedRequest,
    String? searchQuery,
    String? selectedFilter,
  }) {
    return RequestState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      requests: requests ?? this.requests,
      selectedRequest: selectedRequest ?? this.selectedRequest,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class RequestNotifier extends StateNotifier<RequestState> {
  final RequestRepository _repository;
  Timer? _countdownTimer;

  RequestNotifier(this._repository) : super(RequestState(status: RequestListStatus.loading)) {
    fetchRequests();
    _startCountdownTimer();
  }

  Future<void> fetchRequests() async {
    state = state.copyWith(status: RequestListStatus.loading);
    try {
      final response = await _repository.getDeliveryRequests();
      if (response.data['status'] == true) {
        final List list = response.data['data'] ?? [];
        final requests = list.map((json) => DeliveryRequestModel.fromJson(json)).toList();
        state = state.copyWith(
          status: RequestListStatus.loaded,
          requests: requests,
        );
      } else {
        state = state.copyWith(status: RequestListStatus.error, errorMessage: 'Failed to retrieve requests');
      }
    } on DioException catch (e) {
      state = state.copyWith(status: RequestListStatus.error, errorMessage: e.message ?? 'Network error');
    } catch (_) {
      state = state.copyWith(status: RequestListStatus.error, errorMessage: 'An unexpected error occurred');
    }
  }

  void selectRequest(DeliveryRequestModel request) {
    state = state.copyWith(selectedRequest: request);
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void updateFilter(String filter) {
    state = state.copyWith(selectedFilter: filter);
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.requests.isEmpty) return;

      var updated = <DeliveryRequestModel>[];
      var expiredList = <DeliveryRequestModel>[];

      for (var req in state.requests) {
        if (req.secondsLeft > 1) {
          updated.add(req.copyWith(secondsLeft: req.secondsLeft - 1));
        } else {
          expiredList.add(req);
        }
      }

      state = state.copyWith(
        requests: updated,
        selectedRequest: state.selectedRequest != null
            ? (updated.any((r) => r.id == state.selectedRequest!.id)
                ? updated.firstWhere((r) => r.id == state.selectedRequest!.id)
                : null)
            : null,
      );

      for (var exp in expiredList) {
        autoRejectRequest(exp.id);
      }
    });
  }

  Future<void> autoRejectRequest(String id) async {
    try {
      await _repository.rejectRequest(id, 'Timeout Expired');
    } catch (_) {}
  }

  Future<bool> acceptRequest(String id) async {
    try {
      final response = await _repository.acceptRequest(id);
      if (response.data['status'] == true) {
        // Remove from local list
        state = state.copyWith(
          requests: state.requests.where((r) => r.id != id).toList(),
          selectedRequest: state.selectedRequest?.id == id ? null : state.selectedRequest,
        );
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('RequestNotifier acceptRequest error', error: e);
      return false;
    }
  }

  Future<bool> rejectRequest(String id, String reason) async {
    try {
      final response = await _repository.rejectRequest(id, reason);
      if (response.data['status'] == true) {
        state = state.copyWith(
          requests: state.requests.where((r) => r.id != id).toList(),
          selectedRequest: state.selectedRequest?.id == id ? null : state.selectedRequest,
        );
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('RequestNotifier rejectRequest error', error: e);
      return false;
    }
  }

  List<DeliveryRequestModel> getFilteredRequests() {
    var list = state.requests;

    // Search query
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      list = list.where((r) =>
          r.restaurantName.toLowerCase().contains(query) ||
          r.pickupAddress.toLowerCase().contains(query) ||
          r.id.toLowerCase().contains(query)).toList();
    }

    // Filters
    if (state.selectedFilter == 'Highest Earnings') {
      list.sort((a, b) => b.estimatedEarnings.compareTo(a.estimatedEarnings));
    } else if (state.selectedFilter == 'Shortest Distance') {
      list.sort((a, b) => a.distance.compareTo(b.distance));
    } else if (state.selectedFilter == 'Newest') {
      // Default list order is newest or we can sort by id desc
    }

    return list;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}

final requestNotifierProvider = StateNotifierProvider<RequestNotifier, RequestState>((ref) {
  final repository = ref.watch(requestRepositoryProvider);
  return RequestNotifier(repository);
});

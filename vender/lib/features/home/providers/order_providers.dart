import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/utils/logger.dart';
import '../data/models/order_model.dart';
import '../data/repositories/order_repository.dart';

// --- Order Counts Provider ---

class OrderCountsNotifier extends StateNotifier<AsyncValue<Map<String, int>>> {
  final OrderRepository _repository;

  OrderCountsNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    try {
      final remote = await _repository.getRemoteCounts();
      state = AsyncValue.data(remote);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> refresh() async {
    try {
      final remote = await _repository.getRemoteCounts();
      state = AsyncValue.data(remote);
    } catch (e) {
      logger.e('Failed to refresh order counts: $e');
    }
  }
}

final orderCountsProvider = StateNotifierProvider<OrderCountsNotifier, AsyncValue<Map<String, int>>>((ref) {
  final repo = ref.watch(orderRepositoryProvider);
  return OrderCountsNotifier(repo);
});

// --- Orders List State & Notifier ---

class OrdersState {
  final List<OrderModel> orders;
  final bool isLoading;
  final bool isMoreLoading;
  final String statusFilter; // all, new, accepted, preparing, ready, picked_up, completed, cancelled
  final String searchQuery;
  final int page;
  final bool hasMore;
  final Object? error;

  OrdersState({
    required this.orders,
    required this.isLoading,
    required this.isMoreLoading,
    required this.statusFilter,
    required this.searchQuery,
    required this.page,
    required this.hasMore,
    this.error,
  });

  OrdersState.initial()
      : orders = [],
        isLoading = true,
        isMoreLoading = false,
        statusFilter = 'all',
        searchQuery = '',
        page = 1,
        hasMore = true,
        error = null;

  OrdersState copyWith({
    List<OrderModel>? orders,
    bool? isLoading,
    bool? isMoreLoading,
    String? statusFilter,
    String? searchQuery,
    int? page,
    bool? hasMore,
    Object? error,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      isMoreLoading: isMoreLoading ?? this.isMoreLoading,
      statusFilter: statusFilter ?? this.statusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      error: error ?? this.error,
    );
  }
}

class OrdersListNotifier extends StateNotifier<OrdersState> {
  final OrderRepository _repository;
  final Ref _ref;
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription? _streamSubscription;
  Timer? _debounceTimer;

  OrdersListNotifier(this._repository, this._ref) : super(OrdersState.initial()) {
    loadOrders(fromCache: false);
    _subscribeToStream();
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    _debounceTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Load orders list
  Future<void> loadOrders({bool fromCache = false, bool isRefreshing = false}) async {
    if (isRefreshing) {
      state = state.copyWith(isLoading: true, page: 1, hasMore: true, error: null);
    }

    try {
      final remoteOrders = await _repository.getRemoteOrders(
        status: state.statusFilter,
        search: state.searchQuery,
        page: state.page,
      );

      final updatedOrders = state.page == 1 ? remoteOrders : [...state.orders, ...remoteOrders];
      state = state.copyWith(
        orders: updatedOrders,
        isLoading: false,
        isMoreLoading: false,
        hasMore: remoteOrders.length >= 10,
      );
    } catch (e) {
      logger.e('Failed to load orders: $e');
      state = state.copyWith(
        isLoading: false,
        isMoreLoading: false,
        error: state.page == 1 ? e : null,
      );
    }
  }

  /// Trigger load more for pagination
  Future<void> loadMore() async {
    if (state.isLoading || state.isMoreLoading || !state.hasMore) return;

    state = state.copyWith(isMoreLoading: true, page: state.page + 1);
    await loadOrders();
  }

  /// Pull to refresh
  Future<void> refresh() async {
    state = state.copyWith(page: 1, hasMore: true);
    await Future.wait([
      loadOrders(isRefreshing: true),
      _ref.read(orderCountsProvider.notifier).refresh(),
    ]);
  }

  /// Change active filter tab
  void setFilter(String status) {
    if (state.statusFilter == status) return;
    state = state.copyWith(statusFilter: status, page: 1, hasMore: true, isLoading: true, orders: []);
    loadOrders(fromCache: false);
  }

  /// Search query updates with debounce
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      state = state.copyWith(page: 1, hasMore: true, isLoading: true, orders: []);
      loadOrders();
    });
  }

  /// Accepts an order and updates local state
  Future<void> acceptOrder(int id) async {
    final updated = await _repository.acceptOrder(id);
    _updateOrderInList(updated);
    _ref.read(orderCountsProvider.notifier).refresh();
  }

  /// Rejects an order with mandatory reason
  Future<void> rejectOrder(int id, String reason) async {
    final updated = await _repository.rejectOrder(id, reason);
    _updateOrderInList(updated);
    _ref.read(orderCountsProvider.notifier).refresh();
  }

  /// Starts preparing order
  Future<void> startPreparing(int id, int prepTime) async {
    final updated = await _repository.startPreparing(id, prepTime);
    _updateOrderInList(updated);
    _ref.read(orderCountsProvider.notifier).refresh();
  }

  /// Mark order ready for pickup
  Future<void> markReadyForPickup(int id) async {
    final updated = await _repository.markReadyForPickup(id);
    _updateOrderInList(updated);
    _ref.read(orderCountsProvider.notifier).refresh();
  }

  /// Listens to real-time events via Server-Sent Events (SSE)
  void _subscribeToStream() {
    _streamSubscription?.cancel();
    _streamSubscription = _repository.connectToOrdersStream().listen(
      (event) async {
        final eventType = event['event'] as String?;
        final orderData = event['data'] as Map<String, dynamic>?;

        if (orderData != null) {
          final order = OrderModel.fromJson(orderData);
          logger.i('Real-time SSE event received: $eventType for Order #${order.orderCode}');

          // Play custom Sound alert for new incoming orders
          if (order.status == 'Pending') {
            try {
              await _audioPlayer.play(UrlSource('https://assets.mixkit.co/active_storage/sfx/2869/2869-84.wav'));
            } catch (e) {
              logger.e('Failed to play incoming order sound: $e');
              // Fallback
              await SystemSound.play(SystemSoundType.alert);
            }
          }

          // Update lists and counts
          _updateOrderInList(order);
          _ref.read(orderCountsProvider.notifier).refresh();
        }
      },
      onError: (err) {
        logger.e('SSE stream error: $err. Reconnecting in 5 seconds...');
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            _subscribeToStream();
          }
        });
      },
      onDone: () {
        logger.w('SSE connection closed. Reconnecting in 5 seconds...');
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            _subscribeToStream();
          }
        });
      },
      cancelOnError: true,
    );
  }

  void reconnectStream() {
    logger.i('Reconnecting SSE stream manually...');
    _subscribeToStream();
  }

  void _updateOrderInList(OrderModel updatedOrder) {
    final list = [...state.orders];
    final index = list.indexWhere((element) => element.id == updatedOrder.id);

    // Mapped filter check
    final isMatchingFilter = _isOrderMatchingFilter(updatedOrder.status, state.statusFilter);

    if (index != -1) {
      if (isMatchingFilter) {
        // Update in place
        list[index] = updatedOrder;
      } else {
        // Status changed out of filter, remove from active list
        list.removeAt(index);
      }
    } else {
      if (isMatchingFilter) {
        // Insert new order at top
        list.insert(0, updatedOrder);
      }
    }
    state = state.copyWith(orders: list);
  }

  bool _isOrderMatchingFilter(String orderStatus, String filter) {
    if (filter == 'all') return true;
    switch (filter) {
      case 'new':
        return orderStatus == 'Pending';
      case 'accepted':
        return orderStatus == 'Restaurant Accepted';
      case 'preparing':
        return orderStatus == 'Preparing';
      case 'ready':
        return orderStatus == 'Ready For Pickup';
      case 'picked_up':
        return ['Assigned To Driver', 'Picked Up', 'On The Way'].contains(orderStatus);
      case 'completed':
        return orderStatus == 'Delivered';
      case 'cancelled':
        return ['Cancelled', 'Rejected', 'Refunded'].contains(orderStatus);
      default:
        return false;
    }
  }
}

final ordersListProvider = StateNotifierProvider<OrdersListNotifier, OrdersState>((ref) {
  final repo = ref.watch(orderRepositoryProvider);
  return OrdersListNotifier(repo, ref);
});

// --- Order Details Provider (Individual Order Auto-Dispose) ---

final orderDetailsProvider = FutureProvider.autoDispose.family<OrderModel, int>((ref, orderId) async {
  final repo = ref.watch(orderRepositoryProvider);
  return repo.getOrderDetails(orderId);
});

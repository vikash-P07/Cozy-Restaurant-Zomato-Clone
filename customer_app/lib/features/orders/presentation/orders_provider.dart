import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../data/order_model.dart';
import '../data/order_repository.dart';

// ── Repository Provider ───────────────────────────────────────────────────
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return OrderRepository(dioClient);
});

// ── Orders State ──────────────────────────────────────────────────────────
class OrdersState {
  final List<OrderModel> activeOrders;
  final List<OrderModel> completedOrders;
  final List<OrderModel> cancelledOrders;
  final bool isLoading;
  final String? errorMessage;

  const OrdersState({
    this.activeOrders = const [],
    this.completedOrders = const [],
    this.cancelledOrders = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  OrdersState copyWith({
    List<OrderModel>? activeOrders,
    List<OrderModel>? completedOrders,
    List<OrderModel>? cancelledOrders,
    bool? isLoading,
    String? errorMessage,
  }) =>
      OrdersState(
        activeOrders: activeOrders ?? this.activeOrders,
        completedOrders: completedOrders ?? this.completedOrders,
        cancelledOrders: cancelledOrders ?? this.cancelledOrders,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage,
      );
}

// ── Orders Notifier ───────────────────────────────────────────────────────
class OrdersNotifier extends StateNotifier<OrdersState> {
  final OrderRepository _repository;
  final Ref _ref;
  Timer? _pollTimer;

  OrdersNotifier(this._repository, this._ref) : super(const OrdersState()) {
    loadOrders();
    // Auto-poll every 30 seconds for real-time-ish updates
    _pollTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshActive(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  int? get _userId {
    final auth = _ref.read(authProvider);
    return auth.user?.id;
  }

  Future<void> loadOrders() async {
    final uid = _userId;
    if (uid == null) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final results = await Future.wait([
        _repository.getActiveOrders(uid),
        _repository.getCompletedOrders(uid),
        _repository.getCancelledOrders(uid),
      ]);
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          activeOrders: results[0],
          completedOrders: results[1],
          cancelledOrders: results[2],
        );
      }
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isLoading: false, errorMessage: e.toString());
      }
    }
  }

  Future<void> _refreshActive() async {
    final uid = _userId;
    if (uid == null || !mounted) return;
    try {
      final active = await _repository.getActiveOrders(uid);
      if (mounted) state = state.copyWith(activeOrders: active);
    } catch (_) {}
  }

  Future<OrderModel?> getOrderDetail(int orderId) async {
    final uid = _userId;
    if (uid == null) return null;
    try {
      return await _repository.getOrderDetail(orderId, uid);
    } catch (_) {
      return null;
    }
  }

  Future<bool> cancelOrder(int orderId, {String? reason}) async {
    final uid = _userId;
    if (uid == null) return false;
    try {
      final success = await _repository.cancelOrder(orderId, uid, reason: reason);
      if (success) await loadOrders(); // Refresh all tabs
      return success;
    } catch (_) {
      return false;
    }
  }
}

// ── Provider ──────────────────────────────────────────────────────────────
final ordersProvider = StateNotifierProvider<OrdersNotifier, OrdersState>((ref) {
  final repository = ref.read(orderRepositoryProvider);
  return OrdersNotifier(repository, ref);
});


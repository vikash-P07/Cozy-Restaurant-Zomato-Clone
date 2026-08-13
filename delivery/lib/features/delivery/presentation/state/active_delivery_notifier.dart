import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/services/logger_service.dart';
import '../../data/models/active_delivery_model.dart';
import '../../data/repositories/delivery_repository.dart';

enum ActiveDeliveryStatus {
  idle,
  loading,
  active,
  error,
}

class ActiveDeliveryState {
  final ActiveDeliveryStatus status;
  final ActiveDeliveryModel? delivery;
  final String? errorMessage;
  final Position? currentPosition;

  ActiveDeliveryState({
    required this.status,
    this.delivery,
    this.errorMessage,
    this.currentPosition,
  });

  ActiveDeliveryState copyWith({
    ActiveDeliveryStatus? status,
    ActiveDeliveryModel? delivery,
    String? errorMessage,
    Position? currentPosition,
  }) {
    return ActiveDeliveryState(
      status: status ?? this.status,
      delivery: delivery ?? this.delivery,
      errorMessage: errorMessage ?? this.errorMessage,
      currentPosition: currentPosition ?? this.currentPosition,
    );
  }
}

class ActiveDeliveryNotifier extends StateNotifier<ActiveDeliveryState> with WidgetsBindingObserver {
  final DeliveryRepository _repository;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _pollingTimer;
  Position? _lastSentPosition;

  ActiveDeliveryNotifier(this._repository)
      : super(ActiveDeliveryState(status: ActiveDeliveryStatus.idle)) {
    WidgetsBinding.instance.addObserver(this);
    fetchActiveDelivery();
  }

  /// Pause/resume GPS polling when app goes to background to conserve battery
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.inactive ||
        lifecycleState == AppLifecycleState.detached) {
      // Suspend polling — the stream position updates are already paused by the OS
      _pollingTimer?.cancel();
      _pollingTimer = null;
    } else if (lifecycleState == AppLifecycleState.resumed) {
      // Resume fallback polling only if there is an active delivery
      if (state.status == ActiveDeliveryStatus.active && state.delivery != null) {
        _resumePollingTimer();
      }
    }
  }

  void _resumePollingTimer() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) async {
      try {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 5),
        );
        state = state.copyWith(currentPosition: pos);
        _sendLocationUpdate(pos);
      } catch (_) {}
    });
  }

  Future<void> fetchActiveDelivery() async {
    state = state.copyWith(status: ActiveDeliveryStatus.loading);
    try {
      final response = await _repository.getActiveDelivery();
      if (response.data['status'] == true && response.data['data'] != null) {
        final model = ActiveDeliveryModel.fromJson(response.data['data']);
        state = state.copyWith(
          status: ActiveDeliveryStatus.active,
          delivery: model,
        );
        _startLocationTracking();
      } else {
        state = state.copyWith(status: ActiveDeliveryStatus.idle, delivery: null);
        _stopLocationTracking();
      }
    } catch (e) {
      Logger.error('ActiveDeliveryNotifier fetchActiveDelivery error', error: e);
      state = state.copyWith(status: ActiveDeliveryStatus.error, errorMessage: 'Failed to load active delivery');
    }
  }

  Future<void> startNavigation() async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;
    try {
      await _repository.startNavigation(orderId);
      if (state.delivery != null) {
        state = state.copyWith(
          delivery: state.delivery!.copyWith(deliveryStep: 'navigate_to_restaurant'),
        );
      }
    } catch (_) {}
  }

  Future<void> arriveAtRestaurant() async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;
    try {
      await _repository.arrivedRestaurant(orderId);
      if (state.delivery != null) {
        state = state.copyWith(
          delivery: state.delivery!.copyWith(deliveryStep: 'pickup_confirmation'),
        );
      }
    } catch (_) {}
  }

  Future<bool> verifyPickupOtp(String otp) async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return false;
    try {
      final response = await _repository.verifyPickupOtp(orderId, otp);
      if (response.data['status'] == true) {
        if (state.delivery != null) {
          state = state.copyWith(
            delivery: state.delivery!.copyWith(
              status: 'picked_up',
              deliveryStep: 'navigate_to_customer',
            ),
          );
        }
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> startDelivery() async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;
    try {
      await _repository.startDelivery(orderId);
    } catch (_) {}
  }

  Future<void> arrivedAtCustomer() async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;
    try {
      await _repository.arrivedCustomer(orderId);
      if (state.delivery != null) {
        state = state.copyWith(
          delivery: state.delivery!.copyWith(deliveryStep: 'delivery_confirmation'),
        );
      }
    } catch (_) {}
  }

  Future<bool> verifyDeliveryOtp(String otp) async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return false;
    try {
      final response = await _repository.verifyDeliveryOtp(orderId, otp);
      if (response.data['status'] == true) {
        await completeDelivery();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> completeDelivery() async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;
    try {
      await _repository.completeDelivery(orderId);
      if (state.delivery != null) {
        state = state.copyWith(
          delivery: state.delivery!.copyWith(
            status: 'delivered',
            deliveryStep: 'success',
          ),
        );
      }
      _stopLocationTracking();
    } catch (_) {}
  }

  Future<void> failDelivery(String reason) async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;
    try {
      await _repository.failedDelivery(orderId, reason);
      if (state.delivery != null) {
        state = state.copyWith(
          delivery: state.delivery!.copyWith(
            status: 'failed',
            deliveryStep: 'failed',
            failureReason: reason,
          ),
        );
      }
      _stopLocationTracking();
    } catch (_) {}
  }

  void updateDeliveryStep(String step) {
    if (state.delivery != null) {
      state = state.copyWith(
        delivery: state.delivery!.copyWith(deliveryStep: step),
      );
    }
  }


  void toggleItemChecked(int index) {
    final delivery = state.delivery;
    if (delivery == null) return;
    final updatedItems = List<ActiveOrderItemModel>.from(delivery.items);
    updatedItems[index] = updatedItems[index].copyWith(isChecked: !updatedItems[index].isChecked);
    state = state.copyWith(
      delivery: delivery.copyWith(items: updatedItems),
    );
  }

  void _startLocationTracking() async {
    _positionSubscription?.cancel();
    
    // Check permission & service status
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    // Start location updates listener
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      state = state.copyWith(currentPosition: position);
      _sendLocationUpdate(position);
    });

    // Fallback periodic polling in case stream is inactive
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) async {
      try {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 5),
        );
        state = state.copyWith(currentPosition: pos);
        _sendLocationUpdate(pos);
      } catch (_) {}
    });
  }

  void _sendLocationUpdate(Position position) async {
    final orderId = state.delivery?.orderId;
    if (orderId == null) return;

    // Prevent duplicate updates
    if (_lastSentPosition != null &&
        _lastSentPosition!.latitude == position.latitude &&
        _lastSentPosition!.longitude == position.longitude &&
        _lastSentPosition!.heading == position.heading &&
        _lastSentPosition!.speed == position.speed &&
        _lastSentPosition!.accuracy == position.accuracy) {
      return;
    }

    try {
      await _repository.updateLocation(
        orderId: orderId,
        lat: position.latitude,
        lng: position.longitude,
        heading: position.heading,
        speed: position.speed,
        accuracy: position.accuracy,
        timestamp: position.timestamp.toIso8601String(),
      );
      _lastSentPosition = position;
    } catch (_) {}
  }

  void _stopLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _lastSentPosition = null;
  }

  void reset() {
    _stopLocationTracking();
    state = ActiveDeliveryState(status: ActiveDeliveryStatus.idle);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopLocationTracking();
    super.dispose();
  }
}

final activeDeliveryNotifierProvider =
    StateNotifierProvider<ActiveDeliveryNotifier, ActiveDeliveryState>((ref) {
  final repository = ref.watch(deliveryRepositoryProvider);
  return ActiveDeliveryNotifier(repository);
});

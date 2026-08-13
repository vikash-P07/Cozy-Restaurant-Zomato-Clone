import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/dashboard_repository.dart';

enum DashboardStatus {
  loading,
  loaded,
  error,
}

class DashboardState {
  final DashboardStatus status;
  final String? errorMessage;
  final bool isOnline;
  
  // Rider Profile
  final String riderName;
  final String? profilePhotoUrl;
  final int notificationCount;

  // Today Summary
  final double todayEarnings;
  final int todayDeliveries;
  final int activeDeliveriesCount;
  final double acceptanceRate;
  final double averageRating;

  // Current Active Delivery
  final Map<String, dynamic>? activeDelivery;

  // Available Requests (up to 3)
  final List<dynamic> availableRequests;

  DashboardState({
    required this.status,
    this.errorMessage,
    this.isOnline = false,
    this.riderName = '',
    this.profilePhotoUrl,
    this.notificationCount = 0,
    this.todayEarnings = 0.0,
    this.todayDeliveries = 0,
    this.activeDeliveriesCount = 0,
    this.acceptanceRate = 100.0,
    this.averageRating = 5.0,
    this.activeDelivery,
    this.availableRequests = const [],
  });

  DashboardState copyWith({
    DashboardStatus? status,
    String? errorMessage,
    bool? isOnline,
    String? riderName,
    String? profilePhotoUrl,
    int? notificationCount,
    double? todayEarnings,
    int? todayDeliveries,
    int? activeDeliveriesCount,
    double? acceptanceRate,
    double? averageRating,
    Map<String, dynamic>? activeDelivery,
    List<dynamic>? availableRequests,
  }) {
    return DashboardState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      isOnline: isOnline ?? this.isOnline,
      riderName: riderName ?? this.riderName,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      notificationCount: notificationCount ?? this.notificationCount,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      todayDeliveries: todayDeliveries ?? this.todayDeliveries,
      activeDeliveriesCount: activeDeliveriesCount ?? this.activeDeliveriesCount,
      acceptanceRate: acceptanceRate ?? this.acceptanceRate,
      averageRating: averageRating ?? this.averageRating,
      activeDelivery: activeDelivery ?? this.activeDelivery,
      availableRequests: availableRequests ?? this.availableRequests,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isOnline': isOnline,
      'riderName': riderName,
      'profilePhotoUrl': profilePhotoUrl,
      'notificationCount': notificationCount,
      'todayEarnings': todayEarnings,
      'todayDeliveries': todayDeliveries,
      'activeDeliveriesCount': activeDeliveriesCount,
      'acceptanceRate': acceptanceRate,
      'averageRating': averageRating,
      'activeDelivery': activeDelivery,
      'availableRequests': availableRequests,
    };
  }

  factory DashboardState.fromJson(Map<String, dynamic> json) {
    return DashboardState(
      status: DashboardStatus.loaded,
      isOnline: json['isOnline'] ?? false,
      riderName: json['riderName'] ?? '',
      profilePhotoUrl: json['profilePhotoUrl'],
      notificationCount: json['notificationCount'] ?? 0,
      todayEarnings: (json['todayEarnings'] ?? 0.0) as double,
      todayDeliveries: json['todayDeliveries'] ?? 0,
      activeDeliveriesCount: json['activeDeliveriesCount'] ?? 0,
      acceptanceRate: (json['acceptanceRate'] ?? 100.0) as double,
      averageRating: (json['averageRating'] ?? 5.0) as double,
      activeDelivery: json['activeDelivery'],
      availableRequests: json['availableRequests'] ?? const [],
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> with WidgetsBindingObserver {
  final DashboardRepository _repository;
  Timer? _refreshTimer;

  DashboardNotifier(this._repository) : super(DashboardState(status: DashboardStatus.loading)) {
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    await fetchDashboardData();
    _startRefreshTimer();
  }

  /// Pause/resume timer based on app lifecycle to prevent background polling
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      // App returned to foreground — resume polling if online
      _startRefreshTimer();
      if (state.isOnline) {
        fetchDashboardData(background: true);
      }
    } else if (lifecycleState == AppLifecycleState.paused ||
               lifecycleState == AppLifecycleState.inactive ||
               lifecycleState == AppLifecycleState.detached) {
      // App went to background — cancel timer to save battery
      _refreshTimer?.cancel();
      _refreshTimer = null;
    }
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (state.isOnline) {
        fetchDashboardData(background: true);
      }
    });
  }

  Future<void> fetchDashboardData({bool background = false}) async {
    if (!background) {
      state = state.copyWith(status: DashboardStatus.loading);
    }

    try {
      final response = await _repository.getDashboardData();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        
        final rider = data['rider'] ?? {};
        final summary = data['today_summary'] ?? {};
        final activeOrder = data['active_delivery'];
        final orders = data['available_orders'] ?? [];

        state = state.copyWith(
          status: DashboardStatus.loaded,
          isOnline: rider['status'] == 'online',
          riderName: rider['name'] ?? '',
          profilePhotoUrl: rider['profile_photo'],
          notificationCount: data['notification_count'] ?? 0,
          todayEarnings: double.tryParse(summary['earnings']?.toString() ?? '0.0') ?? 0.0,
          todayDeliveries: int.tryParse(summary['deliveries']?.toString() ?? '0') ?? 0,
          activeDeliveriesCount: activeOrder != null ? 1 : 0,
          acceptanceRate: double.tryParse(summary['acceptance_rate']?.toString() ?? '100.0') ?? 100.0,
          averageRating: double.tryParse(summary['average_rating']?.toString() ?? '5.0') ?? 5.0,
          activeDelivery: activeOrder,
          availableRequests: orders,
        );
      } else {
        state = state.copyWith(status: DashboardStatus.error, errorMessage: 'Unable to connect to server');
      }
    } on DioException {
      if (!background) {
        state = state.copyWith(status: DashboardStatus.error, errorMessage: 'No Internet Connection. Unable to connect to server.');
      }
    } catch (_) {
      if (!background) {
        state = state.copyWith(status: DashboardStatus.error, errorMessage: 'Unable to connect to server');
      }
    }
  }

  Future<void> toggleOnlineStatus() async {
    final originalStatus = state.isOnline;
    final nextStatus = !originalStatus;

    // Optimistic UI update
    state = state.copyWith(isOnline: nextStatus);

    try {
      final response = await _repository.updateRiderStatus(nextStatus);
      if (response.data['status'] == true) {
        await fetchDashboardData(background: true);
      } else {
        // Rollback state if failed
        state = state.copyWith(isOnline: originalStatus);
      }
    } catch (_) {
      state = state.copyWith(isOnline: originalStatus);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }
}

final dashboardNotifierProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return DashboardNotifier(repository);
});

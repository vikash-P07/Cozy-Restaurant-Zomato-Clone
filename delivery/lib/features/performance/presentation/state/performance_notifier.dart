import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/performance_repository.dart';

enum PerformanceStatus {
  initial,
  loading,
  loaded,
  error,
}

class PerformanceState {
  final PerformanceStatus status;
  final String? errorMessage;

  // Performance stats
  final double overallRating;
  final double acceptanceRate;
  final double completionRate;
  final double cancellationRate;
  final int averageDeliveryTime;
  final int todayDeliveries;
  final int weeklyDeliveries;
  final int monthlyDeliveries;
  final int lifetimeDeliveries;

  // Ratings & Reviews
  final int totalRatingsCount;
  final Map<int, int> ratingBreakdown;
  final List<dynamic> recentReviews;

  // Achievements & Rewards
  final List<dynamic> achievements;
  final int rewardPoints;
  final int currentLevel;
  final double levelProgress;
  final List<dynamic> upcomingRewards;

  // Chart statistics
  final String activeStatsType; // 'weekly', 'monthly', 'yearly'
  final List<dynamic> chartData;
  final int totalTripsCount;
  final double hoursOnlineCount;
  final double totalDistanceCount;
  final bool chartLoading;

  PerformanceState({
    required this.status,
    this.errorMessage,
    this.overallRating = 5.0,
    this.acceptanceRate = 100.0,
    this.completionRate = 100.0,
    this.cancellationRate = 0.0,
    this.averageDeliveryTime = 25,
    this.todayDeliveries = 0,
    this.weeklyDeliveries = 0,
    this.monthlyDeliveries = 0,
    this.lifetimeDeliveries = 0,
    this.totalRatingsCount = 0,
    this.ratingBreakdown = const {},
    this.recentReviews = const [],
    this.achievements = const [],
    this.rewardPoints = 0,
    this.currentLevel = 1,
    this.levelProgress = 0.0,
    this.upcomingRewards = const [],
    this.activeStatsType = 'weekly',
    this.chartData = const [],
    this.totalTripsCount = 0,
    this.hoursOnlineCount = 0.0,
    this.totalDistanceCount = 0.0,
    this.chartLoading = false,
  });

  PerformanceState copyWith({
    PerformanceStatus? status,
    String? errorMessage,
    double? overallRating,
    double? acceptanceRate,
    double? completionRate,
    double? cancellationRate,
    int? averageDeliveryTime,
    int? todayDeliveries,
    int? weeklyDeliveries,
    int? monthlyDeliveries,
    int? lifetimeDeliveries,
    int? totalRatingsCount,
    Map<int, int>? ratingBreakdown,
    List<dynamic>? recentReviews,
    List<dynamic>? achievements,
    int? rewardPoints,
    int? currentLevel,
    double? levelProgress,
    List<dynamic>? upcomingRewards,
    String? activeStatsType,
    List<dynamic>? chartData,
    int? totalTripsCount,
    double? hoursOnlineCount,
    double? totalDistanceCount,
    bool? chartLoading,
  }) {
    return PerformanceState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      overallRating: overallRating ?? this.overallRating,
      acceptanceRate: acceptanceRate ?? this.acceptanceRate,
      completionRate: completionRate ?? this.completionRate,
      cancellationRate: cancellationRate ?? this.cancellationRate,
      averageDeliveryTime: averageDeliveryTime ?? this.averageDeliveryTime,
      todayDeliveries: todayDeliveries ?? this.todayDeliveries,
      weeklyDeliveries: weeklyDeliveries ?? this.weeklyDeliveries,
      monthlyDeliveries: monthlyDeliveries ?? this.monthlyDeliveries,
      lifetimeDeliveries: lifetimeDeliveries ?? this.lifetimeDeliveries,
      totalRatingsCount: totalRatingsCount ?? this.totalRatingsCount,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
      recentReviews: recentReviews ?? this.recentReviews,
      achievements: achievements ?? this.achievements,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      currentLevel: currentLevel ?? this.currentLevel,
      levelProgress: levelProgress ?? this.levelProgress,
      upcomingRewards: upcomingRewards ?? this.upcomingRewards,
      activeStatsType: activeStatsType ?? this.activeStatsType,
      chartData: chartData ?? this.chartData,
      totalTripsCount: totalTripsCount ?? this.totalTripsCount,
      hoursOnlineCount: hoursOnlineCount ?? this.hoursOnlineCount,
      totalDistanceCount: totalDistanceCount ?? this.totalDistanceCount,
      chartLoading: chartLoading ?? this.chartLoading,
    );
  }
}

class PerformanceNotifier extends StateNotifier<PerformanceState> {
  final PerformanceRepository _repository;

  PerformanceNotifier(this._repository) : super(PerformanceState(status: PerformanceStatus.initial)) {
    loadAllPerformanceData();
  }

  Future<void> loadAllPerformanceData() async {
    state = state.copyWith(status: PerformanceStatus.loading);
    try {
      // 1. Load general performance stats
      final statsResp = await _repository.getPerformanceStats();
      final stats = statsResp.data['data'] ?? {};

      // 2. Load ratings breakdown
      final ratingsResp = await _repository.getRatingsBreakdown();
      final ratingsData = ratingsResp.data['data'] ?? {};
      final bdownRaw = ratingsData['breakdown'] ?? {};
      final Map<int, int> breakdown = {};
      bdownRaw.forEach((k, v) {
        breakdown[int.parse(k.toString())] = int.parse(v.toString());
      });

      // 3. Load achievements
      final achResp = await _repository.getAchievements();
      final achievementsList = achResp.data['data'] as List<dynamic>? ?? [];

      // 4. Load rewards
      final rewResp = await _repository.getRewards();
      final rewards = rewResp.data['data'] ?? {};

      // 5. Load default chart statistics
      final statsType = state.activeStatsType;
      final chartResp = await _repository.getChartStatistics(statsType);
      final chartDataRaw = chartResp.data['data'] ?? {};

      state = state.copyWith(
        status: PerformanceStatus.loaded,
        overallRating: double.tryParse(stats['overall_rating']?.toString() ?? '5.0') ?? 5.0,
        acceptanceRate: double.tryParse(stats['acceptance_rate']?.toString() ?? '100.0') ?? 100.0,
        completionRate: double.tryParse(stats['completion_rate']?.toString() ?? '100.0') ?? 100.0,
        cancellationRate: double.tryParse(stats['cancellation_rate']?.toString() ?? '0.0') ?? 0.0,
        averageDeliveryTime: int.tryParse(stats['average_delivery_time']?.toString() ?? '25') ?? 25,
        todayDeliveries: int.tryParse(stats['today_deliveries']?.toString() ?? '0') ?? 0,
        weeklyDeliveries: int.tryParse(stats['weekly_deliveries']?.toString() ?? '0') ?? 0,
        monthlyDeliveries: int.tryParse(stats['monthly_deliveries']?.toString() ?? '0') ?? 0,
        lifetimeDeliveries: int.tryParse(stats['lifetime_deliveries']?.toString() ?? '0') ?? 0,
        totalRatingsCount: ratingsData['total_ratings'] ?? 0,
        ratingBreakdown: breakdown,
        recentReviews: ratingsData['recent_ratings'] ?? [],
        achievements: achievementsList,
        rewardPoints: rewards['reward_points'] ?? 0,
        currentLevel: rewards['level'] ?? 1,
        levelProgress: double.tryParse(rewards['reward_progress']?.toString() ?? '0.0') ?? 0.0,
        upcomingRewards: rewards['upcoming_rewards'] ?? [],
        chartData: chartDataRaw['chart_data'] ?? [],
        totalTripsCount: chartDataRaw['metrics']?['trips'] ?? 0,
        hoursOnlineCount: double.tryParse(chartDataRaw['metrics']?['hours_online']?.toString() ?? '0.0') ?? 0.0,
        totalDistanceCount: double.tryParse(chartDataRaw['metrics']?['total_distance']?.toString() ?? '0.0') ?? 0.0,
      );
    } catch (e) {
      state = state.copyWith(status: PerformanceStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> updateChartStats(String type) async {
    state = state.copyWith(chartLoading: true, activeStatsType: type);
    try {
      final response = await _repository.getChartStatistics(type);
      if (response.data['status'] == true) {
        final data = response.data['data'] ?? {};
        state = state.copyWith(
          chartLoading: false,
          chartData: data['chart_data'] ?? [],
          totalTripsCount: data['metrics']?['trips'] ?? 0,
          hoursOnlineCount: double.tryParse(data['metrics']?['hours_online']?.toString() ?? '0.0') ?? 0.0,
          totalDistanceCount: double.tryParse(data['metrics']?['total_distance']?.toString() ?? '0.0') ?? 0.0,
        );
      }
    } catch (_) {
      state = state.copyWith(chartLoading: false);
    }
  }

  Future<bool> reportReview(int reviewId, String reason) async {
    try {
      final response = await _repository.reportReview(reviewId, reason);
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }
}

final performanceNotifierProvider = StateNotifierProvider<PerformanceNotifier, PerformanceState>((ref) {
  final repository = ref.watch(performanceRepositoryProvider);
  return PerformanceNotifier(repository);
});

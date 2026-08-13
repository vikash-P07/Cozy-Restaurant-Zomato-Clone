import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/earnings_repository.dart';

enum EarningsStatus {
  initial,
  loading,
  loaded,
  error,
}

class EarningsState {
  final EarningsStatus status;
  final String? errorMessage;

  // Dashboard Metrics
  final double todayEarnings;
  final double weeklyEarnings;
  final double monthlyEarnings;
  final double lifetimeEarnings;
  final double walletBalance;
  final double pendingSettlement;
  final int completedDeliveries;
  final double averageEarnings;

  // History & Lists
  final List<dynamic> earningsHistory;
  final List<dynamic> walletTransactions;
  final List<dynamic> settlements;
  final Map<String, dynamic>? incentives;
  final List<dynamic> withdrawalHistory;

  // Wallet
  final double totalWithdrawn;
  final double availableWithdrawal;

  EarningsState({
    required this.status,
    this.errorMessage,
    this.todayEarnings = 0.0,
    this.weeklyEarnings = 0.0,
    this.monthlyEarnings = 0.0,
    this.lifetimeEarnings = 0.0,
    this.walletBalance = 0.0,
    this.pendingSettlement = 0.0,
    this.completedDeliveries = 0,
    this.averageEarnings = 0.0,
    this.earningsHistory = const [],
    this.walletTransactions = const [],
    this.settlements = const [],
    this.incentives,
    this.withdrawalHistory = const [],
    this.totalWithdrawn = 0.0,
    this.availableWithdrawal = 0.0,
  });

  EarningsState copyWith({
    EarningsStatus? status,
    String? errorMessage,
    double? todayEarnings,
    double? weeklyEarnings,
    double? monthlyEarnings,
    double? lifetimeEarnings,
    double? walletBalance,
    double? pendingSettlement,
    int? completedDeliveries,
    double? averageEarnings,
    List<dynamic>? earningsHistory,
    List<dynamic>? walletTransactions,
    List<dynamic>? settlements,
    Map<String, dynamic>? incentives,
    List<dynamic>? withdrawalHistory,
    double? totalWithdrawn,
    double? availableWithdrawal,
  }) {
    return EarningsState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      weeklyEarnings: weeklyEarnings ?? this.weeklyEarnings,
      monthlyEarnings: monthlyEarnings ?? this.monthlyEarnings,
      lifetimeEarnings: lifetimeEarnings ?? this.lifetimeEarnings,
      walletBalance: walletBalance ?? this.walletBalance,
      pendingSettlement: pendingSettlement ?? this.pendingSettlement,
      completedDeliveries: completedDeliveries ?? this.completedDeliveries,
      averageEarnings: averageEarnings ?? this.averageEarnings,
      earningsHistory: earningsHistory ?? this.earningsHistory,
      walletTransactions: walletTransactions ?? this.walletTransactions,
      settlements: settlements ?? this.settlements,
      incentives: incentives ?? this.incentives,
      withdrawalHistory: withdrawalHistory ?? this.withdrawalHistory,
      totalWithdrawn: totalWithdrawn ?? this.totalWithdrawn,
      availableWithdrawal: availableWithdrawal ?? this.availableWithdrawal,
    );
  }
}

class EarningsNotifier extends StateNotifier<EarningsState> {
  final EarningsRepository _repository;

  EarningsNotifier(this._repository) : super(EarningsState(status: EarningsStatus.initial)) {
    loadAllData();
  }

  Future<void> loadAllData() async {
    state = state.copyWith(status: EarningsStatus.loading);
    try {
      await Future.wait([
        fetchDashboard(),
        fetchHistory(),
        fetchWallet(),
        fetchTransactions(),
        fetchSettlements(),
        fetchIncentives(),
        fetchWithdrawals(),
      ]);
      state = state.copyWith(status: EarningsStatus.loaded);
    } catch (e) {
      state = state.copyWith(
        status: EarningsStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> fetchDashboard() async {
    try {
      final response = await _repository.getEarningsDashboard();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          todayEarnings: double.tryParse(data['today_earnings'].toString()) ?? 0.0,
          weeklyEarnings: double.tryParse(data['weekly_earnings'].toString()) ?? 0.0,
          monthlyEarnings: double.tryParse(data['monthly_earnings'].toString()) ?? 0.0,
          lifetimeEarnings: double.tryParse(data['lifetime_earnings'].toString()) ?? 0.0,
          walletBalance: double.tryParse(data['wallet_balance'].toString()) ?? 0.0,
          pendingSettlement: double.tryParse(data['pending_settlement'].toString()) ?? 0.0,
          completedDeliveries: int.tryParse(data['completed_deliveries'].toString()) ?? 0,
          averageEarnings: double.tryParse(data['average_earnings'].toString()) ?? 0.0,
        );
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchHistory() async {
    try {
      final response = await _repository.getEarningsHistory();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(earningsHistory: data['items'] ?? []);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchWallet() async {
    try {
      final response = await _repository.getWallet();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          walletBalance: double.tryParse(data['wallet_balance'].toString()) ?? 0.0,
          pendingSettlement: double.tryParse(data['pending_settlement'].toString()) ?? 0.0,
          totalWithdrawn: double.tryParse(data['total_withdrawn'].toString()) ?? 0.0,
          availableWithdrawal: double.tryParse(data['available_withdrawal'].toString()) ?? 0.0,
        );
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchTransactions() async {
    try {
      final response = await _repository.getWalletTransactions();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(walletTransactions: data['items'] ?? []);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchSettlements() async {
    try {
      final response = await _repository.getSettlements();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(settlements: data['settlements'] ?? []);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchIncentives() async {
    try {
      final response = await _repository.getIncentives();
      if (response.data['status'] == true) {
        state = state.copyWith(incentives: response.data['data']);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchWithdrawals() async {
    try {
      final response = await _repository.getWithdrawalHistory();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(withdrawalHistory: data['items'] ?? []);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<bool> withdraw(double amount) async {
    try {
      final response = await _repository.withdrawFunds(amount);
      if (response.data['status'] == true) {
        await loadAllData();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

final earningsNotifierProvider = StateNotifierProvider<EarningsNotifier, EarningsState>((ref) {
  final repository = ref.watch(earningsRepositoryProvider);
  return EarningsNotifier(repository);
});

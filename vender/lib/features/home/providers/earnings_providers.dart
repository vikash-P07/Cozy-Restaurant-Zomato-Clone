import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/earnings_models.dart';
import '../data/repositories/earnings_repository.dart';

class EarningsState {
  final EarningsDashboardModel? dashboard;
  final List<SettlementModel> settlements;
  final List<EarningsTransactionModel> transactions;
  final CommissionModel? commission;
  final bool isLoading;
  final String? errorMessage;

  EarningsState({
    this.dashboard,
    required this.settlements,
    required this.transactions,
    this.commission,
    required this.isLoading,
    this.errorMessage,
  });

  EarningsState.initial()
      : dashboard = null,
        settlements = const [],
        transactions = const [],
        commission = null,
        isLoading = true,
        errorMessage = null;

  EarningsState copyWith({
    EarningsDashboardModel? dashboard,
    List<SettlementModel>? settlements,
    List<EarningsTransactionModel>? transactions,
    CommissionModel? commission,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EarningsState(
      dashboard: dashboard ?? this.dashboard,
      settlements: settlements ?? this.settlements,
      transactions: transactions ?? this.transactions,
      commission: commission ?? this.commission,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class EarningsNotifier extends StateNotifier<EarningsState> {
  final EarningsRepository _repository;

  EarningsNotifier(this._repository) : super(EarningsState.initial()) {
    loadEarningsData();
  }

  Future<void> loadEarningsData() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final dashboard = await _repository.getEarningsDashboard();
      final settlements = await _repository.getSettlements();
      final transactions = await _repository.getTransactions();
      final commission = await _repository.getCommissionSettings();

      state = EarningsState(
        dashboard: dashboard,
        settlements: settlements,
        transactions: transactions,
        commission: commission,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load earnings data. Tap Retry.',
      );
    }
  }

  Future<void> refreshDashboard() async {
    try {
      final dashboard = await _repository.getEarningsDashboard();
      state = state.copyWith(dashboard: dashboard);
    } catch (_) {}
  }

  Future<String> transferToBank(double amount) async {
    try {
      final message = await _repository.transferToBank(amount);
      await loadEarningsData(); // refresh calculations
      return message;
    } catch (e) {
      rethrow;
    }
  }
}

final earningsStateProvider = StateNotifierProvider<EarningsNotifier, EarningsState>((ref) {
  final repo = ref.watch(earningsRepositoryProvider);
  return EarningsNotifier(repo);
});

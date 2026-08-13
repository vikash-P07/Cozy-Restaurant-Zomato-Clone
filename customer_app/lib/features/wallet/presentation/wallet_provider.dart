import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../data/wallet_models.dart';
import '../data/wallet_repository.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return WalletRepository(dioClient);
});

class WalletState {
  final WalletSummaryModel? summary;
  final List<TransactionRecordModel> transactions;
  final bool isLoading;
  final String searchQuery;
  final String selectedFilter;

  WalletState({
    this.summary,
    this.transactions = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.selectedFilter = 'All',
  });

  WalletState copyWith({
    WalletSummaryModel? summary,
    List<TransactionRecordModel>? transactions,
    bool? isLoading,
    String? searchQuery,
    String? selectedFilter,
  }) {
    return WalletState(
      summary: summary ?? this.summary,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  final WalletRepository _repository;
  final Ref _ref;

  WalletNotifier(this._repository, this._ref) : super(WalletState()) {
    loadWalletSummary();
  }

  Future<void> loadWalletSummary() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = _ref.read(authProvider).user;
      final userId = user?.id ?? 1;

      final summary = await _repository.getWalletSummary(userId);
      final list = await _repository.getTransactions();

      state = state.copyWith(
        summary: summary,
        transactions: list,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void updateFilter(String filter) {
    state = state.copyWith(selectedFilter: filter);
  }

  void updateSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> depositMoney(double amount) async {
    state = state.copyWith(isLoading: true);
    await _repository.addMoney(amount);
    // Reload balance
    await loadWalletSummary();
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, WalletState>((ref) {
  final repo = ref.read(walletRepositoryProvider);
  return WalletNotifier(repo, ref);
});

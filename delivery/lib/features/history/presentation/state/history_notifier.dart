import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/history_repository.dart';

enum HistoryStatus {
  initial,
  loading,
  loaded,
  error,
}

class HistoryState {
  final HistoryStatus status;
  final String? errorMessage;

  final List<dynamic> deliveries;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final double dailyEarningsTotal;
  final int deliveriesCount;

  // Active filters
  final String activeDateFilter; // 'today', 'yesterday', 'last_7_days', 'last_30_days', 'custom'
  final String? startDate;
  final String? endDate;
  final String? activeStatusFilter; // 'Completed', 'Cancelled', 'Failed'
  final String searchQuery;

  // Selected delivery details
  final dynamic selectedDelivery;
  final bool detailsLoading;

  HistoryState({
    required this.status,
    this.errorMessage,
    this.deliveries = const [],
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.dailyEarningsTotal = 0.0,
    this.deliveriesCount = 0,
    this.activeDateFilter = 'today',
    this.startDate,
    this.endDate,
    this.activeStatusFilter,
    this.searchQuery = '',
    this.selectedDelivery,
    this.detailsLoading = false,
  });

  HistoryState copyWith({
    HistoryStatus? status,
    String? errorMessage,
    List<dynamic>? deliveries,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    double? dailyEarningsTotal,
    int? deliveriesCount,
    String? activeDateFilter,
    String? startDate,
    String? endDate,
    String? activeStatusFilter,
    String? searchQuery,
    dynamic selectedDelivery,
    bool? detailsLoading,
  }) {
    return HistoryState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      deliveries: deliveries ?? this.deliveries,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      dailyEarningsTotal: dailyEarningsTotal ?? this.dailyEarningsTotal,
      deliveriesCount: deliveriesCount ?? this.deliveriesCount,
      activeDateFilter: activeDateFilter ?? this.activeDateFilter,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      activeStatusFilter: activeStatusFilter ?? this.activeStatusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedDelivery: selectedDelivery ?? this.selectedDelivery,
      detailsLoading: detailsLoading ?? this.detailsLoading,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  final HistoryRepository _repository;

  HistoryNotifier(this._repository) : super(HistoryState(status: HistoryStatus.initial)) {
    loadFirstPage();
  }

  Future<void> loadFirstPage() async {
    state = state.copyWith(status: HistoryStatus.loading, currentPage: 1, deliveries: []);
    try {
      final response = await _repository.getDeliveryHistory(
        page: 1,
        filter: state.activeDateFilter,
        startDate: state.startDate,
        endDate: state.endDate,
        status: state.activeStatusFilter,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      if (response.data['status'] == true) {
        final resData = response.data['data'];
        final list = resData['deliveries'] as List<dynamic>;
        final curPage = resData['current_page'] as int;
        final lastPage = resData['last_page'] as int;

        state = state.copyWith(
          status: HistoryStatus.loaded,
          deliveries: list,
          currentPage: curPage,
          hasMore: curPage < lastPage,
          dailyEarningsTotal: double.tryParse(resData['daily_earnings_total'].toString()) ?? 0.0,
          deliveriesCount: resData['deliveries_count'] as int,
        );
      }
    } catch (e) {
      state = state.copyWith(status: HistoryStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (!state.hasMore || state.status == HistoryStatus.loading || state.isLoadingMore) return;

    final nextPage = state.currentPage + 1;
    state = state.copyWith(isLoadingMore: true);
    try {
      final response = await _repository.getDeliveryHistory(
        page: nextPage,
        filter: state.activeDateFilter,
        startDate: state.startDate,
        endDate: state.endDate,
        status: state.activeStatusFilter,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      if (response.data['status'] == true) {
        final resData = response.data['data'];
        final newItems = resData['deliveries'] as List<dynamic>;
        final curPage = resData['current_page'] as int;
        final lastPage = resData['last_page'] as int;

        // Deduplicate by order ID to prevent duplicate records from rapid scroll
        final existingIds = state.deliveries
            .map((d) => d['id'])
            .toSet();
        final uniqueNew = newItems
            .where((d) => !existingIds.contains(d['id']))
            .toList();

        state = state.copyWith(
          deliveries: [...state.deliveries, ...uniqueNew],
          currentPage: curPage,
          hasMore: curPage < lastPage,
          isLoadingMore: false,
        );
      } else {
        state = state.copyWith(isLoadingMore: false);
      }
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void updateDateFilter(String filter, {String? start, String? end}) {
    state = state.copyWith(activeDateFilter: filter, startDate: start, endDate: end);
    loadFirstPage();
  }

  void updateStatusFilter(String? status) {
    state = state.copyWith(activeStatusFilter: status);
    loadFirstPage();
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadFirstPage();
  }

  Future<void> loadDeliveryDetails(int id) async {
    state = state.copyWith(detailsLoading: true, selectedDelivery: null);
    try {
      final response = await _repository.getDeliveryDetails(id);
      if (response.data['status'] == true) {
        state = state.copyWith(
          detailsLoading: false,
          selectedDelivery: response.data['data'],
        );
      }
    } catch (e) {
      state = state.copyWith(detailsLoading: false);
    }
  }
}

final historyNotifierProvider = StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  final repository = ref.watch(historyRepositoryProvider);
  return HistoryNotifier(repository);
});

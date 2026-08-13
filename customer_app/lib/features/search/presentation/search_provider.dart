import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../data/search_models.dart';
import '../data/search_repository.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return SearchRepository(dioClient);
});

class SearchModuleState {
  final String query;
  final bool isLoading;
  final SearchResultModel? results;
  final List<TrendingSearchModel> trending;
  final List<RecentSearchModel> recent;
  final String? errorMessage;
  final String activeFilter; // 'All', 'Veg', 'Non Veg', 'Open Now', 'Top Rated'
  final String sortBy; // 'default', 'price_asc', 'price_desc'

  SearchModuleState({
    this.query = '',
    this.isLoading = false,
    this.results,
    this.trending = const [],
    this.recent = const [],
    this.errorMessage,
    this.activeFilter = 'All',
    this.sortBy = 'default',
  });

  SearchModuleState copyWith({
    String? query,
    bool? isLoading,
    SearchResultModel? results,
    List<TrendingSearchModel>? trending,
    List<RecentSearchModel>? recent,
    String? errorMessage,
    String? activeFilter,
    String? sortBy,
  }) {
    return SearchModuleState(
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      trending: trending ?? this.trending,
      recent: recent ?? this.recent,
      errorMessage: errorMessage,
      activeFilter: activeFilter ?? this.activeFilter,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class SearchModuleNotifier extends StateNotifier<SearchModuleState> {
  final SearchRepository _repository;
  Timer? _debounce;

  SearchModuleNotifier(this._repository) : super(SearchModuleState()) {
    initSearch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> initSearch() async {
    try {
      final trending = await _repository.getTrending();
      final recent = await _repository.getRecentSearches();
      state = state.copyWith(trending: trending, recent: recent);
    } catch (_) {}
  }

  void onQueryChanged(String query) {
    state = state.copyWith(query: query);

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      performSearch(query);
    });
  }

  Future<void> performSearch(String query) async {
    if (query.isEmpty) {
      state = state.copyWith(results: null, isLoading: false);
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final params = <String, dynamic>{};
      if (state.activeFilter == 'Veg') params['veg'] = 1;
      if (state.activeFilter == 'Non Veg') params['non_veg'] = 1;
      if (state.activeFilter == 'Open Now') params['open_now'] = 1;
      if (state.activeFilter == 'Top Rated') params['rating'] = 4.0;

      if (state.sortBy == 'price_asc') params['sort'] = 'price_asc';
      if (state.sortBy == 'price_desc') params['sort'] = 'price_desc';

      final results = await _repository.getSearchData(query, params: params);

      // Save to recent search lists dynamically
      if (!state.recent.any((r) => r.keyword.toLowerCase() == query.toLowerCase())) {
        await _repository.addRecentSearch(query);
        final updatedRecent = await _repository.getRecentSearches();
        state = state.copyWith(results: results, isLoading: false, recent: updatedRecent);
      } else {
        state = state.copyWith(results: results, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void applyFilter(String filter) {
    state = state.copyWith(activeFilter: filter);
    performSearch(state.query);
  }

  void applySort(String sortBy) {
    state = state.copyWith(sortBy: sortBy);
    performSearch(state.query);
  }

  Future<void> deleteRecent(int id) async {
    try {
      await _repository.deleteRecentSearch(id);
      final recent = await _repository.getRecentSearches();
      state = state.copyWith(recent: recent);
    } catch (_) {}
  }

  Future<void> clearAllRecent() async {
    try {
      await _repository.clearRecentSearches();
      state = state.copyWith(recent: []);
    } catch (_) {}
  }
}

final searchModuleProvider = StateNotifierProvider<SearchModuleNotifier, SearchModuleState>((ref) {
  final repo = ref.read(searchRepositoryProvider);
  return SearchModuleNotifier(repo);
});

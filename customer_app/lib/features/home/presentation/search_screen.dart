import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../restaurants/data/food_model.dart';
import '../data/restaurant_model.dart';
import '../data/restaurant_repository.dart';
import 'home_provider.dart';

class SearchState {
  final List<RestaurantModel> matchedRestaurants;
  final List<FoodModel> matchedFoods;
  final List<String> recentSearches;
  final List<String> suggestions;
  final bool isLoading;
  final String activeFilter; // 'All', 'Restaurants', 'Foods'
  final String query;

  SearchState({
    this.matchedRestaurants = const [],
    this.matchedFoods = const [],
    this.recentSearches = const ['Biryani', 'Burger', 'Pizza'],
    this.suggestions = const [],
    this.isLoading = false,
    this.activeFilter = 'All',
    this.query = '',
  });

  SearchState copyWith({
    List<RestaurantModel>? matchedRestaurants,
    List<FoodModel>? matchedFoods,
    List<String>? recentSearches,
    List<String>? suggestions,
    bool? isLoading,
    String? activeFilter,
    String? query,
  }) {
    return SearchState(
      matchedRestaurants: matchedRestaurants ?? this.matchedRestaurants,
      matchedFoods: matchedFoods ?? this.matchedFoods,
      recentSearches: recentSearches ?? this.recentSearches,
      suggestions: suggestions ?? this.suggestions,
      isLoading: isLoading ?? this.isLoading,
      activeFilter: activeFilter ?? this.activeFilter,
      query: query ?? this.query,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final RestaurantRepository _repository;
  Timer? _debounce;

  SearchNotifier(this._repository) : super(SearchState());

  void setFilter(String filter) {
    state = state.copyWith(activeFilter: filter);
    if (state.query.isNotEmpty) {
      search(state.query);
    }
  }

  void onQueryChanged(String query) {
    state = state.copyWith(query: query);
    if (query.isEmpty) {
      state = state.copyWith(suggestions: [], matchedRestaurants: [], matchedFoods: []);
      return;
    }

    // Populate suggestions
    final list = ['Burger', 'Pizza Margherita', 'Chicken Biryani', 'Hakka Noodles', 'Garlic Bread'];
    final matchedSuggestions = list.where((item) => item.toLowerCase().contains(query.toLowerCase())).toList();
    state = state.copyWith(suggestions: matchedSuggestions);

    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      search(query);
    });
  }

  Future<void> search(String query) async {
    if (query.isEmpty) return;
    state = state.copyWith(isLoading: true, query: query);

    // Save to recents if not already there
    if (!state.recentSearches.contains(query)) {
      state = state.copyWith(
        recentSearches: [query, ...state.recentSearches.take(4)],
      );
    }

    try {
      await _repository.searchAll(query, filter: state.activeFilter);
      
      // Filter mockup data locally for exact matches
      final allRestaurants = await _repository.getRestaurants();
      final allFoods = await _repository.getTrendingFoods();

      final resList = allRestaurants.where((r) {
        return r.name.toLowerCase().contains(query.toLowerCase()) ||
            r.cuisine.toLowerCase().contains(query.toLowerCase());
      }).toList();

      final foodList = allFoods.where((f) {
        return f.name.toLowerCase().contains(query.toLowerCase()) ||
            f.description.toLowerCase().contains(query.toLowerCase());
      }).toList();

      state = state.copyWith(
        matchedRestaurants: resList,
        matchedFoods: foodList,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void clearSearch() {
    state = state.copyWith(query: '', suggestions: [], matchedRestaurants: [], matchedFoods: []);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final repo = ref.read(restaurantRepositoryProvider);
  return SearchNotifier(repo);
});

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchState = ref.watch(searchProvider);
    final searchNotifier = ref.read(searchProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: TextField(
            autofocus: true,
            onChanged: searchNotifier.onQueryChanged,
            controller: TextEditingController(text: searchState.query)..selection = TextSelection.collapsed(offset: searchState.query.length),
            decoration: InputDecoration(
              hintText: 'Search restaurants, dishes...',
              prefixIcon: const Icon(LucideIcons.search, size: 20),
              suffixIcon: searchState.query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(LucideIcons.x, size: 18),
                      onPressed: searchNotifier.clearSearch,
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filters/Toggles
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(context, ref, 'All', searchState.activeFilter == 'All'),
                const SizedBox(width: 8),
                _buildFilterChip(context, ref, 'Restaurants', searchState.activeFilter == 'Restaurants'),
                const SizedBox(width: 8),
                _buildFilterChip(context, ref, 'Foods', searchState.activeFilter == 'Foods'),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: searchState.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : searchState.query.isEmpty
                    ? _buildRecentAndPopular(context, searchState, searchNotifier)
                    : _buildSearchResults(context, searchState),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, WidgetRef ref, String label, bool isSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          ref.read(searchProvider.notifier).setFilter(label);
        }
      },
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : (Theme.of(context).brightness == Brightness.light ? Colors.grey.shade700 : Colors.grey.shade300),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildRecentAndPopular(BuildContext context, SearchState state, SearchNotifier notifier) {
    final popular = ['Pizza', 'Burger', 'Pasta', 'Biryani', 'Thali', 'Ice Cream'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.recentSearches.isNotEmpty) ...[
            const Row(
              children: [
                Icon(LucideIcons.history, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text('Recent Searches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: state.recentSearches.map((s) {
                return ActionChip(
                  label: Text(s),
                  onPressed: () => notifier.search(s),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
          const Row(
            children: [
               Icon(LucideIcons.trending_up, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Text('Popular Searches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: popular.map((s) {
              return ActionChip(
                label: Text(s),
                onPressed: () => notifier.search(s),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchState state) {
    final showRes = state.activeFilter == 'All' || state.activeFilter == 'Restaurants';
    final showFood = state.activeFilter == 'All' || state.activeFilter == 'Foods';

    final resCount = showRes ? state.matchedRestaurants.length : 0;
    final foodCount = showFood ? state.matchedFoods.length : 0;

    if (resCount == 0 && foodCount == 0) {
      return const Center(
        child: Text('No results found. Try search suggestions.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        if (showRes && state.matchedRestaurants.isNotEmpty) ...[
          const Text('Restaurants', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          ...state.matchedRestaurants.map((res) {
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: res.logo,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  placeholder: (c, url) => Container(color: Colors.grey.shade100, child: const CircularProgressIndicator(color: AppColors.primary)),
                  errorWidget: (c, url, error) => const Icon(Icons.restaurant),
                ),
              ),
              title: Text(res.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${res.cuisine} • ${res.rating}★'),
              trailing: const Icon(LucideIcons.chevron_right, size: 16),
              onTap: () => context.push('/restaurant/${res.id}/${res.name}'),
            );
          }),
          const SizedBox(height: 20),
        ],
        if (showFood && state.matchedFoods.isNotEmpty) ...[
          const Text('Dishes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          ...state.matchedFoods.map((food) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: food.image,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    placeholder: (c, url) => Container(color: Colors.grey.shade100, child: const CircularProgressIndicator(color: AppColors.primary)),
                    errorWidget: (c, url, error) => const Icon(Icons.fastfood),
                  ),
                ),
                title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  food.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                trailing: Text(
                  '₹${food.price.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                onTap: () => context.push('/restaurant/${food.restaurantId}/Food%20Spot'),
              ),
            );
          }),
        ]
      ],
    );
  }
}

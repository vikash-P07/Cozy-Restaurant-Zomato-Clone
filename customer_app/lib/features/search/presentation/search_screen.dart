import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/data/restaurant_model.dart';
import 'search_provider.dart';
import 'filter_bottom_sheet.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchState = ref.watch(searchModuleProvider);
    final notifier = ref.read(searchModuleProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.surfaceDark 
                : Colors.white,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade900 
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.grey.shade800 
                      : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.search, size: 20, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: notifier.onQueryChanged,
                      decoration: const InputDecoration(
                        hintText: 'Search restaurants, foods, cuisines...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  if (searchState.query.isNotEmpty)
                    IconButton(
                      icon: const Icon(LucideIcons.x, size: 16),
                      onPressed: () => notifier.onQueryChanged(''),
                    ),
                  const Icon(LucideIcons.mic, size: 20, color: AppColors.primary),
                ],
              ),
            ),
          ),
          // Filter Chips Row
          _buildFilterRow(context, ref, searchState, notifier),
          const Divider(height: 1),

          Expanded(
            child: searchState.isLoading
                ? _buildShimmerLoader()
                : searchState.query.isEmpty
                    ? _buildSearchSuggestions(context, searchState, notifier)
                    : _buildSearchResults(context, searchState),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(BuildContext context, WidgetRef ref, SearchModuleState state, SearchModuleNotifier notifier) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          IconButton(
            icon: const Icon(LucideIcons.sliders_horizontal, size: 16, color: AppColors.primary),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => const FilterBottomSheet(),
              );
            },
          ),
          _buildFilterChip(notifier, 'All', state.activeFilter == 'All'),
          const SizedBox(width: 8),
          _buildFilterChip(notifier, 'Veg', state.activeFilter == 'Veg'),
          const SizedBox(width: 8),
          _buildFilterChip(notifier, 'Non Veg', state.activeFilter == 'Non Veg'),
          const SizedBox(width: 8),
          _buildFilterChip(notifier, 'Open Now', state.activeFilter == 'Open Now'),
          const SizedBox(width: 8),
          _buildFilterChip(notifier, 'Top Rated', state.activeFilter == 'Top Rated'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(SearchModuleNotifier notifier, String label, bool isSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) notifier.applyFilter(label);
      },
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.grey,
        fontSize: 12,
      ),
    );
  }

  Widget _buildSearchSuggestions(BuildContext context, SearchModuleState state, SearchModuleNotifier notifier) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // 1. Recent Searches
        if (state.recent.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Searches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              TextButton(
                onPressed: notifier.clearAllRecent,
                child: const Text('Clear All', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: state.recent.map((recent) {
              return InputChip(
                label: Text(recent.keyword),
                deleteIcon: const Icon(Icons.close, size: 14),
                onDeleted: () => notifier.deleteRecent(recent.id),
                onPressed: () => notifier.onQueryChanged(recent.keyword),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],

        // 2. Trending Searches
        if (state.trending.isNotEmpty) ...[
          const Text('Trending Searches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          ...state.trending.map((trending) {
            return ListTile(
              leading: const Icon(LucideIcons.trending_up, size: 16, color: AppColors.primary),
              title: Text(trending.keyword, style: const TextStyle(fontSize: 13)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
              onTap: () => notifier.onQueryChanged(trending.keyword),
            );
          }),
          const SizedBox(height: 24),
        ],

        // 3. Popular Categories
        const Text('Popular Categories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildCategoryItem('Pizza', 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=150', notifier),
              _buildCategoryItem('Burger', 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=150', notifier),
              _buildCategoryItem('Biryani', 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=150', notifier),
              _buildCategoryItem('Desserts', 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=150', notifier),
              _buildCategoryItem('Coffee', 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=150', notifier),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(String name, String imageUrl, SearchModuleNotifier notifier) {
    return GestureDetector(
      onTap: () => notifier.onQueryChanged(name),
      child: Container(
        width: 70,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                placeholder: (c, url) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.primary),
                ),
                errorWidget: (c, url, err) => const Icon(LucideIcons.soup, size: 20, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 6),
            Text(name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchModuleState state) {
    final results = state.results;
    if (results == null || (results.restaurants.isEmpty && results.foods.isEmpty)) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.search_code, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No Results Found', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('Try searching for something else like "burger" or "pizza"', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        if (results.restaurants.isNotEmpty) ...[
          const Text('Restaurants', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          ...results.restaurants.map((res) => _buildRestaurantCard(context, res)),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildRestaurantCard(BuildContext context, RestaurantModel res) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: res.logo,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            placeholder: (c, url) => Container(color: Colors.grey.shade100, child: const CircularProgressIndicator(color: AppColors.primary)),
            errorWidget: (c, url, error) => const Icon(Icons.restaurant),
          ),
        ),
        title: Text(res.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('${res.cuisine} • ${res.distance} km', style: const TextStyle(fontSize: 11, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(4)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${res.rating}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              const SizedBox(width: 2),
              const Icon(Icons.star, color: Colors.white, size: 10),
            ],
          ),
        ),
        onTap: () => context.push('/restaurant/${res.id}', extra: res.name),
      ),
    );
  }

  Widget _buildShimmerLoader() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Colors.grey.shade200, radius: 24),
            title: Container(height: 12, color: Colors.grey.shade200, width: 100),
            subtitle: Container(height: 8, color: Colors.grey.shade200, width: 200),
          ),
        );
      },
    );
  }
}

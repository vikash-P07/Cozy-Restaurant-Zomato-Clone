import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/presentation/cart_provider.dart';
import 'favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  void _showAddCollectionDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Collection'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Collection Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description (Optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                ref.read(favoritesProvider.notifier).addCollection(
                      nameController.text.trim(),
                      descController.text.trim(),
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(favoritesProvider);
    final notifier = ref.read(favoritesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: Column(
        children: [
          // 1. Search Box
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: notifier.updateSearch,
              decoration: const InputDecoration(
                hintText: 'Search favorites...',
                prefixIcon: Icon(LucideIcons.search, size: 18),
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),

          // 2. Tab selection row
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['Restaurants', 'Foods', 'Collections'].map((tab) {
                final isSelected = state.selectedTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(tab),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) notifier.selectTab(tab);
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // 3. Conditional lists rendering
          Expanded(child: _buildListContent(context, state, notifier, ref)),
        ],
      ),
      floatingActionButton: state.selectedTab == 'Collections'
          ? FloatingActionButton(
              onPressed: () => _showAddCollectionDialog(context, ref),
              backgroundColor: AppColors.primary,
              child: const Icon(LucideIcons.plus, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildListContent(BuildContext context, FavoritesState state, FavoritesNotifier notifier, WidgetRef ref) {
    if (state.selectedTab == 'Restaurants') {
      final list = state.restaurants.where((r) => r.name.toLowerCase().contains(state.searchQuery.toLowerCase())).toList();
      if (list.isEmpty) return _buildEmptyState('No favorite restaurants yet');
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final r = list[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              onTap: () => context.push('/restaurant/${r.id}/${r.name}'),
              leading: Text(r.coverImage, style: const TextStyle(fontSize: 28)),
              title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('${r.cuisine} • ${r.distance} km', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              trailing: IconButton(
                icon: const Icon(Icons.favorite, color: AppColors.primary),
                onPressed: () => notifier.removeRestaurant(r.id),
              ),
            ),
          );
        },
      );
    } else if (state.selectedTab == 'Foods') {
      final list = state.foods.where((f) => f.name.toLowerCase().contains(state.searchQuery.toLowerCase())).toList();
      if (list.isEmpty) return _buildEmptyState('No favorite dishes yet');
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final f = list[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: Text(f.image, style: const TextStyle(fontSize: 28)),
              title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Row(
                children: [
                  Text('₹${f.price.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                  if (f.discountPrice != null) ...[
                    const SizedBox(width: 6),
                    Text('₹${f.discountPrice!.toStringAsFixed(0)}', style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 11)),
                  ]
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.shopping_cart, color: AppColors.primary, size: 20),
                    onPressed: () {
                      ref.read(cartProvider.notifier).addToCart(f);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${f.name} added to cart!')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.favorite, color: AppColors.primary, size: 20),
                    onPressed: () => notifier.removeFood(f.id),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      final list = state.collections.where((c) => c.name.toLowerCase().contains(state.searchQuery.toLowerCase())).toList();
      if (list.isEmpty) return _buildEmptyState('No collections created yet');
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.2),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final c = list[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.folder_heart, color: AppColors.primary, size: 24),
                  const SizedBox(height: 8),
                  Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('${c.itemCount} items • ${c.isPrivate ? 'Private' : 'Public'}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.heart_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import 'search_provider.dart';

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchState = ref.watch(searchModuleProvider);
    final notifier = ref.read(searchModuleProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sort & Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('SORT BY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(
              searchState.sortBy == 'default' ? Icons.radio_button_checked : Icons.radio_button_off,
              color: searchState.sortBy == 'default' ? AppColors.primary : Colors.grey,
            ),
            title: const Text('Relevance'),
            onTap: () {
              notifier.applySort('default');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(
              searchState.sortBy == 'price_asc' ? Icons.radio_button_checked : Icons.radio_button_off,
              color: searchState.sortBy == 'price_asc' ? AppColors.primary : Colors.grey,
            ),
            title: const Text('Price: Low to High'),
            onTap: () {
              notifier.applySort('price_asc');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(
              searchState.sortBy == 'price_desc' ? Icons.radio_button_checked : Icons.radio_button_off,
              color: searchState.sortBy == 'price_desc' ? AppColors.primary : Colors.grey,
            ),
            title: const Text('Price: High to Low'),
            onTap: () {
              notifier.applySort('price_desc');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/config/constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../common/widgets/empty_state_widget.dart';
import '../data/models/menu_models.dart';
import '../providers/menu_providers.dart';
import 'add_food_screen.dart';

class MenuDashboardScreen extends ConsumerStatefulWidget {
  const MenuDashboardScreen({super.key});

  @override
  ConsumerState<MenuDashboardScreen> createState() => _MenuDashboardScreenState();
}

class _MenuDashboardScreenState extends ConsumerState<MenuDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuListProvider);
    final activeCategoryId = ref.watch(activeMenuCategoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        title: const Text(
          'Menu Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.folder_plus, color: Colors.white),
            onPressed: () => _showCategoryDialog(context),
            tooltip: 'Add Category',
          ),
          IconButton(
            icon: const Icon(LucideIcons.refresh_cw, color: Colors.white),
            onPressed: () => ref.read(menuListProvider.notifier).loadMenu(),
            tooltip: 'Refresh Menu',
          ),
        ],
      ),
      body: menuState.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : menuState.categories.isEmpty
              ? _buildEmptyState(context)
              : Column(
                  children: [
                    // Search Bar
                    _buildSearchBar(isDark),
                    
                    // Categories horizontal bar
                    _buildCategoryTabs(menuState.categories, activeCategoryId, isDark),
                    
                    // Foods list
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => ref.read(menuListProvider.notifier).loadMenu(),
                        child: _buildFilteredFoodList(
                          menuState.categories,
                          activeCategoryId,
                          isDark,
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddFoodScreen(),
            ),
          );
        },
        child: const Icon(LucideIcons.plus, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: EmptyStateWidget(
        title: 'Your Menu is Empty',
        description: 'Create categories and add dishes to start receiving orders.',
        icon: LucideIcons.chef_hat,
        actionText: 'Add Category',
        onActionPressed: () => _showCategoryDialog(context),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            icon: Icon(LucideIcons.search, color: Colors.grey, size: 20),
            hintText: 'Search dishes...',
            border: InputBorder.none,
          ),
          onChanged: (val) {
            setState(() {
              _searchQuery = val.trim().toLowerCase();
            });
          },
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(List<FoodCategoryModel> categories, int? activeId, bool isDark) {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            final isAllSelected = activeId == null;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: const Text('All Dishes'),
                selected: isAllSelected,
                selectedColor: AppColors.primary,
                backgroundColor: isDark ? Colors.white10 : Colors.white,
                labelStyle: TextStyle(
                  color: isAllSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (val) {
                  ref.read(activeMenuCategoryProvider.notifier).state = null;
                },
              ),
            );
          }

          final cat = categories[index - 1];
          final isSelected = activeId == cat.id;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onLongPress: () => _showCategoryOptions(context, cat),
              child: ChoiceChip(
                label: Text(cat.name),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: isDark ? Colors.white10 : Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (val) {
                  ref.read(activeMenuCategoryProvider.notifier).state = val ? cat.id : null;
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilteredFoodList(List<FoodCategoryModel> categories, int? activeId, bool isDark) {
    List<FoodCategoryModel> filteredCategories = categories;

    if (activeId != null) {
      filteredCategories = categories.where((c) => c.id == activeId).toList();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredCategories.length,
      itemBuilder: (context, catIndex) {
        final cat = filteredCategories[catIndex];
        
        final foods = cat.foods.where((f) {
          if (_searchQuery.isEmpty) return true;
          return f.name.toLowerCase().contains(_searchQuery);
        }).toList();

        if (foods.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${cat.name.toUpperCase()} (${foods.length})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.pencil, size: 16),
                    onPressed: () => _showCategoryDialog(context, category: cat),
                  ),
                ],
              ),
            ),
            ...foods.map((food) => _buildFoodCard(food, isDark)),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildFoodCard(FoodItemModel food, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Food Image or default placeholder
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isDark ? Colors.white10 : Colors.grey[100],
                ),
                child: food.image != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: AppConstants.resolveImageUrl(food.image),
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                          errorWidget: (context, url, error) => const Icon(LucideIcons.image, color: Colors.grey),
                        ),
                      )
                    : const Icon(LucideIcons.chef_hat, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              
              // Item Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lens,
                          size: 12,
                          color: food.isVeg ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            food.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (food.description != null && food.description!.isNotEmpty)
                      Text(
                        food.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '₹${food.price}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14),
                        ),
                        if (food.discountPrice > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            '₹${food.discountPrice}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              
              // Status & Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Switch(
                    value: food.isAvailable,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) {
                      ref.read(menuListProvider.notifier).toggleAvailability('food', food.id, val);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.pencil, size: 18),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddFoodScreen(food: food),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.trash_2, size: 18, color: AppColors.error),
                        onPressed: () => _confirmDeleteFood(food.id),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCategoryDialog(BuildContext context, {FoodCategoryModel? category}) {
    final nameController = TextEditingController(text: category?.name);
    final descController = TextEditingController(text: category?.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(category == null ? 'Create Category' : 'Edit Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Category Name'),
              ),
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
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () async {
                final name = nameController.text.trim();
                final desc = descController.text.trim();
                if (name.isEmpty) return;

                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  if (category == null) {
                    await ref.read(menuListProvider.notifier).addCategory(name, desc.isEmpty ? null : desc);
                  } else {
                    await ref.read(menuListProvider.notifier).updateCategory(category.id, name, desc.isEmpty ? null : desc);
                  }
                  navigator.pop();
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
                  );
                }
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showCategoryOptions(BuildContext context, FoodCategoryModel category) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(LucideIcons.pencil),
                title: const Text('Edit Category'),
                onTap: () {
                  Navigator.pop(context);
                  _showCategoryDialog(context, category: category);
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.trash_2, color: AppColors.error),
                title: const Text('Delete Category', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteCategory(category.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteCategory(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Category?'),
          content: const Text('This will delete all dishes inside this category. This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                await ref.read(menuListProvider.notifier).deleteCategory(id);
                navigator.pop();
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteFood(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Food Item?'),
          content: const Text('This dish will be removed from your restaurant menu. This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                await ref.read(menuListProvider.notifier).deleteFoodItem(id);
                navigator.pop();
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );
  }
}

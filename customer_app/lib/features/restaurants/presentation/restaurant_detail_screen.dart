import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/presentation/cart_provider.dart';
import '../data/food_model.dart';
import '../data/restaurant_models.dart';
import 'menu_provider.dart';
import 'gallery_viewer.dart';

class RestaurantDetailScreen extends ConsumerStatefulWidget {
  final int restaurantId;
  final String restaurantName;

  const RestaurantDetailScreen({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  ConsumerState<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends ConsumerState<RestaurantDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuProvider(widget.restaurantId));
    final menuNotifier = ref.read(menuProvider(widget.restaurantId).notifier);
    final cartState = ref.watch(cartProvider);

    final details = menuState.restaurantDetails;

    if (menuState.isLoading && details == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (details == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.restaurantName)),
        body: Center(child: Text(menuState.errorMessage ?? 'Restaurant not found')),
      );
    }

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // 1. Image Header Sliver
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              actions: [
                IconButton(
                  icon: const Icon(LucideIcons.share_2, color: Colors.white),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Restaurant link copied to clipboard!')),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(
                    details.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: details.isFavorite ? AppColors.primary : Colors.white,
                  ),
                  onPressed: menuNotifier.toggleFavoriteRestaurant,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                     CachedNetworkImage(
                       imageUrl: details.coverImage ?? '',
                       fit: BoxFit.cover,
                       placeholder: (c, url) => Container(color: Colors.grey.shade100, child: const Center(child: CircularProgressIndicator(color: AppColors.primary))),
                       errorWidget: (c, url, error) => Container(color: Colors.grey.shade300),
                     ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black54, Colors.transparent, Colors.black54],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Core Stats Details Card
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundImage: NetworkImage(details.logo),
                          backgroundColor: Colors.transparent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                details.name,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(details.cuisine, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Text('${details.rating}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 4),
                              const Icon(Icons.star, color: Colors.white, size: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(details.description, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    const SizedBox(height: 12),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(LucideIcons.clock, '${details.deliveryTime} mins', 'Delivery'),
                        _buildStatItem(LucideIcons.navigation, '${details.distance} km', 'Distance'),
                        _buildStatItem(LucideIcons.indian_rupee, '₹${details.averageCost.toStringAsFixed(0)}', 'Cost for two'),
                      ],
                    ),
                    const Divider(),
                  ],
                ),
              ),
            ),

            // 3. Persistent Tabs Selector
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.primary,
                  tabs: const [
                    Tab(text: 'Menu'),
                    Tab(text: 'Reviews'),
                    Tab(text: 'About'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildMenuTab(context, menuState, menuNotifier, cartState),
            _buildReviewsTab(context, menuState),
            _buildAboutTab(context, details),
          ],
        ),
      ),
      bottomNavigationBar: cartState.items.isNotEmpty && cartState.items.values.first.food.restaurantId == widget.restaurantId
          ? SafeArea(
              child: Container(
                color: Theme.of(context).cardColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${cartState.items.length} items added', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text('Total: ₹${cartState.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => context.go('/cart'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(140, 44),
                      ),
                      child: const Row(
                        children: [
                          Text('View Cart'),
                          SizedBox(width: 8),
                          Icon(LucideIcons.arrow_right, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildMenuTab(BuildContext context, MenuState state, MenuNotifier notifier, CartState cartState) {
    final Map<String, List<FoodModel>> categorizedItems = {};
    for (var f in state.filteredItems) {
      final cat = f.categoryName ?? 'Specialties';
      categorizedItems.putIfAbsent(cat, () => []).add(f);
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Search inside menu input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: TextField(
            onChanged: notifier.searchMenu,
            decoration: InputDecoration(
              hintText: 'Search for dishes...',
              prefixIcon: const Icon(LucideIcons.search, size: 18),
              fillColor: Theme.of(context).cardColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),

        // Filters horizontal row
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildMenuFilterChip(context, notifier, 'All', state.activeFilter == 'All'),
              const SizedBox(width: 8),
              _buildMenuFilterChip(context, notifier, 'Veg', state.activeFilter == 'Veg'),
              const SizedBox(width: 8),
              _buildMenuFilterChip(context, notifier, 'Non-Veg', state.activeFilter == 'Non-Veg'),
              const SizedBox(width: 8),
              _buildMenuFilterChip(context, notifier, 'Bestsellers', state.activeFilter == 'Bestsellers'),
              const SizedBox(width: 8),
              _buildMenuFilterChip(context, notifier, 'Price Low to High', state.activeFilter == 'Price Low to High'),
              const SizedBox(width: 8),
              _buildMenuFilterChip(context, notifier, 'Price High to Low', state.activeFilter == 'Price High to Low'),
            ],
          ),
        ),

        // Expandable category tabs
        if (categorizedItems.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40.0, horizontal: 16.0),
            child: Center(
              child: Text(
                'No menu items match the selected filter.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          )
        else
          ...categorizedItems.entries.map((entry) {
            final categoryName = entry.key;
            final items = entry.value;
            final isExpanded = state.expandedCategories.contains(categoryName);

            return Column(
              children: [
                ListTile(
                  title: Text('$categoryName (${items.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  trailing: Icon(isExpanded ? LucideIcons.chevron_up : LucideIcons.chevron_down),
                  onTap: () => notifier.toggleCategory(categoryName),
                ),
                if (isExpanded)
                  ...items.map((food) {
                    final cartQuantity = cartState.items[food.id]?.quantity ?? 0;
                    return _buildFoodItemCard(context, food, cartQuantity);
                  }),
              ],
            );
          }),
      ],
    );
  }

  Widget _buildMenuFilterChip(BuildContext context, MenuNotifier notifier, String label, bool isSelected) {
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

  Widget _buildFoodItemCard(BuildContext context, FoodModel food, int cartQuantity) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => context.push('/food/${food.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: food.isVeg ? Colors.green : Colors.red, width: 1.5),
                        ),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: food.isVeg ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (food.isBestseller)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
                          child: const Text('BESTSELLER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('₹${food.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (food.discountPrice != null) ...[
                        const SizedBox(width: 8),
                        Text('₹${food.discountPrice!.toStringAsFixed(0)}', style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 12)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(food.description, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: food.image.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: food.image,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              placeholder: (c, url) => const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                              ),
                              errorWidget: (c, url, err) => const Icon(LucideIcons.soup, size: 32, color: Colors.grey),
                            )
                          : Center(child: Text(food.image, style: const TextStyle(fontSize: 32))),
                    ),
                ),
                const SizedBox(height: 8),
                cartQuantity > 0
                    ? Container(
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, color: Colors.white, size: 14),
                              onPressed: () => ref.read(cartProvider.notifier).removeFromCart(food.id),
                            ),
                            Text('$cartQuantity', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.white, size: 14),
                              onPressed: () => ref.read(cartProvider.notifier).addToCart(food),
                            ),
                          ],
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () {
                          final cart = ref.read(cartProvider);
                          if (cart.items.isNotEmpty && cart.items.values.first.food.restaurantId != food.restaurantId) {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Replace cart items?'),
                                content: const Text('Your cart contains dishes from another restaurant. Do you want to discard them and start a new order?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      ref.read(cartProvider.notifier).clearCart();
                                      ref.read(cartProvider.notifier).addToCart(food);
                                    },
                                    child: const Text('Replace', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            ref.read(cartProvider.notifier).addToCart(food);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(80, 32),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text('ADD'),
                      ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildReviewsTab(BuildContext context, MenuState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Column(
              children: [
                Text('${state.restaurantDetails?.rating}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const Text('Average Rating', style: TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                children: [
                  _buildRatingProgressRow('5★', 0.8),
                  _buildRatingProgressRow('4★', 0.15),
                  _buildRatingProgressRow('3★', 0.03),
                  _buildRatingProgressRow('2★', 0.01),
                  _buildRatingProgressRow('1★', 0.01),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 32),
        ...state.reviews.map((review) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(radius: 16, child: Icon(Icons.person, size: 16)),
                      const SizedBox(width: 8),
                      Text(review.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(review.date, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(4)),
                        child: Row(
                          children: [
                            Text('${review.rating}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 2),
                            const Icon(Icons.star, color: Colors.white, size: 10),
                          ],
                        ),
                      ),
                      if (review.isVerified) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.check_circle, color: Colors.blue, size: 12),
                        const SizedBox(width: 4),
                        const Text('Verified Order', style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
                      ]
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(review.comment, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRatingProgressRow(String label, double pct) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Expanded(
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation(AppColors.success),
            minHeight: 4,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutTab(BuildContext context, RestaurantDetailModel details) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Photos / Gallery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: details.photos.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => GalleryViewer(imageUrls: details.photos, initialIndex: index),
                    ),
                  );
                },
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(image: NetworkImage(details.photos[index]), fit: BoxFit.cover),
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 32),
        const Text('Contact Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        Text('Phone: ${details.contactNumber}'),
        Text('Address: ${details.address}'),
        const Divider(height: 32),
        const Text('FSSAI License Number', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 4),
        Text(details.fssaiLicense, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

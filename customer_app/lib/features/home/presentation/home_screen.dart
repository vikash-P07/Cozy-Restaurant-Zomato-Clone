import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../../cart/presentation/cart_provider.dart';
import '../data/restaurant_model.dart';
import 'home_provider.dart';
import 'address_bottom_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  late PageController _bannerController;
  Timer? _bannerTimer;
  int _activeBannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
    _scrollController.addListener(_onScroll);
    
    // Auto scroll banners
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      final homeState = ref.read(homeProvider);
      if (homeState.banners.isEmpty) return;
      
      final nextIndex = (_activeBannerIndex + 1) % homeState.banners.length;
      if (_bannerController.hasClients) {
        _bannerController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _bannerController.dispose();
    _bannerTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(homeProvider.notifier).loadMoreNearby();
    }
  }

  void _showAddressSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddressBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeProvider);
    final homeNotifier = ref.read(homeProvider.notifier);
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => homeNotifier.refreshHomeData(),
        color: AppColors.primary,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
              // 1. SliverAppBar for Location & Profile (scrolls up and out of view)
              SliverAppBar(
                automaticallyImplyLeading: false,
                backgroundColor: const Color(0xFFB7122A),
                floating: true,
                pinned: false,
                snap: true,
                title: GestureDetector(
                  onTap: _showAddressSelector,
                  child: Row(
                    children: [
                      const Icon(LucideIcons.map_pin, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    homeState.currentAddress?.tag ?? 'Select Location',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.white),
                              ],
                            ),
                            Text(
                              homeState.currentAddress?.formattedAddress ?? 'Click to set location',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      ref.watch(themeModeProvider) == ThemeMode.light
                          ? LucideIcons.moon
                          : LucideIcons.sun,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      ref.read(themeModeProvider.notifier).toggleTheme();
                    },
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.bell, color: Colors.white),
                    onPressed: () => context.push('/notifications'),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFB7122A),
                      child: Text(
                        authState.user?.name.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),



              // 3. Promotional Banner Slider
              if (homeState.isLoading)
                SliverToBoxAdapter(child: _buildBannerShimmer())
              else if (homeState.banners.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Container(
                        height: 150,
                        margin: const EdgeInsets.only(top: 12, left: 16, right: 16),
                        child: PageView.builder(
                          controller: _bannerController,
                          itemCount: homeState.banners.length,
                          onPageChanged: (index) => setState(() => _activeBannerIndex = index),
                          itemBuilder: (context, index) {
                            final banner = homeState.banners[index];
                            return GestureDetector(
                              onTap: () {
                                if (banner.redirectType == 'restaurant' && banner.redirectId != null) {
                                  context.push('/restaurant/${banner.redirectId}/Restaurant');
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  image: DecorationImage(
                                    image: NetworkImage(banner.imageUrl),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          homeState.banners.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: _activeBannerIndex == index ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              color: _activeBannerIndex == index ? AppColors.primary : Colors.grey.shade300,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),

              // 4. Sticky Header with Search Bar and Categories
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyHeaderDelegate(
                  homeState: homeState,
                  homeNotifier: homeNotifier,
                ),
              ),

              // 5. Popular Brands
              if (homeState.popularBrands.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Text('Popular Brands', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          itemCount: homeState.popularBrands.length,
                          itemBuilder: (context, index) {
                            final brand = homeState.popularBrands[index];
                            return GestureDetector(
                              onTap: () => context.push('/restaurant/${brand.id}', extra: brand.name),
                              child: Container(
                                width: 80,
                                margin: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey.shade100,
                                      ),
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: brand.logoUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => const Center(
                                            child: SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) => const Icon(Icons.restaurant, color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      brand.name,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),

              // 6. Trending Foods / Category Filtered Items (2 Rows Grid)
              if (homeNotifier.getFilteredTrendingFoods().isNotEmpty)
                SliverToBoxAdapter(
                  child: Builder(
                    builder: (context) {
                      final filteredFoods = homeNotifier.getFilteredTrendingFoods();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Row(
                              children: [
                                Text(
                                  homeState.selectedCategory == 'All'
                                      ? 'Trending Foods'
                                      : '${homeState.selectedCategory} Items',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${filteredFoods.length} items',
                                    style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (homeState.selectedCategory != 'All') ...[
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () => homeNotifier.selectCategory('All'),
                                    child: const Row(
                                      children: [
                                        Text(
                                          'Show All',
                                          style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(width: 2),
                                        Icon(Icons.close, size: 14, color: AppColors.primary),
                                      ],
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ),
                          SizedBox(
                            height: filteredFoods.length <= 1 ? 190 : 385,
                            child: GridView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: filteredFoods.length <= 1 ? 1 : 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 1.28,
                              ),
                              itemCount: filteredFoods.length,
                              itemBuilder: (context, index) {
                                final food = filteredFoods[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          children: [
                                            CachedNetworkImage(
                                              imageUrl: food.image,
                                              height: double.infinity,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              placeholder: (c, url) => Container(
                                                color: Colors.grey.shade100,
                                                child: const Center(
                                                  child: SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: AppColors.primary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              errorWidget: (c, url, error) =>
                                                  const Icon(Icons.fastfood, size: 36, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              food.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  '₹${food.price.toStringAsFixed(0)}',
                                                  style: const TextStyle(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    ref.read(cartProvider.notifier).addToCart(food);
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: Text('${food.name} added to cart!'),
                                                        duration: const Duration(seconds: 1),
                                                      ),
                                                    );
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AppColors.primary,
                                                    foregroundColor: Colors.white,
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                                    minimumSize: const Size(36, 24),
                                                    elevation: 0,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Add',
                                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          )
                        ],
                      );
                    },
                  ),
                ),

              // 7. Today's Offers & Coupons
              if (homeState.offers.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Text('Today\'s Offers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          itemCount: homeState.offers.length,
                          itemBuilder: (context, index) {
                            final offer = homeState.offers[index];
                            return Container(
                              width: 220,
                              margin: const EdgeInsets.symmetric(horizontal: 6.0),
                              child: Card(
                                color: Theme.of(context).brightness == Brightness.light
                                    ? Colors.amber.shade50
                                    : Colors.amber.shade900.withValues(alpha: 0.2),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: Theme.of(context).brightness == Brightness.light ? Colors.amber.shade300 : Colors.amber.shade700),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      const Icon(LucideIcons.ticket, color: Colors.amber, size: 28),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              offer.discount,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                                color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.amber.shade100,
                                              ),
                                            ),
                                            Text('Use: ${offer.couponCode}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),

              // 8. Sorting & Filters Row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                  child: Row(
                    children: [
                      // Sort Dropdown button
                      DropdownButton<String>(
                        value: homeState.selectedSort,
                        icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                        underline: Container(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                        ),
                        onChanged: (String? val) {
                          if (val != null) homeNotifier.setSort(val);
                        },
                        items: ['Distance', 'Rating', 'Delivery Time']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text('Sort by: $value'),
                          );
                        }).toList(),
                      ),
                      const Spacer(),
                      FilterChip(
                        label: const Text('Open Now'),
                        selected: homeState.isOpenNow,
                        onSelected: (_) => homeNotifier.toggleOpenNowFilter(),
                        selectedColor: AppColors.primary.withValues(alpha: 0.1),
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(color: homeState.isOpenNow ? AppColors.primary : null),
                      ),
                    ],
                  ),
                ),
              ),

              // 9. Nearby Restaurants Feed
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(left: 16.0, bottom: 8.0),
                  child: Text('Nearby Restaurants', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),

              if (homeState.isLoading)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildRestaurantShimmer(),
                    childCount: 3,
                  ),
                )
              else ...[
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final list = homeNotifier.getFilteredRestaurants();
                      if (list.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(child: Text('No restaurants match selection.')),
                        );
                      }
                      final res = list[index];
                      return _buildRestaurantCard(context, res);
                    },
                    childCount: homeNotifier.getFilteredRestaurants().length,
                  ),
                ),
                if (homeState.isLoadingMoreNearby)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: _buildRestaurantShimmer(),
                    ),
                  ),
              ],

            ],
          ),
        ),
      );
  }

  Widget _buildRestaurantCard(BuildContext context, RestaurantModel res) {
    return GestureDetector(
      onTap: () => context.push('/restaurant/${res.id}', extra: res.name),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: CachedNetworkImage(
                    imageUrl: res.coverImage,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (c, url) => Container(
                      height: 150,
                      color: Colors.grey.shade100,
                      child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    ),
                    errorWidget: (c, url, error) => Container(
                      height: 150,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.restaurant, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 18,
                    child: Icon(
                      res.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: res.isFavorite ? AppColors.primary : Colors.grey,
                      size: 18,
                    ),
                  ),
                ),
                if (!res.isOpen)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black54,
                      child: const Center(
                        child: Text(
                          'CLOSED NOW',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2),
                        ),
                      ),
                    ),
                  )
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(res.logo),
                    backgroundColor: Colors.transparent,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(res.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(res.cuisine, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text('${res.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(width: 4),
                            Text('(${res.reviewsCount} reviews)', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                            const SizedBox(width: 12),
                            const Icon(LucideIcons.truck, size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text('${res.deliveryTime} mins', style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 12),
                            Text('${res.distance.toStringAsFixed(1)} km', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBannerShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 150,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildRestaurantShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 150, color: Colors.white),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  const CircleAvatar(radius: 20, backgroundColor: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 14, width: 120, color: Colors.white),
                        const SizedBox(height: 6),
                        Container(height: 10, width: 200, color: Colors.white),
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final HomeState homeState;
  final HomeNotifier homeNotifier;

  _StickyHeaderDelegate({required this.homeState, required this.homeNotifier});

  @override
  double get minExtent => 140.0;

  @override
  double get maxExtent => 140.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          // 1. Search Bar & Veg Mode Row
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/search'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.search, size: 20, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Search "sandwich"',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ),
                          Container(
                            height: 20,
                            width: 1,
                            color: Colors.grey.shade300,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          const Icon(LucideIcons.mic, size: 20, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'VEG\nMODE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                        color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    SizedBox(
                      height: 20,
                      width: 35,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: Switch(
                          value: homeState.isVegOnly,
                          onChanged: (_) => homeNotifier.toggleVegFilter(),
                          activeThumbColor: Colors.green,
                          activeTrackColor: Colors.green.shade100,
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: Colors.grey.shade300,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Categories scroll list
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: homeState.categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Offers explore badge
                  return Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 12.0, bottom: 8.0, top: 4.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCF8F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF0E5D5)),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                                color: const Color(0xFFD9383A),
                                child: const Text(
                                  'BEST OFFERS\nAPPLIED',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white, fontSize: 6, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4C75B2),
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(11),
                                    bottomRight: Radius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Explore >',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final cat = homeState.categories[index - 1];
                final isSelected = homeState.selectedCategory == cat.name;

                return GestureDetector(
                  onTap: () => homeNotifier.selectCategory(cat.name),
                  child: Container(
                    margin: const EdgeInsets.only(right: 16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipOval(
                          child: cat.icon.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: cat.icon,
                                  width: 32,
                                  height: 32,
                                  fit: BoxFit.cover,
                                  placeholder: (c, url) => const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.primary),
                                  ),
                                  errorWidget: (c, url, err) => const Icon(LucideIcons.soup, size: 16, color: Colors.grey),
                                )
                              : Text(cat.icon, style: const TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppColors.primary : Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 24,
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F1F1)),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.homeState != homeState;
  }
}


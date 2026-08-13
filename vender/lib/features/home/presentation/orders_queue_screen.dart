import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/models/order_model.dart';
import '../providers/order_providers.dart';
import 'reject_dialog.dart';
import 'notifications_screen.dart';
import '../providers/notification_providers.dart';

class OrdersQueueScreen extends ConsumerStatefulWidget {
  const OrdersQueueScreen({super.key});

  @override
  ConsumerState<OrdersQueueScreen> createState() => _OrdersQueueScreenState();
}

class _OrdersQueueScreenState extends ConsumerState<OrdersQueueScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(ordersListProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ordersListProvider);
    final countsAsync = ref.watch(orderCountsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        elevation: 0,
        title: const Text(
          'Orders',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Builder(
            builder: (context) {
              final notifState = ref.watch(notificationStateProvider);
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.bell, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                      );
                    },
                  ),
                  if (notifState.unreadCount > 0)
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.yellow),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar & Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  _buildSearchBar(isDark),
                  const SizedBox(height: 12),
                  _buildFilterChips(state, countsAsync, isDark),
                ],
              ),
            ),

            // Orders Queue Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(ordersListProvider.notifier).refresh(),
                color: AppColors.primary,
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : state.error != null
                        ? _buildErrorView(isDark)
                        : state.orders.isEmpty
                            ? _buildEmptyState(isDark)
                            : _buildOrdersList(state, isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => ref.read(ordersListProvider.notifier).setSearchQuery(val),
        style: TextStyle(
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Search by Order ID, Name, or Phone',
          hintStyle: TextStyle(
            color: isDark ? AppColors.textMutedDark : Colors.black54,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            LucideIcons.search,
            color: isDark ? AppColors.textSecondaryDark : Colors.black54,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(ordersListProvider.notifier).setSearchQuery('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterChips(OrdersState state, AsyncValue<Map<String, int>> countsAsync, bool isDark) {
    final filters = [
      {'key': 'all', 'label': 'All'},
      {'key': 'new', 'label': 'New'},
      {'key': 'accepted', 'label': 'Accepted'},
      {'key': 'preparing', 'label': 'Preparing'},
      {'key': 'ready', 'label': 'Ready'},
      {'key': 'picked_up', 'label': 'Picked Up'},
      {'key': 'completed', 'label': 'Completed'},
      {'key': 'cancelled', 'label': 'Cancelled'},
    ];

    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = state.statusFilter == filter['key'];
          
          String label = filter['label']!;
          if (countsAsync.hasValue) {
            final count = countsAsync.value![filter['key']!] ?? 0;
            label = '$label ($count)';
          }

          return GestureDetector(
            onTap: () => ref.read(ordersListProvider.notifier).setFilter(filter['key']!),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.surfaceDark : const Color(0xFFF1F1F1)),
                borderRadius: BorderRadius.circular(999),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? AppColors.textSecondaryDark : Colors.black87),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrdersList(OrdersState state, bool isDark) {
    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 80),
      itemCount: state.orders.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.orders.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
            ),
          );
        }

        final order = state.orders[index];
        return _buildOrderCard(order, isDark);
      },
    );
  }

  Widget _buildOrderCard(OrderModel order, bool isDark) {
    final isNew = order.status == 'Pending';
    final isPreparing = order.status == 'Preparing';
    final isReady = order.status == 'Ready For Pickup';
    final isAccepted = order.status == 'Restaurant Accepted';

    // Status Badge Details
    Color badgeBgColor;
    Color badgeTextColor;
    String statusLabel = order.status;

    if (isNew) {
      badgeBgColor = isDark 
          ? AppColors.primary.withValues(alpha: 0.15) 
          : const Color(0xFFFFDAD8); // primary-fixed
      badgeTextColor = AppColors.primary;
      statusLabel = 'New';
    } else if (isPreparing) {
      badgeBgColor = isDark 
          ? const Color(0xFF006762).withValues(alpha: 0.15) 
          : const Color(0xFFE6F7F6);
      badgeTextColor = const Color(0xFF006762);
      statusLabel = 'Preparing';
    } else if (isReady) {
      badgeBgColor = isDark 
          ? AppColors.secondary.withValues(alpha: 0.15) 
          : const Color(0xFFFFF0E6);
      badgeTextColor = AppColors.secondary;
      statusLabel = 'Ready';
    } else if (isAccepted) {
      badgeBgColor = isDark ? Colors.white12 : const Color(0xFFEFEFEF);
      badgeTextColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
      statusLabel = 'Accepted';
    } else if (['Assigned To Driver', 'Picked Up', 'On The Way'].contains(order.status)) {
      badgeBgColor = isDark ? AppColors.warning.withValues(alpha: 0.15) : const Color(0xFFFFF7E6);
      badgeTextColor = AppColors.warning;
      statusLabel = order.status == 'Assigned To Driver' ? 'Assigned' : 'On Way';
    } else if (order.status == 'Delivered') {
      badgeBgColor = isDark ? AppColors.success.withValues(alpha: 0.15) : const Color(0xFFEBF7E5);
      badgeTextColor = AppColors.success;
      statusLabel = 'Delivered';
    } else {
      badgeBgColor = isDark ? AppColors.error.withValues(alpha: 0.15) : const Color(0xFFFCEBEB);
      badgeTextColor = AppColors.error;
      statusLabel = 'Cancelled';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isNew 
              ? AppColors.primary 
              : (isDark ? AppColors.borderDark : const Color(0xFFE5E5E5)),
          width: isNew ? 1.5 : 1.0,
        ),
      ),
      elevation: isNew ? 2 : 0.5,
      child: InkWell(
        onTap: () => context.push('/order-detail', extra: order.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Code & Status Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${order.orderCode}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeBgColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          statusLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: badgeTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '₹${order.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Time & Payment info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.clock,
                        size: 13,
                        color: isNew ? AppColors.primary : (isDark ? AppColors.textMutedDark : AppColors.textMutedLight),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.createdAtFormatted,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isNew ? FontWeight.w600 : FontWeight.normal,
                          color: isNew ? AppColors.primary : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        order.paymentStatus == 'Paid' ? Icons.check_circle : Icons.payment,
                        size: 13,
                        color: order.paymentStatus == 'Paid' ? AppColors.success : AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.paymentMethod,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Customer profile section
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? Colors.white10 : const Color(0xFFFFF0EF),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : const Color(0xFFE4BEBC),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        order.customerName.isNotEmpty ? order.customerName[0].toUpperCase() : 'C',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.near_me,
                              size: 13,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${order.distanceKm}km away',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Show time remaining if Preparing
                  if (isPreparing)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Time remaining',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.timer,
                              size: 16,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              order.eta,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  
                  // Waiting for Rider notification chip
                  if (isReady)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFFFF0EF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.warning,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Assigning Rider',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              // Card Actions based on status
              if (isNew || isAccepted || isPreparing) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (isNew) ...[
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () => _handleReject(context, order),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE5E5E5)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => ref.read(ordersListProvider.notifier).acceptOrder(order.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Accept Order',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ] else if (isAccepted) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => ref.read(ordersListProvider.notifier).startPreparing(order.id, 20),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Start Preparing',
                            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ] else if (isPreparing) ...[
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => ref.read(ordersListProvider.notifier).markReadyForPickup(order.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Mark Ready',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hero illustration background cards
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.05),
                        ),
                      ),
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5)),
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuD0FXPGcu4GOgdd8kkyj_F25N2vbaRWk22ASxkH8TznfR9xWzXvnM4msak5xE5LbNVoV4IKYOFpQTjR7DvWq8zCT7VQRpPVKbfWy2hKx7K1eTlla330uP76-STm2MLFFuuQkUZw04FuCSenYUHjpCXYwWfOWbKp-y0is_om06rUIlQM6TkrjOtO0fiHtwSOEl3loN0FmhcHkexZLIR1R2rIUNIKVDdB5nqRhERj-RCCtvfC5pYXf24Xf-OD4r06Wy0hxu3xEWCqGmo',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'No new orders yet.',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your new orders will appear here as soon as customers place them.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.history, size: 16),
                    label: const Text('Check History'),
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
                      ),
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Go to Menu'),
                  ),
                  const SizedBox(height: 32),
                  // Status Indicators footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : const Color(0xFFEFEFEF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Store is Open',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : const Color(0xFFEFEFEF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.timer,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Avg. Prep: 15m',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorView(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.wifi_off, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'Failed to Connect',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to retrieve active orders. Please check your network connectivity and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.read(ordersListProvider.notifier).refresh(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(140, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleReject(BuildContext context, OrderModel order) async {
    final reason = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => RejectDialog(orderCode: order.orderCode),
    );

    if (reason != null && context.mounted) {
      try {
        await ref.read(ordersListProvider.notifier).rejectOrder(order.id, reason);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order #${order.orderCode} rejected.'),
              backgroundColor: Colors.black87,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to reject order. Try again.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}

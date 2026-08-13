import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/config/constants.dart';
import 'main_navigation_screen.dart';
import '../providers/dashboard_providers.dart';
import '../providers/notification_providers.dart';
import '../providers/profile_providers.dart';
import 'notifications_screen.dart';
import '../data/models/dashboard_stats_model.dart';
import '../data/models/recent_order_model.dart';

import '../../common/widgets/shimmer_widget.dart';

class RestaurantDashboardScreen extends ConsumerStatefulWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  ConsumerState<RestaurantDashboardScreen> createState() => _RestaurantDashboardScreenState();
}

class _RestaurantDashboardScreenState extends ConsumerState<RestaurantDashboardScreen>
    with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final statsAsync = ref.watch(dashboardStatsProvider);
    final ordersAsync = ref.watch(recentOrdersProvider);
    final profileState = ref.watch(profileStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logo = profileState.profile?.logo;

    return statsAsync.when(
      data: (stats) {
        final isLive = stats.status == 'Active';
        return Scaffold(
          backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
          appBar: AppBar(
            backgroundColor: const Color(0xFFB7122A),
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: logo != null && logo.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: AppConstants.resolveImageUrl(logo),
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => const Icon(LucideIcons.store, color: Colors.white, size: 20),
                        )
                      : const Icon(LucideIcons.store, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stats.restaurantName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isLive ? Colors.greenAccent : Colors.white60,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isLive ? 'Open' : 'Closed',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isLive ? Colors.greenAccent : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // Beautiful Custom Live Toggle switch that won't cut off
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Live',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () async {
                      try {
                        final targetVal = !isLive;
                        await ref.read(dashboardStatsProvider.notifier).toggleStatus(targetVal);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Restaurant status updated to ${targetVal ? 'Open' : 'Closed'}'),
                              backgroundColor: targetVal ? AppColors.success : Colors.grey[800],
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to update restaurant status. Try again.'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 46,
                      height: 24,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isLive ? Colors.greenAccent : Colors.white24,
                        border: Border.all(
                          color: isLive ? Colors.greenAccent.withValues(alpha: 0.5) : Colors.white30,
                          width: 1,
                        ),
                      ),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 250),
                        alignment: isLive ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Bell icon in white
              Builder(
                builder: (context) {
                  final notifState = ref.watch(notificationStateProvider);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            LucideIcons.bell,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                            );
                          },
                        ),
                      ),
                      if (notifState.unreadCount > 0)
                        Positioned(
                          right: 14,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.yellow),
                            constraints: const BoxConstraints(
                              minWidth: 8,
                              minHeight: 8,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              await ref.read(dashboardStatsProvider.notifier).refresh();
              await ref.read(recentOrdersProvider.notifier).refresh();
            },
            child: _buildDashboardContent(context, ref, stats, ordersAsync, isDark),
          ),
        );
      },
      loading: () => Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: _buildLoadingState(context, isDark),
      ),
      error: (err, stack) => Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: _buildErrorState(context, ref, err, isDark),
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    WidgetRef ref,
    DashboardStats stats,
    AsyncValue<List<RecentOrder>> ordersAsync,
    bool isDark,
  ) {
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());
    final isLive = stats.status == 'Active';

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back, ${stats.restaurantName}! 👋',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Quick Status Cards 2x2
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _buildStatsCard(
                title: "Today's Orders",
                value: stats.todayOrders.toString().padLeft(2, '0'),
                trendText: "+5%",
                isTrendUp: true,
                icon: LucideIcons.shopping_bag,
                iconColor: AppColors.primary,
                isDark: isDark,
              ),
              _buildStatsCard(
                title: "Pending",
                value: stats.pendingOrders.toString().padLeft(2, '0'),
                trendText: "Action needed",
                isTrendUp: null,
                icon: LucideIcons.clock,
                iconColor: AppColors.warning,
                isDark: isDark,
              ),
              _buildStatsCard(
                title: "Preparing",
                value: stats.preparingOrders.toString().padLeft(2, '0'),
                trendText: "In kitchen",
                isTrendUp: null,
                icon: LucideIcons.chef_hat,
                iconColor: const Color(0xFF006762), // tertiary
                isDark: isDark,
              ),
              _buildStatsCard(
                title: "Today's Earnings",
                value: '₹${stats.todayEarnings.toStringAsFixed(0)}',
                trendText: "+10%",
                isTrendUp: true,
                icon: LucideIcons.indian_rupee,
                iconColor: AppColors.success,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Quick Actions Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildActionButton(
                  icon: LucideIcons.receipt,
                  label: "Manage Orders",
                  isPrimary: true,
                  onPressed: () => ref.read(currentTabProvider.notifier).state = 1,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  icon: LucideIcons.book_open,
                  label: "Manage Menu",
                  isPrimary: false,
                  onPressed: () => ref.read(currentTabProvider.notifier).state = 2,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  icon: LucideIcons.user,
                  label: "Profile",
                  isPrimary: false,
                  onPressed: () => ref.read(currentTabProvider.notifier).state = 4,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  icon: LucideIcons.activity,
                  label: "Toggle Status",
                  isPrimary: false,
                  onPressed: () {
                    ref.read(dashboardStatsProvider.notifier).toggleStatus(!isLive);
                  },
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Daily Performance Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : const Color(0xFFEFEFEF),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(LucideIcons.activity, size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Daily Performance',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.warning,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${stats.rating} Rating',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(height: 1, color: isDark ? AppColors.borderDark : const Color(0xFFEFEFEF)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(LucideIcons.indian_rupee, size: 16, color: AppColors.success),
                          const SizedBox(height: 4),
                          Text(
                            'Gross Sales',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${stats.grossSales.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 50, color: isDark ? AppColors.borderDark : const Color(0xFFEFEFEF)),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                          const SizedBox(height: 4),
                          Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stats.completedOrders.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 50, color: isDark ? AppColors.borderDark : const Color(0xFFEFEFEF)),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(Icons.cancel, size: 16, color: AppColors.error),
                          const SizedBox(height: 4),
                          Text(
                            'Cancelled',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stats.cancelledOrders.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.error,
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
          const SizedBox(height: 20),

          // Recent Orders Preview Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Orders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(currentTabProvider.notifier).state = 1;
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Recent Orders List
          ordersAsync.when(
            data: (orders) => _buildOrdersList(orders, isDark),
            loading: () => _buildShimmerList(isDark),
            error: (err, stack) => Center(
              child: Text(
                'Failed to load recent orders',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildStatsCard({
    required String title,
    required String value,
    required String trendText,
    required bool? isTrendUp,
    required IconData icon,
    required Color iconColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : const Color(0xFFEFEFEF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: iconColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              if (isTrendUp != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isTrendUp ? AppColors.success : AppColors.error).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isTrendUp ? LucideIcons.trending_up : LucideIcons.trending_down,
                        size: 12,
                        color: isTrendUp ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        trendText,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isTrendUp ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    trendText,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isPrimary,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    if (isPrimary) {
      return ElevatedButton.icon(
        icon: Icon(icon, size: 16, color: Colors.white),
        label: Text(label),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          minimumSize: Size.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }

    return OutlinedButton.icon(
      icon: Icon(
        icon,
        size: 16,
        color: isDark ? AppColors.textPrimaryDark : AppColors.textSecondaryLight,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: isDark ? AppColors.textPrimaryDark : AppColors.textSecondaryLight,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        minimumSize: Size.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<RecentOrder> orders, bool isDark) {
    if (orders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No recent orders found',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final order = orders[index];
        
        // Determine status color
        Color statusColor;
        switch (order.status) {
          case 'Pending':
          case 'Restaurant Accepted':
            statusColor = AppColors.warning;
            break;
          case 'Preparing':
            statusColor = const Color(0xFF006762);
            break;
          case 'Ready For Pickup':
            statusColor = AppColors.secondary;
            break;
          case 'Delivered':
            statusColor = AppColors.success;
            break;
          case 'Cancelled':
          case 'Rejected':
            statusColor = AppColors.error;
            break;
          default:
            statusColor = AppColors.textSecondaryLight;
        }

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : const Color(0xFFEFEFEF),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Colored left edge strip
                Container(
                  width: 5,
                  color: statusColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  LucideIcons.shopping_bag,
                                  color: statusColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '#${order.orderCode} - ${order.customerName}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₹${order.amount.toStringAsFixed(2)} • ${order.createdAtFormatted}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            _buildOrderStatusBadge(order.status, isDark),
                            const SizedBox(width: 6),
                            Icon(
                              LucideIcons.chevron_right,
                              size: 16,
                              color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildOrderStatusBadge(String status, bool isDark) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'Pending':
      case 'Restaurant Accepted':
        bgColor = isDark ? AppColors.warning.withValues(alpha: 0.15) : const Color(0xFFFFF7E6);
        textColor = AppColors.warning;
        break;
      case 'Preparing':
        bgColor = isDark ? const Color(0xFF006762).withValues(alpha: 0.15) : const Color(0xFFE6F7F6);
        textColor = const Color(0xFF006762);
        break;
      case 'Ready For Pickup':
        bgColor = isDark ? AppColors.secondary.withValues(alpha: 0.15) : const Color(0xFFFFF0E6);
        textColor = AppColors.secondary;
        break;
      case 'Delivered':
        bgColor = isDark ? AppColors.success.withValues(alpha: 0.15) : const Color(0xFFEBF7EB);
        textColor = AppColors.success;
        break;
      case 'Cancelled':
      case 'Rejected':
        bgColor = isDark ? AppColors.error.withValues(alpha: 0.15) : const Color(0xFFFCEBEB);
        textColor = AppColors.error;
        break;
      default:
        bgColor = isDark ? AppColors.surfaceDark : const Color(0xFFF5F5F5);
        textColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildShimmerList(bool isDark) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => ShimmerWidget.rectangular(height: 60),
    );
  }

  Widget _buildLoadingState(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  ShimmerWidget.circular(size: 40),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerWidget.rectangular(width: 120, height: 16),
                      const SizedBox(height: 6),
                      ShimmerWidget.rectangular(width: 60, height: 12),
                    ],
                  ),
                ],
              ),
              ShimmerWidget.rectangular(width: 80, height: 28),
            ],
          ),
          const SizedBox(height: 28),
          ShimmerWidget.rectangular(width: 200, height: 24),
          const SizedBox(height: 6),
          ShimmerWidget.rectangular(width: 120, height: 14),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: List.generate(4, (index) => ShimmerWidget.rectangular(height: 100)),
          ),
          const SizedBox(height: 24),
          ShimmerWidget.rectangular(height: 90),
          const SizedBox(height: 28),
          ShimmerWidget.rectangular(width: 140, height: 20),
          const SizedBox(height: 12),
          _buildShimmerList(isDark),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, Object err, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.wifi_off,
              size: 64,
              color: isDark ? AppColors.textMutedDark : Colors.grey[400],
            ),
            const SizedBox(height: 20),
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
              err.toString().contains('Unauthorized') 
                  ? 'Your session has expired. Please log in again.'
                  : 'Unable to fetch dashboard metrics. Please check your internet connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(dashboardStatsProvider);
                ref.invalidate(recentOrdersProvider);
                ref.invalidate(notificationsProvider);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(140, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

}

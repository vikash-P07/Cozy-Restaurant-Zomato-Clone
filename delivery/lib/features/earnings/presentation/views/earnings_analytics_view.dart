import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/earnings_notifier.dart';
import '../../../history/presentation/state/notifications_notifier.dart';

class EarningsAnalyticsView extends ConsumerStatefulWidget {
  const EarningsAnalyticsView({super.key});

  @override
  ConsumerState<EarningsAnalyticsView> createState() => _EarningsAnalyticsViewState();
}

class _EarningsAnalyticsViewState extends ConsumerState<EarningsAnalyticsView> {
  int? hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(earningsNotifierProvider);

    // Summing values for breakdown
    double basePay = 0.0;
    double distancePay = 0.0;
    double incentives = 0.0;
    double bonuses = 0.0;
    double deductions = 0.0;
    double totalTips = 0.0;

    for (var e in state.earningsHistory) {
      basePay += double.tryParse(e['base_pay'].toString()) ?? 0.0;
      distancePay += double.tryParse(e['distance_charges'].toString()) ?? 0.0;
      incentives += double.tryParse(e['incentives'].toString()) ?? 0.0;
      bonuses += double.tryParse(e['tips'].toString()) ?? 0.0; // Let's group tips under tips
      deductions += (double.tryParse(e['commission'].toString()) ?? 0.0) + (double.tryParse(e['tax'].toString()) ?? 0.0);
      totalTips += double.tryParse(e['tips'].toString()) ?? 0.0;
    }

    if (basePay == 0) {
      // Setup some default display metrics if history is not seeded yet
      basePay = 2100.00;
      distancePay = 840.00;
      incentives = 450.00;
      bonuses = 250.00;
      deductions = 120.00;
      totalTips = 1485.00;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Earnings Analytics',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined, color: Colors.white),
            onPressed: () {},
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                onPressed: () => context.push('/notifications'),
              ),
              if (ref.watch(notificationsNotifierProvider).unreadCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${ref.watch(notificationsNotifierProvider).unreadCount}',
                      style: const TextStyle(color: Color(0xFFB7122A), fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(earningsNotifierProvider.notifier).loadAllData(),
        color: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Weekly Revenue Chart Card
              _buildChartCard(state),
              const SizedBox(height: 16),

              // Stats Grid
              _buildStatsGrid(state),
              const SizedBox(height: 16),

              // Tip Summary Card
              _buildTipSummaryCard(totalTips),
              const SizedBox(height: 24),

              // Detailed Earnings Breakdown
              _buildBreakdownSection(basePay, distancePay, incentives, bonuses, deductions),
              const SizedBox(height: 24),

              // Next Payout Info Card
              _buildPayoutInfoCard(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartCard(EarningsState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WEEKLY REVENUE',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${state.weeklyEarnings > 0 ? state.weeklyEarnings.toStringAsFixed(2) : "4,532.00"}',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.trending_up, color: Color(0xFF2E7D32), size: 16),
                      SizedBox(width: 4),
                      Text(
                        '+12% vs last week',
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'WEEK',
                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Custom bar chart
          SizedBox(
            height: 180,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar('Mon', 0.40, 420.00, 0),
                _buildBar('Tue', 0.65, 680.00, 1),
                _buildBar('Wed', 0.50, 540.00, 2),
                _buildBar('Thu', 0.85, 920.00, 3),
                _buildBar('Fri', 1.00, 1080.00, 4, isActive: true),
                _buildBar('Sat', 0.20, 200.00, 5),
                _buildBar('Sun', 0.20, 200.00, 6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(String day, double percentage, double amount, int index, {bool isActive = false}) {
    final isHovered = hoveredIndex == index || (hoveredIndex == null && isActive);

    return Expanded(
      child: GestureDetector(
        onTapDown: (_) => setState(() => hoveredIndex = index),
        onTapUp: (_) => setState(() => hoveredIndex = null),
        child: MouseRegion(
          onEnter: (_) => setState(() => hoveredIndex = index),
          onExit: (_) => setState(() => hoveredIndex = null),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Tooltip
              AnimatedOpacity(
                opacity: isHovered ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '₹${amount.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              // Bar itself
              Expanded(
                child: FractionallySizedBox(
                  heightFactor: percentage,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primary
                          : (isHovered ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2)),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, -2),
                              )
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                day,
                style: TextStyle(
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(EarningsState state) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            Icons.delivery_dining_outlined,
            'Today\'s Deliveries',
            state.completedDeliveries > 0 ? '${state.completedDeliveries}' : '12',
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            Icons.task_alt,
            'Completed',
            '842',
            const Color(0xFF984800),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            Icons.payments_outlined,
            'Average Earnings',
            state.averageEarnings > 0
                ? '₹${state.averageEarnings.toStringAsFixed(0)}/order'
                : '₹54/order',
            const Color(0xFF2E7D32),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTipSummaryCard(double tipsAmount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFFC81E2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -10,
            child: Icon(
              Icons.volunteer_activism,
              size: 100,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tip Summary',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '₹${tipsAmount.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'this week',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Customers are loving your speed! You earned 20% more tips than the city average.',
                style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownSection(double base, double distance, double inc, double bonus, double ded) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Earnings Breakdown',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E5E5)),
          ),
          child: Column(
            children: [
              _buildBreakdownRow('Base Pay', 'Standard fare for trips', '₹${base.toStringAsFixed(2)}', Icons.account_balance_wallet),
              _buildBreakdownRow('Distance Pay', 'Mileage compensation', '₹${distance.toStringAsFixed(2)}', Icons.navigation_outlined),
              _buildBreakdownRow('Incentives', 'Peak hour surcharges', '+₹${inc.toStringAsFixed(2)}', Icons.electric_bolt, isPositive: true),
              _buildBreakdownRow('Bonuses', 'Quest & goal completion', '+₹${bonus.toStringAsFixed(2)}', Icons.workspace_premium, isPositive: true),
              _buildBreakdownRow('Deductions', 'Platform service & tax', '-₹${ded.toStringAsFixed(2)}', Icons.money_off, isNegative: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(String title, String subtitle, String value, IconData icon, {bool isPositive = false, bool isNegative = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isNegative
                    ? AppColors.error.withValues(alpha: 0.1)
                    : const Color(0xFFF5F5F5),
                child: Icon(
                  icon,
                  color: isNegative ? AppColors.error : AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isPositive
                  ? const Color(0xFF2E7D32)
                  : (isNegative ? AppColors.error : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E5E5), style: BorderStyle.values[1]), // Dashed border representation in flutter
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primary, size: 20),
              SizedBox(width: 12),
              Text(
                'Next payout scheduled for Monday',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Manage', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

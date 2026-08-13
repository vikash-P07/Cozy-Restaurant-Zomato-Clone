import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/earnings_providers.dart';
import 'revenue_analytics_screen.dart';
import 'settlement_history_screen.dart';
import 'commission_invoice_details_screen.dart';
import 'transaction_history_screen.dart';
import 'earnings_states_errors_screen.dart';
import 'notifications_screen.dart';

class EarningsDashboardScreen extends ConsumerStatefulWidget {
  const EarningsDashboardScreen({super.key});

  @override
  ConsumerState<EarningsDashboardScreen> createState() => _EarningsDashboardScreenState();
}

class _EarningsDashboardScreenState extends ConsumerState<EarningsDashboardScreen> {
  String _selectedFilter = 'Today';

  @override
  Widget build(BuildContext context) {
    final earningsState = ref.watch(earningsStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (earningsState.isLoading) {
      return const EarningsStatesErrorsScreen(initialMode: EarningsStateMode.loading);
    }

    if (earningsState.errorMessage != null) {
      return const EarningsStatesErrorsScreen(initialMode: EarningsStateMode.error);
    }

    final d = earningsState.dashboard;
    if (d == null) {
      return const EarningsStatesErrorsScreen(initialMode: EarningsStateMode.empty);
    }

    final currencyFormat = NumberFormat.simpleCurrency(locale: 'en_IN');

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: const Text('Earnings', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: const Icon(LucideIcons.menu, color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.bell, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EarningsStatesErrorsScreen()),
              );
            },
          ),
        ],
        backgroundColor: const Color(0xFFB7122A),
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: const Color(0xFFB7122A),
        onRefresh: () => ref.read(earningsStateProvider.notifier).loadEarningsData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 6-Module Screen Switcher Chips Bar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildModuleNavChip(
                      icon: Icons.dashboard,
                      label: 'Dashboard',
                      isActive: true,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    _buildModuleNavChip(
                      icon: Icons.analytics,
                      label: 'Revenue Analytics',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const RevenueAnalyticsScreen()));
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildModuleNavChip(
                      icon: Icons.account_balance,
                      label: 'Settlements',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SettlementHistoryScreen()));
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildModuleNavChip(
                      icon: Icons.receipt_long,
                      label: 'Transactions',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const TransactionHistoryScreen()));
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildModuleNavChip(
                      icon: Icons.description,
                      label: 'Commission Details',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const CommissionInvoiceDetailsScreen()));
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildModuleNavChip(
                      icon: Icons.warning_amber_rounded,
                      label: 'States & Errors',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsStatesErrorsScreen()));
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('Today'),
                    const SizedBox(width: 8),
                    _buildFilterChip('This Week'),
                    const SizedBox(width: 8),
                    _buildFilterChip('This Month'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Custom'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Primary Gradient Card (Today's Earnings)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TransactionHistoryScreen()),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB7122A), Color(0xFFDB313F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB7122A).withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Earnings",
                        style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormat.format(d.today.net),
                        style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.trending_up, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text('+12% from yesterday', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const Divider(color: Colors.white24, height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Orders', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                Text('${d.completedOrders}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Incentives', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                Text(currencyFormat.format(45.00), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Secondary Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSecondaryCard(
                      icon: Icons.date_range,
                      title: 'Weekly Earnings',
                      amount: currencyFormat.format(d.weekly.net),
                      subtitle: 'Sep 11 - Sep 17',
                      status: 'Completed',
                      statusColor: const Color(0xFF2E7D32),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RevenueAnalyticsScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSecondaryCard(
                      icon: Icons.calendar_month,
                      title: 'Monthly Earnings',
                      amount: currencyFormat.format(d.monthly.net),
                      subtitle: 'Month of September',
                      status: 'In Progress',
                      statusColor: const Color(0xFFF5A623),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RevenueAnalyticsScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Payout Summary Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0EF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E5E5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet, color: Color(0xFFB7122A)),
                        SizedBox(width: 8),
                        Text('Payout Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildPayoutRow('Available Balance', currencyFormat.format(d.lifetime.net), 'Can be withdrawn immediately', isPrimary: true),
                    const Divider(height: 24),
                    _buildPayoutRow('Pending Settlement', currencyFormat.format(d.today.net), 'Cleared in 2-3 business days'),
                    const Divider(height: 24),
                    _buildPayoutRow('Next Settlement Date', 'Sep 24, 2023', 'Automated bank transfer'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB7122A),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          final msg = await ref.read(earningsStateProvider.notifier).transferToBank(d.lifetime.net);
                          messenger.showSnackBar(SnackBar(content: Text(msg)));
                        } catch (e) {
                          messenger.showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error));
                        }
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Transfer to Bank', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModuleNavChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFB7122A) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: isActive ? const Color(0xFFB7122A) : const Color(0xFFE5E5E5)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isActive ? Colors.white : const Color(0xFFB7122A)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFF271717),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDB313F) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFFDB313F) : const Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF5B403F),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryCard({
    required IconData icon,
    required String title,
    required String amount,
    required String subtitle,
    required String status,
    required Color statusColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E5E5)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFFFF0EF), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: const Color(0xFFB7122A), size: 18),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
                  child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Color(0xFF6E6E6E), fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildPayoutRow(String label, String value, String description, {bool isPrimary = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF5B403F))),
            Text(description, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isPrimary ? 20 : 15,
            fontWeight: FontWeight.bold,
            color: isPrimary ? const Color(0xFFB7122A) : const Color(0xFF271717),
          ),
        ),
      ],
    );
  }
}

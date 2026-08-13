import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/earnings_providers.dart';

class RevenueAnalyticsScreen extends ConsumerStatefulWidget {
  const RevenueAnalyticsScreen({super.key});

  @override
  ConsumerState<RevenueAnalyticsScreen> createState() => _RevenueAnalyticsScreenState();
}

class _RevenueAnalyticsScreenState extends ConsumerState<RevenueAnalyticsScreen> {
  String _chartPeriod = 'Daily';

  @override
  Widget build(BuildContext context) {
    final earningsState = ref.watch(earningsStateProvider);
    final d = earningsState.dashboard;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.simpleCurrency(locale: 'en_IN');

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: const Text('Revenue Analytics', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: earningsState.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFB7122A)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Interactive Revenue Line Chart Container
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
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
                                const Text('Total Revenue', style: TextStyle(color: Color(0xFF5B403F), fontSize: 13)),
                                Text(
                                  currencyFormat.format(d?.lifetime.gross ?? 42850.00),
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFB7122A)),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE9E8),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: [
                                  _buildPeriodTab('Daily'),
                                  _buildPeriodTab('Weekly'),
                                  _buildPeriodTab('Monthly'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 180,
                          child: LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, meta) {
                                      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                      if (val.toInt() >= 0 && val.toInt() < days.length) {
                                        return Text(days[val.toInt()], style: const TextStyle(fontSize: 11, color: Colors.grey));
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: const [
                                    FlSpot(0, 15),
                                    FlSpot(1, 25),
                                    FlSpot(2, 18),
                                    FlSpot(3, 35),
                                    FlSpot(4, 28),
                                    FlSpot(5, 42),
                                    FlSpot(6, 38),
                                  ],
                                  isCurved: true,
                                  color: const Color(0xFFB7122A),
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: const FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: const Color(0xFFB7122A).withValues(alpha: 0.15),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Orders Bar Chart Container
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Order Volume', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.trending_up, color: Color(0xFF2E7D32), size: 14),
                                  SizedBox(width: 4),
                                  Text('+12% this week', style: TextStyle(color: Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 160,
                          child: BarChart(
                            BarChartData(
                              borderData: FlBorderData(show: false),
                              gridData: const FlGridData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, meta) {
                                      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                      if (val.toInt() >= 0 && val.toInt() < days.length) {
                                        return Text(days[val.toInt()], style: const TextStyle(fontSize: 11, color: Colors.grey));
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                              ),
                              barGroups: [
                                _makeBarGroup(0, 12, isHighlighted: false),
                                _makeBarGroup(1, 18, isHighlighted: false),
                                _makeBarGroup(2, 24, isHighlighted: true),
                                _makeBarGroup(3, 15, isHighlighted: false),
                                _makeBarGroup(4, 22, isHighlighted: false),
                                _makeBarGroup(5, 19, isHighlighted: false),
                                _makeBarGroup(6, 16, isHighlighted: false),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Bento Grid Performance Metrics
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildMetricCard(
                        icon: Icons.task_alt,
                        title: 'Completed Orders',
                        value: '${d?.completedOrders ?? 1248}',
                        iconColor: const Color(0xFFB7122A),
                      ),
                      _buildMetricCard(
                        icon: Icons.shopping_bag,
                        title: 'Avg. Order Value',
                        value: currencyFormat.format(d != null && d.completedOrders > 0 ? (d.lifetime.gross / d.completedOrders) : 343.34),
                        iconColor: const Color(0xFFB7122A),
                      ),
                      _buildMetricCard(
                        icon: Icons.percent,
                        title: 'Commission',
                        value: currencyFormat.format(d?.lifetime.commission ?? 6427.50),
                        iconColor: const Color(0xFFD32F2F),
                        valueColor: const Color(0xFFD32F2F),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDB313F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
                            const SizedBox(height: 6),
                            const Text('Net Earnings', style: TextStyle(color: Colors.white70, fontSize: 11)),
                            const SizedBox(height: 2),
                            Text(
                              currencyFormat.format(d?.lifetime.net ?? 36422.50),
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPeriodTab(String period) {
    final isSelected = _chartPeriod == period;
    return GestureDetector(
      onTap: () => setState(() => _chartPeriod = period),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB7122A) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          period,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF5B403F),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y, {required bool isHighlighted}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isHighlighted ? const Color(0xFFB7122A) : const Color(0xFFFD811A),
          width: 16,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(color: Color(0xFF6E6E6E), fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(color: valueColor ?? const Color(0xFF271717), fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

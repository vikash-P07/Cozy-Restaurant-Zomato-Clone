import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/earnings_providers.dart';

class SettlementHistoryScreen extends ConsumerWidget {
  const SettlementHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsState = ref.watch(earningsStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: const Text('Settlements', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: earningsState.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFB7122A)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Asymmetric header cards
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB7122A),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Current Earnings', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                              Text(
                                '₹${(earningsState.dashboard?.lifetime.net ?? 0.0).toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const Row(
                                children: [
                                  Icon(Icons.calendar_today, color: Colors.white70, size: 12),
                                  SizedBox(width: 4),
                                  Text('Next payout on Oct 15', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0EF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5E5E5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Last Settlement', style: TextStyle(color: Color(0xFF6E6E6E), fontSize: 13, fontWeight: FontWeight.bold)),
                              Text(
                                '₹${(earningsState.settlements.isNotEmpty ? earningsState.settlements.first.netAmount : 0.0).toStringAsFixed(2)}',
                                style: const TextStyle(color: Color(0xFFB7122A), fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const Row(
                                children: [
                                  Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 12),
                                  SizedBox(width: 4),
                                  Text('Successfully Paid', style: TextStyle(color: Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Past Payouts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                      Row(
                        children: [
                          Text('Filter by date', style: TextStyle(color: Color(0xFFB7122A), fontSize: 13, fontWeight: FontWeight.bold)),
                          SizedBox(width: 4),
                          Icon(Icons.filter_alt, color: Color(0xFFB7122A), size: 14),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Settlements List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: earningsState.settlements.length,
                    itemBuilder: (context, index) {
                      final s = earningsState.settlements[index];
                      final isPaid = s.status == 'Paid';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E5E5)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(s.settlementCode, style: const TextStyle(color: Color(0xFFB7122A), fontWeight: FontWeight.bold)),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: isPaid ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            s.status,
                                            style: TextStyle(
                                              color: isPaid ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.event, size: 12, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(s.settlementDate, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('₹${s.netAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                                    Text(s.type, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(6)),
                                      child: const Icon(Icons.receipt, color: Color(0xFFB7122A), size: 14),
                                    ),
                                    const SizedBox(width: 8),
                                    Text('${s.ordersCount} Orders', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFB7122A),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  icon: const Icon(Icons.download, size: 14, color: Colors.white),
                                  label: const Text('Download Invoice', style: TextStyle(fontSize: 12, color: Colors.white)),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

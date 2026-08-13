import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/earnings_providers.dart';

class CommissionInvoiceDetailsScreen extends ConsumerWidget {
  final String orderCode;
  final double grossAmount;

  const CommissionInvoiceDetailsScreen({
    super.key,
    this.orderCode = '#ORD-99210-XC',
    this.grossAmount = 616.00,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsState = ref.watch(earningsStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.simpleCurrency(locale: 'en_IN');

    final commRate = earningsState.commission?.commissionRate ?? 12.00;
    final gstRate = earningsState.commission?.gstRate ?? 18.00;
    final commVal = grossAmount * (commRate / 100);
    final gstVal = commVal * (gstRate / 100);
    final deliveryVal = 60.00;
    final packingVal = 25.00;
    final finalPayable = grossAmount - commVal - gstVal;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: const Text('Commission & Invoice', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb Title
            Row(
              children: [
                const Text('Earnings', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const Icon(Icons.chevron_right, size: 14, color: Colors.grey),
                Text('Order $orderCode', style: const TextStyle(color: Color(0xFFB7122A), fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text('Commission Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF271717))),
            Text('Detailed breakdown for Order $orderCode', style: const TextStyle(color: Color(0xFF6E6E6E), fontSize: 13)),
            const SizedBox(height: 20),

            // Financial Summary Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF0EF),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(bottom: BorderSide(color: Color(0xFFE5E5E5))),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Financial Summary', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('Settled', style: TextStyle(color: Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildBreakdownRow(
                          icon: Icons.analytics,
                          label: 'Platform Commission (${commRate.toStringAsFixed(0)}%)',
                          amount: currencyFormat.format(commVal),
                        ),
                        const SizedBox(height: 12),
                        _buildBreakdownRow(
                          icon: Icons.receipt,
                          label: 'GST (${gstRate.toStringAsFixed(0)}%)',
                          amount: currencyFormat.format(gstVal),
                        ),
                        const SizedBox(height: 12),
                        _buildBreakdownRow(
                          icon: Icons.local_shipping,
                          label: 'Delivery Charges',
                          amount: currencyFormat.format(deliveryVal),
                        ),
                        const SizedBox(height: 12),
                        _buildBreakdownRow(
                          icon: Icons.inventory_2,
                          label: 'Packing Charges',
                          amount: currencyFormat.format(packingVal),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Final Payable Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                            Text(
                              currencyFormat.format(finalPayable),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFB7122A)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bento Grid Info Cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Payment Method', style: TextStyle(color: Color(0xFF6E6E6E), fontSize: 11, fontWeight: FontWeight.bold)),
                            Icon(Icons.credit_card, color: Color(0xFFB7122A), size: 16),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text('Online (UPI)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Txn: #09228812', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Settlement Date', style: TextStyle(color: Color(0xFF6E6E6E), fontSize: 11, fontWeight: FontWeight.bold)),
                            Icon(Icons.calendar_today, color: Color(0xFFB7122A), size: 16),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text('24 Oct, 2023', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Batch #B-881', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Invoice Card & Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E5E5)),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TAX INVOICE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                  const SizedBox(height: 4),
                  const Text('COZY Food Logistics Private Limited', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Billed To:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(earningsState.dashboard != null ? 'COZY Partner Restaurant' : 'Restaurant Partner', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB7122A),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.download, color: Colors.white, size: 18),
                    label: const Text('Download PDF Invoice', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Downloading Tax Invoice PDF...')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownRow({
    required IconData icon,
    required String label,
    required String amount,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFB7122A).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFFB7122A), size: 18),
            ),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Color(0xFF5B403F), fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
        Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF271717))),
      ],
    );
  }
}

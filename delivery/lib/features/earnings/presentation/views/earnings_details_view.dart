import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class EarningsDetailsView extends StatelessWidget {
  final Map<String, dynamic> earningItem;

  const EarningsDetailsView({super.key, required this.earningItem});

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(earningItem['amount'].toString()) ?? 0.00;
    final basePay = double.tryParse(earningItem['base_pay'].toString()) ?? 40.00;
    final distanceCharges = double.tryParse(earningItem['distance_charges'].toString()) ?? 0.00;
    final incentives = double.tryParse(earningItem['incentives'].toString()) ?? 0.00;
    final tips = double.tryParse(earningItem['tips'].toString()) ?? 0.00;
    final commission = double.tryParse(earningItem['commission'].toString()) ?? 0.00;
    final tax = double.tryParse(earningItem['tax'].toString()) ?? 0.00;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Order #${earningItem['order_code'] ?? "Details"}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Earnings Value Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFFC81E2A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'TOTAL EARNED',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${amount.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      earningItem['status'] ?? 'Settled',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Itemized Breakdown
            const Text(
              'Earnings Breakdown',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Column(
                children: [
                  _buildBreakdownRow('Base Fare', 'Standard delivery pay', '₹${basePay.toStringAsFixed(2)}', Icons.account_balance_wallet),
                  _buildBreakdownRow('Distance Pay', 'Trip length pay', '₹${distanceCharges.toStringAsFixed(2)}', Icons.navigation_outlined),
                  _buildBreakdownRow('Surge/Incentive', 'Peak time booster', '₹${incentives.toStringAsFixed(2)}', Icons.bolt, isBonus: true),
                  _buildBreakdownRow('Customer Tip', 'Direct tip from customer', '₹${tips.toStringAsFixed(2)}', Icons.volunteer_activism, isBonus: true),
                  _buildBreakdownRow('Admin Commission', 'Service platform fee', '-₹${commission.toStringAsFixed(2)}', Icons.money_off, isDeduction: true),
                  _buildBreakdownRow('TDS/Tax', 'Government tax deduction', '-₹${tax.toStringAsFixed(2)}', Icons.gavel, isDeduction: true),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Order Metadata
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
                  const Text('Order Details', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
                  const SizedBox(height: 12),
                  _buildMetaRow('Date & Time', earningItem['date'] ?? 'N/A'),
                  const SizedBox(height: 8),
                  _buildMetaRow('Payment Method', 'Online Payment'),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(String title, String subtitle, String value, IconData icon, {bool isBonus = false, bool isDeduction = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E5E5), width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isDeduction
                    ? AppColors.error.withValues(alpha: 0.1)
                    : const Color(0xFFF5F5F5),
                child: Icon(
                  icon,
                  color: isDeduction ? AppColors.error : AppColors.primary,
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
              color: isBonus
                  ? const Color(0xFF2E7D32)
                  : (isDeduction ? AppColors.error : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12)),
        Text(val, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

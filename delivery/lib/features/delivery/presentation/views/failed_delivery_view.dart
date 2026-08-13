import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/active_delivery_notifier.dart';

class FailedDeliveryView extends ConsumerStatefulWidget {
  const FailedDeliveryView({super.key});

  @override
  ConsumerState<FailedDeliveryView> createState() => _FailedDeliveryViewState();
}

class _FailedDeliveryViewState extends ConsumerState<FailedDeliveryView> {
  String? _selectedReason;
  bool _isLoading = false;

  final List<String> _reasons = [
    'Customer Not Available',
    'Wrong Address',
    'Order Cancelled',
    'Vehicle Breakdown',
    'Other',
  ];

  void _submit() async {
    if (_selectedReason == null) return;
    setState(() => _isLoading = true);

    final notifier = ref.read(activeDeliveryNotifierProvider.notifier);
    await notifier.failDelivery(_selectedReason!);

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery marked as failed'), backgroundColor: AppColors.error),
      );
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activeDeliveryNotifierProvider);
    final delivery = state.delivery;

    if (delivery == null) return const Scaffold(body: Center(child: Text('No active delivery')));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            ref.read(activeDeliveryNotifierProvider.notifier).updateDeliveryStep('delivery_confirmation');
          },
        ),
        title: const Text(
          'Failed Delivery Reason',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Report Issue',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              const Text(
                'Please select the reason why you couldn\'t deliver this order. This status will be reported to the admin and customer.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 24),

              // Reason selection list
              Expanded(
                child: ListView(
                  children: _reasons.map((reason) {
                    final isSelected = _selectedReason == reason;
                    return InkWell(
                      onTap: () => setState(() => _selectedReason = reason),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : const Color(0xFFE8E8E8),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              reason,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle, color: AppColors.textPrimary, size: 20)
                            else
                              const Icon(Icons.radio_button_unchecked, color: Color(0xFFCCCCCC), size: 20),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _selectedReason == null || _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Submit Reason',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

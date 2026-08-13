import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/config/constants.dart';
import '../providers/registration_provider.dart';
import '../../../core/providers/global_providers.dart';
import '../../common/widgets/primary_button.dart';

class ReviewSubmitScreen extends ConsumerStatefulWidget {
  const ReviewSubmitScreen({super.key});

  @override
  ConsumerState<ReviewSubmitScreen> createState() => _ReviewSubmitScreenState();
}

class _ReviewSubmitScreenState extends ConsumerState<ReviewSubmitScreen> {
  bool _agreedToTerms = false;
  bool _isSubmitting = false;

  void _submit() async {
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Partner Terms of Service to submit.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final success = await ref.read(registrationProvider.notifier).submitRegistration();

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });

    if (success) {
      // Refresh Auth State so the global checker detects the new status
      await ref.read(authProvider.notifier).checkAuthStatus();
      if (!mounted) return;
      context.go('/register/success');
    } else {
      final error = ref.read(registrationProvider).error ?? 'Submission failed. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(registrationProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Restaurant Onboarding'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step 7 of 7',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'Almost there!',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: 7 / 7,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Summary content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Review & Submit',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please review your registration details carefully before final submission.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Info Card
                    _buildSummaryCard(
                      title: 'Restaurant Info',
                      icon: Icons.store_rounded,
                      isDark: isDark,
                      children: [
                        _buildRow('Name', state.name),
                        const SizedBox(height: 8),
                        _buildRow('Cuisine', state.cuisineType),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Branding Preview Card
                    _buildSummaryCard(
                      title: 'Branding Assets',
                      icon: Icons.image_rounded,
                      isDark: isDark,
                      children: [
                        Row(
                          children: [
                            if (state.logoUrl.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CachedNetworkImage(
                                  imageUrl: state.logoUrl.startsWith('http') ? state.logoUrl : '${AppConstants.serverBaseUrl}${state.logoUrl}',
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Brand Identity', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('Logo & cover image successfully uploaded', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Address Card
                    _buildSummaryCard(
                      title: 'Location & Address',
                      icon: Icons.location_on_rounded,
                      isDark: isDark,
                      children: [
                        Text(
                          state.address.isNotEmpty ? state.address : 'No address entered',
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Delivery Radius: ${state.deliveryRadius.toInt()} km',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Bank Details Card
                    _buildSummaryCard(
                      title: 'Bank Details',
                      icon: Icons.account_balance_rounded,
                      isDark: isDark,
                      children: [
                        _buildRow('Account Name', state.bankAccountName),
                        const SizedBox(height: 8),
                        _buildRow('Account Number', '•••• •••• ${state.bankAccountNumber.length > 4 ? state.bankAccountNumber.substring(state.bankAccountNumber.length - 4) : '****'}'),
                        const SizedBox(height: 8),
                        _buildRow('IFSC Code', state.bankIfsc),
                        if (state.bankUpi.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _buildRow('UPI ID', state.bankUpi),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Verification Documents Badge
                    _buildSummaryCard(
                      title: 'Regulatory Documents',
                      icon: Icons.verified_user_rounded,
                      isDark: isDark,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'FSSAI Certificate, GST Certificate verified',
                              style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Agreement Checkbox
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _agreedToTerms,
                            activeColor: AppColors.primary,
                            onChanged: (val) {
                              setState(() {
                                _agreedToTerms = val ?? false;
                              });
                            },
                          ),
                          const Expanded(
                            child: Text(
                              'I certify that the information provided is accurate and I agree to the Partner Terms of Service and Privacy Policy.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          border: Border(top: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
        ),
        child: PrimaryButton(
          text: 'Submit Registration',
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required IconData icon,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

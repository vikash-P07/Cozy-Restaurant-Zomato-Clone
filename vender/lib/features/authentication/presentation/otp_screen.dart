import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/localization/localization_service.dart';
import '../../../core/providers/global_providers.dart';
import '../../common/widgets/otp_field.dart';
import '../../common/widgets/primary_button.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  String _otpCode = '';
  bool _isLoading = false;

  void _verifyOtp() async {
    if (_otpCode.length == 4) {
      setState(() {
        _isLoading = true;
      });

      final currentContext = context;
      final success = await ref.read(authProvider.notifier).verifyOtp(widget.phoneNumber, _otpCode);

      if (!currentContext.mounted) return;
      setState(() {
        _isLoading = false;
      });

      if (success) {
        currentContext.go('/checking-session');
      } else {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          const SnackBar(
            content: Text('Invalid or expired OTP code.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the complete 4-digit code')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = ref.watch(localizationsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Header Logo
                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 64,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 36),

                // Screen Title
                Text(
                  localizations.translate('otp_title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${localizations.translate('otp_subtitle')} (+91 ${widget.phoneNumber})',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 48),

                // Otp Code input blocks
                OtpField(
                  length: 4,
                  onCompleted: (otp) {
                    setState(() {
                      _otpCode = otp;
                    });
                  },
                ),
                const SizedBox(height: 48),

                // Action verification button
                PrimaryButton(
                  text: localizations.translate('verify_proceed'),
                  isLoading: _isLoading,
                  onPressed: _verifyOtp,
                ),
                const SizedBox(height: 24),

                // Resend code trigger link
                 Center(
                  child: TextButton(
                    onPressed: _isLoading ? null : () async {
                      final currentContext = context;
                      final success = await ref.read(authProvider.notifier).sendOtp(widget.phoneNumber);
                      if (!currentContext.mounted) return;
                      if (success) {
                        ScaffoldMessenger.of(currentContext).showSnackBar(
                          const SnackBar(content: Text('OTP sent again!')),
                        );
                      } else {
                        ScaffoldMessenger.of(currentContext).showSnackBar(
                          const SnackBar(content: Text('Failed to resend OTP.'), backgroundColor: AppColors.error),
                        );
                      }
                    },
                    child: Text(
                      localizations.translate('resend_otp'),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

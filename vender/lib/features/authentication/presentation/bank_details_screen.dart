import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/config/constants.dart';
import '../providers/registration_provider.dart';
import '../../common/widgets/primary_button.dart';

class BankDetailsScreen extends ConsumerStatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  ConsumerState<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends ConsumerState<BankDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _holderNameController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _ifscController;
  late TextEditingController _upiController;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(registrationProvider);
    _holderNameController = TextEditingController(text: draft.bankAccountName);
    _bankNameController = TextEditingController(text: '');
    _accountNumberController = TextEditingController(text: draft.bankAccountNumber);
    _ifscController = TextEditingController(text: draft.bankIfsc);
    _upiController = TextEditingController(text: draft.bankUpi);
  }

  @override
  void dispose() {
    _holderNameController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadCheque() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final success = await ref.read(registrationProvider.notifier).uploadDocument('cancelled_cheque', file);

        if (!mounted) return;

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cancelled cheque uploaded successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload cancelled cheque.')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking cheque: $e')),
      );
    }
  }

  void _saveDraft() {
    ref.read(registrationProvider.notifier).updateField(
      bankAccountName: _holderNameController.text,
      bankAccountNumber: _accountNumberController.text,
      bankIfsc: _ifscController.text.toUpperCase(),
      bankUpi: _upiController.text,
      step: 5,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Onboarding draft saved successfully.')),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final state = ref.read(registrationProvider);
      
      // Ensure cancelled cheque is uploaded
      if (state.documentUrls['cancelled_cheque'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload a copy of a Cancelled Cheque to proceed.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      ref.read(registrationProvider.notifier).updateField(
        bankAccountName: _holderNameController.text,
        bankAccountNumber: _accountNumberController.text,
        bankIfsc: _ifscController.text.toUpperCase(),
        bankUpi: _upiController.text,
        step: 6,
      );
      context.push('/register/review');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final registrationState = ref.watch(registrationProvider);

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
                        'Step 6 of 7',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '57% Complete',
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
                      value: 6 / 7,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            
            // Scrollable Forms
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bank Details',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Text Inputs
                      _buildTextField(
                        label: 'Account Holder Name',
                        controller: _holderNameController,
                        placeholder: 'As per bank records',
                        icon: Icons.person_rounded,
                        validator: (v) => v == null || v.isEmpty ? 'Account Holder Name is required' : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Bank Name',
                        controller: _bankNameController,
                        placeholder: 'Search or enter bank name',
                        icon: Icons.account_balance_rounded,
                        validator: (v) => v == null || v.isEmpty ? 'Bank Name is required' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Account Number',
                              controller: _accountNumberController,
                              placeholder: 'Enter account number',
                              icon: Icons.pin_rounded,
                              obscureText: true,
                              validator: (v) => v == null || v.isEmpty ? 'Account Number is required' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              label: 'IFSC Code',
                              controller: _ifscController,
                              placeholder: 'e.g. HDFC0001234',
                              icon: Icons.code_rounded,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'IFSC Code is required';
                                final reg = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
                                if (!reg.hasMatch(v.toUpperCase())) return 'Invalid IFSC Code format';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'UPI ID (Optional)',
                        controller: _upiController,
                        placeholder: 'example@bank',
                        icon: Icons.contactless_rounded,
                      ),
                      const SizedBox(height: 32),

                      // Verification Document Section
                      const Text(
                        'Verification Document',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildChequeUploadBox(registrationState, isDark),
                      const SizedBox(height: 100),
                    ],
                  ),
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
        child: Row(
          children: [
            InkWell(
              onTap: _saveDraft,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.save_rounded, color: AppColors.primary),
                    Text('Save Progress', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                text: 'Continue',
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required IconData icon,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: placeholder,
            prefixIcon: Icon(icon, size: 20, color: Colors.grey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildChequeUploadBox(RegistrationFormState state, bool isDark) {
    final fileUrl = state.documentUrls['cancelled_cheque'];
    final progress = state.uploadProgress['cancelled_cheque'];

    if (fileUrl != null && fileUrl.isNotEmpty) {
      return Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.success, width: 1.5),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: fileUrl.startsWith('http') ? fileUrl : '${AppConstants.serverBaseUrl}$fileUrl',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, color: AppColors.success),
                      SizedBox(width: 8),
                      Text('Cancelled Cheque Copy uploaded', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: InkWell(
                onTap: _pickAndUploadCheque,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.edit, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (progress != null && progress < 1.0) {
      return Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              const SizedBox(height: 12),
              Text('Uploading cancelled cheque copy... ${(progress * 100).toInt()}%'),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: _pickAndUploadCheque,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.bgDark : Colors.grey.shade100,
              ),
              child: const Icon(Icons.upload_file_rounded, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: 8),
            const Text('Upload Cancelled Cheque', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('PDF, JPEG, or PNG (Max 5MB)', style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/registration_provider.dart';
import '../../common/widgets/primary_button.dart';

class LegalDocumentsScreen extends ConsumerStatefulWidget {
  const LegalDocumentsScreen({super.key});

  @override
  ConsumerState<LegalDocumentsScreen> createState() => _LegalDocumentsScreenState();
}

class _LegalDocumentsScreenState extends ConsumerState<LegalDocumentsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fssaiController;
  late TextEditingController _gstController;
  late TextEditingController _panController;

  @override
  void initState() {
    super.initState();
    _fssaiController = TextEditingController(text: '12345678901234'); // sample
    _gstController = TextEditingController();
    _panController = TextEditingController();
  }

  @override
  void dispose() {
    _fssaiController.dispose();
    _gstController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadDocument(String docType) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        
        // Check size limit: max 5MB
        final sizeInMb = await file.length() / (1024 * 1024);
        if (sizeInMb > 5.0) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('File exceeds 5MB limit. Please upload a smaller file.')),
          );
          return;
        }

        // Upload
        final success = await ref.read(registrationProvider.notifier).uploadDocument(docType, file);
        
        if (!mounted) return;
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${docType.replaceAll('_', ' ').toUpperCase()} uploaded successfully.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to upload ${docType.replaceAll('_', ' ')}.')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking file: $e')),
      );
    }
  }

  void _saveDraft() {
    // Basic saving of draft fields
    ref.read(registrationProvider.notifier).updateField(
      step: 3,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Onboarding draft saved successfully.')),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final state = ref.read(registrationProvider);
      
      // Ensure required files are uploaded: FSSAI and GST
      if (state.documentUrls['fssai_license'] == null || state.documentUrls['gst_certificate'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload both FSSAI Certificate and GST Certificate to proceed.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      ref.read(registrationProvider.notifier).updateField(
        step: 4,
      );
      context.push('/register/branding');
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
                        'Step 4 of 7',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '42% Complete',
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
                      value: 4 / 7,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            
            // Scrollable fields
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Legal Documents',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Provide your business identification and regulatory certificates to verify your restaurant\'s authenticity.',
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Text Inputs
                      _buildTextField(
                        label: 'FSSAI Number',
                        controller: _fssaiController,
                        placeholder: '14-digit license number',
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'FSSAI Number is required';
                          if (v.length != 14) return 'FSSAI Number must be 14 digits';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'GST Number',
                        controller: _gstController,
                        placeholder: '15-digit GSTIN (e.g. 22AAAAA0000A1Z5)',
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'GST Number is required';
                          if (v.length != 15) return 'GST Number must be 15 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'PAN (Optional)',
                        controller: _panController,
                        placeholder: '10-character PAN number',
                      ),
                      const SizedBox(height: 28),

                      // Document upload grid
                      const Text(
                        'Upload Certificates',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.1,
                        children: [
                          _buildUploadCard(
                            title: 'FSSAI Certificate',
                            docType: 'fssai_license',
                            state: registrationState,
                            icon: Icons.verified_user_rounded,
                          ),
                          _buildUploadCard(
                            title: 'GST Certificate',
                            docType: 'gst_certificate',
                            state: registrationState,
                            icon: Icons.description_rounded,
                          ),
                          _buildUploadCard(
                            title: 'Owner ID',
                            docType: 'owner_id',
                            state: registrationState,
                            icon: Icons.badge_rounded,
                            subtitle: 'Aadhar, PAN, or Passport',
                          ),
                          _buildUploadCard(
                            title: 'Restaurant License',
                            docType: 'restaurant_license',
                            state: registrationState,
                            icon: Icons.store_rounded,
                            subtitle: 'Municipal License',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Information Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Verification usually takes 24-48 hours once submitted. Ensure all documents are clear and valid.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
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
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          decoration: InputDecoration(
            hintText: placeholder,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadCard({
    required String title,
    required String docType,
    required RegistrationFormState state,
    required IconData icon,
    String? subtitle,
  }) {
    final fileUrl = state.documentUrls[docType];
    final progress = state.uploadProgress[docType];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (fileUrl != null && fileUrl.isNotEmpty) {
      // Completed state
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.success, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: AppColors.success, size: 24),
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Uploaded File',
              style: TextStyle(fontSize: 10, color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => _pickAndUploadDocument(docType),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                  ),
                  child: const Text('Replace', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                ),
                const Icon(Icons.visibility_rounded, size: 16, color: Colors.grey),
              ],
            )
          ],
        ),
      );
    }

    if (progress != null && progress < 1.0) {
      // Uploading state
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: AppColors.primary, size: 24),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 4,
              ),
            ),
          ],
        ),
      );
    }

    // Empty state
    return InkWell(
      onTap: () => _pickAndUploadDocument(docType),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.bgDark : Colors.grey.shade100,
              ),
              child: Icon(Icons.upload_file_rounded, color: isDark ? Colors.grey : Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9, color: Colors.grey),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

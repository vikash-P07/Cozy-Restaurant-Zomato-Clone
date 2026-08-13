import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/profile_notifier.dart';

class BankDetailsView extends ConsumerStatefulWidget {
  const BankDetailsView({super.key});

  @override
  ConsumerState<BankDetailsView> createState() => _BankDetailsViewState();
}

class _BankDetailsViewState extends ConsumerState<BankDetailsView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _holderController;
  late TextEditingController _bankController;
  late TextEditingController _accountNoController;
  late TextEditingController _ifscController;
  late TextEditingController _upiController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Pre-populate if details are already in the system
    // We can fetch from local variables or defaults
    _holderController = TextEditingController();
    _bankController = TextEditingController();
    _accountNoController = TextEditingController();
    _ifscController = TextEditingController();
    _upiController = TextEditingController();
    
    // Attempt to load from database records if any are stored
    _loadExistingBankDetails();
  }

  void _loadExistingBankDetails() async {
    // If notifier has a way or we can mock/load it, let's prefill.
    // For now we set nice defaults or empty form
  }

  @override
  void dispose() {
    _holderController.dispose();
    _bankController.dispose();
    _accountNoController.dispose();
    _ifscController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Bank Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Visual Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8F7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      child: Icon(Icons.account_balance, color: AppColors.primary, size: 24),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Payout Destination', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
                          SizedBox(height: 2),
                          Text('Your weekly earnings will be credited directly to this bank account.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Account Holder Name
              TextFormField(
                controller: _holderController,
                decoration: InputDecoration(
                  labelText: 'Account Holder Name',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter account holder name';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Bank Name
              TextFormField(
                controller: _bankController,
                decoration: InputDecoration(
                  labelText: 'Bank Name',
                  prefixIcon: const Icon(Icons.account_balance_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter bank name';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Account Number
              TextFormField(
                controller: _accountNoController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Account Number',
                  prefixIcon: const Icon(Icons.pin_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter account number';
                  if (value.length < 9 || value.length > 18) {
                    return 'Account number should be between 9 and 18 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // IFSC Code
              TextFormField(
                controller: _ifscController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'IFSC Code',
                  prefixIcon: const Icon(Icons.code_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  hintText: 'e.g. SBIN0002891',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter IFSC code';
                  if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(value.toUpperCase())) {
                    return 'Please enter a valid IFSC code (e.g. SBIN0002891)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // UPI ID (Optional)
              TextFormField(
                controller: _upiController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'UPI ID (Optional)',
                  prefixIcon: const Icon(Icons.payment_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  hintText: 'e.g. name@upi',
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!RegExp(r'^[\w\.\-_]{2,256}@[a-zA-Z]{2,64}$').hasMatch(value)) {
                      return 'Please enter a valid UPI ID (e.g. name@upi)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _loading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => _loading = true);

                          final success = await ref.read(profileNotifierProvider.notifier).updateBankAccount(
                                holderName: _holderController.text.trim(),
                                bankName: _bankController.text.trim(),
                                accountNo: _accountNoController.text.trim(),
                                ifsc: _ifscController.text.trim().toUpperCase(),
                                upiId: _upiController.text.trim().isNotEmpty ? _upiController.text.trim() : null,
                              );

                          setState(() => _loading = false);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Bank details saved successfully!'
                                      : 'Failed to update bank details. Please check constraints.',
                                ),
                                backgroundColor: success ? const Color(0xFF2E7D32) : AppColors.error,
                              ),
                            );
                            if (success) Navigator.pop(context);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Link Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

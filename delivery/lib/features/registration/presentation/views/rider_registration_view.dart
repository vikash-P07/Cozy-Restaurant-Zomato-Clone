import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/logger_service.dart';
import '../state/registration_notifier.dart';

class RiderRegistrationView extends ConsumerStatefulWidget {
  const RiderRegistrationView({super.key});

  @override
  ConsumerState<RiderRegistrationView> createState() => _RiderRegistrationViewState();
}

class _RiderRegistrationViewState extends ConsumerState<RiderRegistrationView> {
  final _picker = ImagePicker();
  
  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final _vehicleNumberController = TextEditingController();
  final _drivingLicenseController = TextEditingController();
  final _aadhaarNumberController = TextEditingController();
  
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _cityController = TextEditingController();
  
  final _bankAccountController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankIfscController = TextEditingController();
  final _emergencyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final draft = ref.read(registrationNotifierProvider);
      _nameController.text = draft.name;
      _emailController.text = draft.email;
      _phoneController.text = draft.phone;
      _passwordController.text = draft.password;
      _vehicleNumberController.text = draft.vehicleNumber;
      _drivingLicenseController.text = draft.drivingLicense;
      _aadhaarNumberController.text = draft.aadhaarNumber;
      _address1Controller.text = draft.addressLine1;
      _address2Controller.text = draft.addressLine2;
      _cityController.text = draft.city;
      _bankAccountController.text = draft.bankAccount;
      _bankNameController.text = draft.bankName;
      _bankIfscController.text = draft.bankIfsc;
      _emergencyController.text = draft.emergencyContact;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _vehicleNumberController.dispose();
    _drivingLicenseController.dispose();
    _aadhaarNumberController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _bankAccountController.dispose();
    _bankNameController.dispose();
    _bankIfscController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, String type) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 50, // Auto compress image by reducing quality to 50%
      );
      if (pickedFile != null) {
        final notifier = ref.read(registrationNotifierProvider.notifier);
        switch (type) {
          case 'profile':
            notifier.updateField(profilePhotoPath: pickedFile.path);
            break;
          case 'selfie':
            notifier.updateField(selfiePath: pickedFile.path);
            break;
          case 'license_front':
            notifier.updateField(licenseFrontPath: pickedFile.path);
            break;
          case 'license_back':
            notifier.updateField(licenseBackPath: pickedFile.path);
            break;
          case 'aadhaar_front':
            notifier.updateField(aadhaarFrontPath: pickedFile.path);
            break;
          case 'aadhaar_back':
            notifier.updateField(aadhaarBackPath: pickedFile.path);
            break;
          case 'rc':
            notifier.updateField(rcPath: pickedFile.path);
            break;
          case 'insurance':
            notifier.updateField(insurancePath: pickedFile.path);
            break;
          case 'puc':
            notifier.updateField(pucPath: pickedFile.path);
            break;
        }
      }
    } catch (e) {
      Logger.error('Image picking error', error: e);
    }
  }

  void _nextStep(RegistrationState state) {
    final notifier = ref.read(registrationNotifierProvider.notifier);
    
    // Save current step data to state
    if (state.currentStep == 0) {
      if (_nameController.text.trim().isEmpty ||
          _emailController.text.trim().isEmpty ||
          _phoneController.text.trim().isEmpty ||
          _passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please complete all basic info fields')),
        );
        return;
      }
      notifier.updateField(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );
    } else if (state.currentStep == 1) {
      if (_aadhaarNumberController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aadhaar number is required')),
        );
        return;
      }
      notifier.updateField(
        vehicleNumber: _vehicleNumberController.text.trim(),
        drivingLicense: _drivingLicenseController.text.trim(),
        aadhaarNumber: _aadhaarNumberController.text.trim(),
      );
    } else if (state.currentStep == 2) {
      if (_address1Controller.text.trim().isEmpty || _cityController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in Address Line 1 and City')),
        );
        return;
      }
      notifier.updateField(
        addressLine1: _address1Controller.text.trim(),
        addressLine2: _address2Controller.text.trim(),
        city: _cityController.text.trim(),
      );
    } else if (state.currentStep == 3) {
      // Document upload validations can be added if required
    } else if (state.currentStep == 4) {
      if (_bankAccountController.text.trim().isEmpty ||
          _bankNameController.text.trim().isEmpty ||
          _bankIfscController.text.trim().isEmpty ||
          _emergencyController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter bank details and emergency contact')),
        );
        return;
      }
      notifier.updateField(
        bankAccount: _bankAccountController.text.trim(),
        bankName: _bankNameController.text.trim(),
        bankIfsc: _bankIfscController.text.trim(),
        emergencyContact: _emergencyController.text.trim(),
      );
    }

    notifier.updateField(currentStep: state.currentStep + 1);
  }

  void _prevStep(RegistrationState state) {
    if (state.currentStep > 0) {
      ref.read(registrationNotifierProvider.notifier).updateField(currentStep: state.currentStep - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrationNotifierProvider);

    // Watch submitting/submitted changes to trigger routing
    ref.listen<RegistrationState>(registrationNotifierProvider, (previous, next) {
      if (next.status == RegistrationStatus.submitted) {
        context.go('/pending-approval');
      } else if (next.status == RegistrationStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message ?? 'Submission failed')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            if (state.currentStep > 0) {
              _prevStep(state);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          'Registration - Step ${state.currentStep + 1} of 7',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: _buildStepContent(state),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(RegistrationState state) {
    switch (state.currentStep) {
      case 0:
        return _buildBasicInfoStep(state);
      case 1:
        return _buildVehicleDetailsStep(state);
      case 2:
        return _buildAddressStep(state);
      case 3:
        return _buildDocumentUploadStep(state);
      case 4:
        return _buildBankDetailsStep(state);
      case 5:
        return _buildSelfieStep(state);
      case 6:
        return _buildReviewStep(state);
      default:
        return Container();
    }
  }

  Widget _buildBasicInfoStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GestureDetector(
            onTap: () => _pickImage(ImageSource.gallery, 'profile'),
            child: CircleAvatar(
              radius: 56,
              backgroundColor: AppColors.background,
              backgroundImage: state.profilePhotoPath != null ? FileImage(File(state.profilePhotoPath!)) : null,
              child: state.profilePhotoPath == null
                  ? const Icon(Icons.add_a_photo, size: 36, color: Colors.white)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Upload Profile Photo',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        const SizedBox(height: 24),
        const Text('Full Name', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.person_outline),
            hintText: 'Enter your full name',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Mobile Number', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.smartphone),
            hintText: '98765 43210',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Email Address', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.mail_outline),
            hintText: 'name@example.com',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.lock_outline),
            hintText: '••••••••',
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => _nextStep(state),
          child: const Text('Next'),
        ),
      ],
    );
  }

  Widget _buildVehicleDetailsStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Vehicle Type', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: state.vehicleType,
          items: const [
            DropdownMenuItem(value: 'bike', child: Text('Motorcycle / Bike')),
            DropdownMenuItem(value: 'scooter', child: Text('Scooter')),
            DropdownMenuItem(value: 'cycle', child: Text('Bicycle')),
          ],
          onChanged: (value) {
            if (value != null) {
              ref.read(registrationNotifierProvider.notifier).updateField(vehicleType: value);
            }
          },
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.directions_bike),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Vehicle Number', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _vehicleNumberController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.pin_outlined),
            hintText: 'e.g. MH 12 AB 1234',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Driving License Number', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _drivingLicenseController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.badge_outlined),
            hintText: 'DL-1420110012345',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Aadhaar Card Number', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _aadhaarNumberController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.fingerprint),
            hintText: '0000 0000 0000',
          ),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _prevStep(state),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _nextStep(state),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () async {
            await ref.read(registrationNotifierProvider.notifier).fetchLocation();
            final updatedState = ref.read(registrationNotifierProvider);
            _address1Controller.text = updatedState.addressLine1;
            _cityController.text = updatedState.city;
          },
          icon: const Icon(Icons.my_location),
          label: const Text('Use Current GPS Location'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
          ),
        ),
        const SizedBox(height: 24),
        const Text('Address Line 1', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _address1Controller,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.location_on_outlined),
            hintText: 'House no, Building, Street name',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Address Line 2', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _address2Controller,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.location_city_outlined),
            hintText: 'Landmark, Locality',
          ),
        ),
        const SizedBox(height: 20),
        const Text('City', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _cityController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.map_outlined),
            hintText: 'e.g. Pune',
          ),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _prevStep(state),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _nextStep(state),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDocumentUploadStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Verification Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        const Text('Upload photos of required ID proofs.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        
        _buildDocumentPickerTile('Driving License (Front)', state.licenseFrontPath, 'license_front'),
        const SizedBox(height: 12),
        _buildDocumentPickerTile('Driving License (Back)', state.licenseBackPath, 'license_back'),
        const SizedBox(height: 12),
        _buildDocumentPickerTile('Aadhaar Card (Front)', state.aadhaarFrontPath, 'aadhaar_front'),
        const SizedBox(height: 12),
        _buildDocumentPickerTile('Aadhaar Card (Back)', state.aadhaarBackPath, 'aadhaar_back'),
        const SizedBox(height: 12),
        _buildDocumentPickerTile('RC Book', state.rcPath, 'rc'),
        const SizedBox(height: 12),
        _buildDocumentPickerTile('Vehicle Insurance', state.insurancePath, 'insurance'),
        const SizedBox(height: 12),
        _buildDocumentPickerTile('PUC Certificate', state.pucPath, 'puc'),
        
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _prevStep(state),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _nextStep(state),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDocumentPickerTile(String title, String? path, String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  path != null ? 'File picked: ${path.split('/').last}' : 'No file chosen',
                  style: TextStyle(color: path != null ? Colors.green : AppColors.textSecondary, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _pickImage(ImageSource.gallery, type),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: AppColors.textPrimary,
            ),
            child: const Text('Pick Photo', style: TextStyle(fontSize: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildBankDetailsStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Bank Account Number', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _bankAccountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            hintText: 'Enter your bank account number',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Bank Name', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _bankNameController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.account_balance),
            hintText: 'e.g. HDFC Bank',
          ),
        ),
        const SizedBox(height: 20),
        const Text('IFSC Code', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _bankIfscController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.qr_code),
            hintText: 'HDFC0000123',
          ),
        ),
        const SizedBox(height: 20),
        const Text('Emergency Contact', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          controller: _emergencyController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.contact_phone_outlined),
            hintText: 'Emergency Contact Mobile Number',
          ),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _prevStep(state),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _nextStep(state),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelfieStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Selfie Verification', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        const Text('We need a selfie verification to match your registration details.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 32),
        Center(
          child: GestureDetector(
            onTap: () => _pickImage(ImageSource.camera, 'selfie'),
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 2),
              ),
              child: state.selfiePath != null
                  ? ClipOval(child: Image.file(File(state.selfiePath!), fit: BoxFit.cover))
                  : const Icon(Icons.camera_alt_outlined, size: 64, color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 48),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _prevStep(state),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _nextStep(state),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewStep(RegistrationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Review and Submit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        const Text('Please verify all details are correct before submitting.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        
        _buildReviewSection('Personal Information', {
          'Name': state.name,
          'Phone': state.phone,
          'Email': state.email,
        }),
        _buildReviewSection('Vehicle details', {
          'Type': state.vehicleType,
          'Number': state.vehicleNumber,
          'DL Number': state.drivingLicense,
          'Aadhaar': state.aadhaarNumber,
        }),
        _buildReviewSection('Address details', {
          'Line 1': state.addressLine1,
          'City': state.city,
        }),
        _buildReviewSection('Bank Info', {
          'Account': state.bankAccount,
          'Bank Name': state.bankName,
          'IFSC': state.bankIfsc,
        }),
        
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _prevStep(state),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: state.status == RegistrationStatus.submitting
                    ? null
                    : () {
                        ref.read(registrationNotifierProvider.notifier).submitRegistration();
                      },
                child: state.status == RegistrationStatus.submitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                      )
                    : const Text('Submit Application'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewSection(String sectionTitle, Map<String, String> values) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sectionTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          ...values.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12)),
                    Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

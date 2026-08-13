import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/logger.dart';
import '../providers/registration_provider.dart';
import '../../common/widgets/primary_button.dart';

class AddressDetailsScreen extends ConsumerStatefulWidget {
  const AddressDetailsScreen({super.key});

  @override
  ConsumerState<AddressDetailsScreen> createState() => _AddressDetailsScreenState();
}

class _AddressDetailsScreenState extends ConsumerState<AddressDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _addressController;
  late TextEditingController _areaController;
  late TextEditingController _cityController;
  late TextEditingController _pincodeController;
  
  double _latitude = 28.6139; // Noida/Delhi default
  double _longitude = 77.2090;
  double _deliveryRadius = 5.0;
  final String _selectedState = 'Uttar Pradesh';
  
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(registrationProvider);
    _addressController = TextEditingController(text: draft.address);
    _areaController = TextEditingController(text: '');
    _cityController = TextEditingController(text: draft.city.isNotEmpty ? draft.city : 'Noida');
    _pincodeController = TextEditingController(text: '');
    if (draft.latitude != 0.0) _latitude = draft.latitude;
    if (draft.longitude != 0.0) _longitude = draft.longitude;
    _deliveryRadius = draft.deliveryRadius;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
        });
        
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: LatLng(_latitude, _longitude), zoom: 16),
          ),
        );

        // Autofill sample address info
        _addressController.text = "Tower B, Galaxy Business Park, Sector 62";
        _areaController.text = "Sector 62";
        _cityController.text = "Noida";
        _pincodeController.text = "201301";
      }
    } catch (e) {
      logger.e('Failed to fetch location: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to get GPS location. Please enter manually.')),
      );
    }
  }

  void _saveDraft() {
    ref.read(registrationProvider.notifier).updateField(
      address: _addressController.text,
      city: _cityController.text,
      latitude: _latitude,
      longitude: _longitude,
      deliveryRadius: _deliveryRadius,
      step: 2,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Onboarding draft saved successfully.')),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ref.read(registrationProvider.notifier).updateField(
        address: '${_addressController.text}, ${_areaController.text}, ${_cityController.text}, $_selectedState',
        city: _cityController.text,
        latitude: _latitude,
        longitude: _longitude,
        deliveryRadius: _deliveryRadius,
        step: 3,
      );
      context.push('/register/documents');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step 3 of 7',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'Restaurant Address',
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
                      value: 3 / 7,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            
            // Main Form Body
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Google Maps Card
                      Container(
                        height: 260,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            children: [
                              GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: LatLng(_latitude, _longitude),
                                  zoom: 14,
                                ),
                                onMapCreated: (controller) => _mapController = controller,
                                markers: {
                                  Marker(
                                    markerId: const MarkerId('current_pos'),
                                    position: LatLng(_latitude, _longitude),
                                  ),
                                },
                                myLocationButtonEnabled: false,
                              ),
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: FloatingActionButton.extended(
                                  onPressed: _getCurrentLocation,
                                  icon: const Icon(Icons.my_location, size: 18),
                                  label: const Text('Current Location', style: TextStyle(fontSize: 12)),
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.primary,
                                  elevation: 4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Form Input Grid
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextField(
                              label: 'Address Line',
                              controller: _addressController,
                              placeholder: 'Shop No, Building Name, Street',
                              validator: (v) => v == null || v.isEmpty ? 'Address is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: 'Area / Locality',
                              controller: _areaController,
                              placeholder: 'e.g. Sector 62',
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    label: 'City',
                                    controller: _cityController,
                                    placeholder: 'Noida',
                                    validator: (v) => v == null || v.isEmpty ? 'City is required' : null,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    label: 'Pincode',
                                    controller: _pincodeController,
                                    placeholder: '201301',
                                    keyboardType: TextInputType.number,
                                    validator: (v) => v == null || v.isEmpty ? 'Pincode is required' : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            
                            // Coordinates Info Block
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.bgDark : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: isDark ? AppColors.borderDark : Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Latitude (Auto-filled)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                        const SizedBox(height: 4),
                                        Text('${_latitude.toStringAsFixed(6)}° N', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Longitude (Auto-filled)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                        const SizedBox(height: 4),
                                        Text('${_longitude.toStringAsFixed(6)}° E', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Delivery Radius Slider
                            const Divider(),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Delivery Radius', style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Maximum distance for delivery', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                                Text(
                                  '${_deliveryRadius.toInt()} km',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: _deliveryRadius,
                              min: 1.0,
                              max: 15.0,
                              divisions: 14,
                              activeColor: AppColors.primary,
                              inactiveColor: Colors.grey.shade300,
                              onChanged: (val) {
                                setState(() {
                                  _deliveryRadius = val;
                                });
                              },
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
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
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
}

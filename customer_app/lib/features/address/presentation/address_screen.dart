import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/data/home_models.dart';
import '../../home/presentation/home_provider.dart';

class AddressScreen extends ConsumerStatefulWidget {
  final bool fromCart;

  const AddressScreen({super.key, required this.fromCart});

  @override
  ConsumerState<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends ConsumerState<AddressScreen> {
  final _addressController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isFetchingLocation = false;
  String? _detectedAddress;
  String _selectedTag = 'Home';

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _instructionsController.dispose();
    _pincodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  // ── GPS Auto-Fetch ───────────────────────────────────────────────────────
  Future<void> _fetchLocation() async {
    if (!mounted) return;
    setState(() => _isFetchingLocation = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _isFetchingLocation = false;
            _detectedAddress = null;
          });
        }
        return;
      }

      Position? position;
      try {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {}

      position ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );

      String detectedText = 'GPS: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      String detectedCity = 'Mumbai';
      String detectedPincode = '400001';

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 5));

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final parts = [
            place.street,
            place.subLocality,
            place.locality,
            place.administrativeArea,
            place.postalCode,
          ].where((s) => s != null && s.isNotEmpty).join(', ');
          if (parts.isNotEmpty) {
            detectedText = parts;
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            detectedCity = place.locality!;
          }
          if (place.postalCode != null && place.postalCode!.isNotEmpty) {
            detectedPincode = place.postalCode!;
          }
        }
      } catch (e) {
        debugPrint('Geocoding error in AddressScreen: $e');
      }

      if (mounted) {
        setState(() {
          _detectedAddress = detectedText;
          _addressController.text = detectedText;
          _cityController.text = detectedCity;
          _pincodeController.text = detectedPincode;
          _isFetchingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeNotifier = ref.read(homeProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Delivery Address'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── GPS Location Card ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.map_pin, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Text('GPS Auto Detect', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _isFetchingLocation ? null : _fetchLocation,
                        icon: _isFetchingLocation
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(LucideIcons.refresh_cw, size: 14),
                        label: Text(_isFetchingLocation ? 'Detecting...' : 'Detect'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                  if (_isFetchingLocation) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 4),
                    const Text('Fetching your GPS location...', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ] else if (_detectedAddress != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(LucideIcons.navigation, size: 14, color: Colors.green),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _detectedAddress!,
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Could not detect location. Please enter address manually or grant location permission.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Address Tag Selection ──────────────────────────────────────
            const Text('Save Address As', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            Row(
              children: ['Home', 'Work', 'Other'].map((tag) {
                final isSelected = _selectedTag == tag;
                IconData icon = LucideIcons.map_pin;
                if (tag == 'Home') icon = LucideIcons.house;
                if (tag == 'Work') icon = LucideIcons.briefcase;

                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: ChoiceChip(
                    avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey),
                    label: Text(tag),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedTag = tag);
                      }
                    },
                    selectedColor: AppColors.primary,
                    disabledColor: Colors.grey.shade100,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // ── Address Input ──────────────────────────────────────────────
            const Text('Full Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            TextField(
              controller: _addressController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter Flat/House No., Building, Area/Street details',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── City & Pincode Row ─────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('City', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _cityController,
                        decoration: InputDecoration(
                          hintText: 'e.g. Mumbai',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pincode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'e.g. 400001',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Special Instructions ───────────────────────────────────────
            const Text('Delivery Instructions (optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            TextField(
              controller: _instructionsController,
              decoration: InputDecoration(
                hintText: 'e.g. Ring bell twice, leave at door...',
                prefixIcon: const Icon(LucideIcons.message_square, color: Colors.grey),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 36),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final addressLine = _addressController.text.trim();
                  final city = _cityController.text.trim();
                  final pincode = _pincodeController.text.trim();

                  if (addressLine.isEmpty || city.isEmpty || pincode.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill all required address fields'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  final fullFormattedAddress = '$addressLine, $city - $pincode';

                  final newAddress = AddressModel(
                    city: city,
                    pincode: pincode,
                    formattedAddress: fullFormattedAddress,
                    latitude: 19.0760, // Default coordinates
                    longitude: 72.8777,
                    tag: _selectedTag,
                  );

                  // Save Address
                  await homeNotifier.addAddress(newAddress);

                  if (!context.mounted) return;

                  if (widget.fromCart) {
                    // Navigate directly to checkout with this new address
                    context.push('/checkout?address=${Uri.encodeComponent(fullFormattedAddress)}&instructions=${Uri.encodeComponent(_instructionsController.text.trim())}');
                  } else {
                    // Just return back to SavedAddressesScreen
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Address saved successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  widget.fromCart ? 'Deliver to this Address' : 'Save Address',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

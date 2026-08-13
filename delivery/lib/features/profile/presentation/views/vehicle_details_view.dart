import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/profile_notifier.dart';

class VehicleDetailsView extends ConsumerWidget {
  const VehicleDetailsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileNotifierProvider);
    final vehicle = state.vehicle;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Vehicle Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Vehicle Icon Header (Bento style)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8F7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    child: Icon(Icons.directions_bike, color: AppColors.primary, size: 36),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Registered Delivery Vehicle',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Warning Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFE699)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFFB78103), size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Critical changes require admin approval before being updated.',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (vehicle == null) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No vehicle linked to this profile.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ] else ...[
              _buildVehicleField('Vehicle Type', vehicle['type'] ?? 'Motorcycle'),
              _buildVehicleField('Brand / Manufacturer', vehicle['brand'] ?? 'Honda'),
              _buildVehicleField('Model Name', vehicle['model'] ?? 'Activa 5G'),
              _buildVehicleField('Vehicle Number Plate', vehicle['number'] ?? 'DL 3C AY 4892'),
              _buildVehicleField('Registration Certificate (RC)', vehicle['rc_number'] ?? 'RC-9912083112'),
              _buildVehicleField('Insurance Status', vehicle['insurance_status'] ?? 'Valid', isStatus: true),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleField(String label, String value, {bool isStatus = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
          if (isStatus)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: value.toLowerCase() == 'valid' ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: TextStyle(
                  color: value.toLowerCase() == 'valid' ? const Color(0xFF2E7D32) : AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            )
          else
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
            ),
        ],
      ),
    );
  }
}

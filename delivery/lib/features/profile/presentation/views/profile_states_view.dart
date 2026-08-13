import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class ProfileStatesView extends StatefulWidget {
  const ProfileStatesView({super.key});

  @override
  State<ProfileStatesView> createState() => _ProfileStatesViewState();
}

class _ProfileStatesViewState extends State<ProfileStatesView> {
  String _activeState = 'skeleton'; // 'skeleton', 'rocket_error'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Profile States Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.white)),
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _activeState = 'skeleton'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'skeleton' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'skeleton' ? Colors.white : AppColors.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Skeleton Loading'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _activeState = 'rocket_error'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'rocket_error' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'rocket_error' ? Colors.white : AppColors.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Rocket Error'),
              ),
            ),
          ],
        ),
      ),
      body: _activeState == 'skeleton'
          ? _buildSkeletonLoading()
          : _buildRocketError(),
    );
  }

  Widget _buildSkeletonLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile Hero Skeleton
          Row(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 20, width: 140, color: const Color(0xFFEEEEEE)),
                    const SizedBox(height: 8),
                    Container(height: 14, width: 80, color: const Color(0xFFEEEEEE)),
                    const SizedBox(height: 8),
                    Container(height: 24, width: 60, color: const Color(0xFFEEEEEE)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 44, decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(12))),
          const SizedBox(height: 24),

          // Bento Card Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0F0F0)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  children: [
                    const CircleAvatar(radius: 16, backgroundColor: Color(0xFFEEEEEE)),
                    const SizedBox(width: 12),
                    Container(height: 14, width: 150, color: const Color(0xFFEEEEEE)),
                  ],
                ),
                Row(
                  children: [
                    const CircleAvatar(radius: 16, backgroundColor: Color(0xFFEEEEEE)),
                    const SizedBox(width: 12),
                    Container(height: 14, width: 180, color: const Color(0xFFEEEEEE)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Two half width skeletons
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Menu Skeletons
          ...List.generate(4, (index) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildRocketError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Rocket glitch icon / image placeholder
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(Icons.rocket_launch, color: AppColors.primary, size: 54),
            ),
            const SizedBox(height: 24),

            const Text(
              'Technical Glitch Detected!',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Our servers encountered a connection drop. Don\'t worry, your verification documents and details are secure.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
            ),
            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry Connection', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

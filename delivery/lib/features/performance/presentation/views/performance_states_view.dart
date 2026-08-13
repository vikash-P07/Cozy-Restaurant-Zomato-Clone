import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class PerformanceStatesView extends StatefulWidget {
  const PerformanceStatesView({super.key});

  @override
  State<PerformanceStatesView> createState() => _PerformanceStatesViewState();
}

class _PerformanceStatesViewState extends State<PerformanceStatesView> {
  String _activeState = 'shimmer_dashboard'; // 'shimmer_dashboard', 'empty_reviews', 'no_internet'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Performance States Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.white)),
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _activeState = 'shimmer_dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'shimmer_dashboard' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'shimmer_dashboard' ? Colors.white : AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Shimmer Load', style: TextStyle(fontSize: 10)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _activeState = 'empty_reviews'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'empty_reviews' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'empty_reviews' ? Colors.white : AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Empty Reviews', style: TextStyle(fontSize: 10)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _activeState = 'no_internet'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'no_internet' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'no_internet' ? Colors.white : AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Offline State', style: TextStyle(fontSize: 10)),
              ),
            ),
          ],
        ),
      ),
      body: _buildActiveState(),
    );
  }

  Widget _buildActiveState() {
    switch (_activeState) {
      case 'shimmer_dashboard':
        return _buildShimmerDashboard();
      case 'empty_reviews':
        return _buildEmptyReviews();
      case 'no_internet':
        return _buildNoInternet();
      default:
        return const SizedBox();
    }
  }

  Widget _buildShimmerDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Rating Shimmer
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 24),

          // Grid Shimmers
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: List.generate(4, (index) => Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
            )),
          ),
          const SizedBox(height: 24),

          // Stats Shimmer
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReviews() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: const Color(0xFFFFF8F7), borderRadius: BorderRadius.circular(48)),
              child: const Icon(Icons.rate_review_outlined, color: AppColors.textPrimary, size: 44),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Reviews Yet',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'You haven\'t received any customer text reviews. Ratings will pop up here once customers leave comments.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoInternet() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: const Color(0xFFFFF5F5), borderRadius: BorderRadius.circular(48)),
              child: const Icon(Icons.wifi_off_outlined, color: AppColors.error, size: 44),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Internet Connection',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your internet connection was interrupted. Please check your data signal and reload your performance stats.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Retry Connection', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class HistoryStatesView extends StatefulWidget {
  const HistoryStatesView({super.key});

  @override
  State<HistoryStatesView> createState() => _HistoryStatesViewState();
}

class _HistoryStatesViewState extends State<HistoryStatesView> {
  String _activeState = 'empty_notifications'; // 'empty_notifications', 'empty_history', 'no_internet'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('History States Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                onPressed: () => setState(() => _activeState = 'empty_notifications'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'empty_notifications' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'empty_notifications' ? Colors.white : AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Empty Notif', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => _activeState = 'empty_history'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeState == 'empty_history' ? AppColors.primary : const Color(0xFFF5F5F5),
                  foregroundColor: _activeState == 'empty_history' ? Colors.white : AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Empty Hist', style: TextStyle(fontSize: 11)),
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
                child: const Text('No Internet', style: TextStyle(fontSize: 11)),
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
      case 'empty_notifications':
        return _buildEmptyNotifications();
      case 'empty_history':
        return _buildEmptyHistory();
      case 'no_internet':
        return _buildNoInternet();
      default:
        return const SizedBox();
    }
  }

  Widget _buildEmptyNotifications() {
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
              child: const Icon(Icons.notifications_off_outlined, color: AppColors.textPrimary, size: 44),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your Inbox is Empty',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'No announcements, requests, or adjustments yet. We\'ll alert you here when stuff happens.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyHistory() {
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
              child: const Icon(Icons.history_toggle_off, color: AppColors.primary, size: 44),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Finished Deliveries',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'You haven\'t completed or cancelled any delivery requests during this selected timeframe.',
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
              'No Network Connection',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your internet connection dropped. Please check your data signal and reload.',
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

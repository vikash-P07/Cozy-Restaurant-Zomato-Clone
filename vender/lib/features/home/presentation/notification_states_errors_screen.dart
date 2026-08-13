import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/notification_providers.dart';

enum NotificationStateMode { empty, loading, error }

class NotificationStatesErrorsScreen extends ConsumerStatefulWidget {
  final NotificationStateMode initialMode;

  const NotificationStatesErrorsScreen({super.key, this.initialMode = NotificationStateMode.empty});

  @override
  ConsumerState<NotificationStatesErrorsScreen> createState() => _NotificationStatesErrorsScreenState();
}

class _NotificationStatesErrorsScreenState extends ConsumerState<NotificationStatesErrorsScreen> {
  late NotificationStateMode _currentMode;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.initialMode;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9E8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildModeChip('Empty State', NotificationStateMode.empty),
                _buildModeChip('Loading State', NotificationStateMode.loading),
                _buildModeChip('Error State', NotificationStateMode.error),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildStateBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip(String label, NotificationStateMode mode) {
    final isSelected = _currentMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _currentMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB7122A) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF5B403F),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStateBody() {
    switch (_currentMode) {
      case NotificationStateMode.empty:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF0EF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_none_rounded, size: 70, color: Color(0xFFB7122A)),
              ),
              const SizedBox(height: 20),
              const Text('No Notifications', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
              const SizedBox(height: 8),
              const Text(
                "We'll notify you when something important happens",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6E6E6E), fontSize: 14),
              ),
            ],
          ),
        );

      case NotificationStateMode.loading:
        return ListView.builder(
          itemCount: 4,
          itemBuilder: (context, index) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(color: Color(0xFFE5E5E5), shape: BoxShape.circle),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, width: 120, color: const Color(0xFFE5E5E5)),
                      const SizedBox(height: 8),
                      Container(height: 12, width: double.infinity, color: const Color(0xFFE5E5E5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

      case NotificationStateMode.error:
        return Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFDAD6).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD32F2F).withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Color(0xFFDB313F)),
                const SizedBox(height: 16),
                const Text('Failed to load notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB7122A),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  onPressed: () {
                    ref.read(notificationStateProvider.notifier).loadNotifications();
                    setState(() => _currentMode = NotificationStateMode.empty);
                  },
                  child: const Text('Retry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
    }
  }
}

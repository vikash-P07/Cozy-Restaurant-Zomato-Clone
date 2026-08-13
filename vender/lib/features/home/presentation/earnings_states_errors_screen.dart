import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/earnings_providers.dart';

enum EarningsStateMode { empty, loading, error }

class EarningsStatesErrorsScreen extends ConsumerStatefulWidget {
  final EarningsStateMode initialMode;

  const EarningsStatesErrorsScreen({super.key, this.initialMode = EarningsStateMode.empty});

  @override
  ConsumerState<EarningsStatesErrorsScreen> createState() => _EarningsStatesErrorsScreenState();
}

class _EarningsStatesErrorsScreenState extends ConsumerState<EarningsStatesErrorsScreen> {
  late EarningsStateMode _currentMode;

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
        title: const Text('Earnings States', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Selector tabs for testing states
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
                _buildModeChip('Empty State', EarningsStateMode.empty),
                _buildModeChip('Loading State', EarningsStateMode.loading),
                _buildModeChip('Error State', EarningsStateMode.error),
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

  Widget _buildModeChip(String label, EarningsStateMode mode) {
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
      case EarningsStateMode.empty:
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
                child: const Icon(Icons.savings, size: 70, color: Color(0xFFB7122A)),
              ),
              const SizedBox(height: 20),
              const Text('No earnings yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Start accepting orders to see your balance grow. Your first payout will appear here once orders are completed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF6E6E6E), fontSize: 13),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB7122A),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('View Orders', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );

      case EarningsStateMode.loading:
        return SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ],
          ),
        );

      case EarningsStateMode.error:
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
                const Icon(Icons.wifi_off, size: 64, color: Color(0xFFDB313F)),
                const SizedBox(height: 16),
                const Text('Failed to load data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                const SizedBox(height: 8),
                const Text(
                  "We're having trouble connecting to our servers. Please check your internet connection and try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF5B403F), fontSize: 12),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE23744),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                  label: const Text('Retry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    ref.read(earningsStateProvider.notifier).loadEarningsData();
                    setState(() => _currentMode = EarningsStateMode.empty);
                  },
                ),
              ],
            ),
          ),
        );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/notification_models.dart';
import '../providers/notification_providers.dart';

class NotificationFiltersSheet extends ConsumerStatefulWidget {
  const NotificationFiltersSheet({super.key});

  @override
  ConsumerState<NotificationFiltersSheet> createState() => _NotificationFiltersSheetState();
}

class _NotificationFiltersSheetState extends ConsumerState<NotificationFiltersSheet> {
  late String _timeRange;
  late String _status;
  late bool _highPriorityOnly;
  late String _category;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(notificationStateProvider).filter;
    _timeRange = filter.timeRange;
    _status = filter.status;
    _highPriorityOnly = filter.highPriorityOnly;
    _category = filter.category;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4BEBC),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Filter Notifications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF271717)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Time Range
            const Text('Time Range', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF5B403F))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['All', 'Today', 'Yesterday', 'Last 7 Days'].map((t) {
                final isSelected = _timeRange == t;
                return ChoiceChip(
                  label: Text(t),
                  selected: isSelected,
                  selectedColor: const Color(0xFFB7122A),
                  labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF271717), fontWeight: FontWeight.bold, fontSize: 12),
                  onSelected: (val) => setState(() => _timeRange = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Status
            const Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF5B403F))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['All', 'Unread', 'Read'].map((s) {
                final isSelected = _status == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: isSelected,
                  selectedColor: const Color(0xFFB7122A),
                  labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF271717), fontWeight: FontWeight.bold, fontSize: 12),
                  onSelected: (val) => setState(() => _status = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Category / Type
            const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF5B403F))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['All', 'Orders', 'Settlements', 'Reviews', 'System'].map((c) {
                final isSelected = _category == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: isSelected,
                  selectedColor: const Color(0xFFB7122A),
                  labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF271717), fontWeight: FontWeight.bold, fontSize: 12),
                  onSelected: (val) => setState(() => _category = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Priority Toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0EF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.priority_high, color: Color(0xFFB7122A)),
                      SizedBox(width: 8),
                      Text('High Priority Only', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF271717))),
                    ],
                  ),
                  Switch(
                    value: _highPriorityOnly,
                    activeThumbColor: const Color(0xFFB7122A),
                    onChanged: (val) => setState(() => _highPriorityOnly = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      setState(() {
                        _timeRange = 'All';
                        _status = 'All';
                        _highPriorityOnly = false;
                        _category = 'All';
                      });
                    },
                    child: const Text('Reset', style: TextStyle(color: Color(0xFF271717), fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB7122A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final newFilter = NotificationFilterModel(
                        timeRange: _timeRange,
                        status: _status,
                        highPriorityOnly: _highPriorityOnly,
                        category: _category,
                      );
                      ref.read(notificationStateProvider.notifier).updateFilter(newFilter);
                      Navigator.pop(context);
                    },
                    child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/history_notifier.dart';

class FiltersSearchView extends ConsumerStatefulWidget {
  const FiltersSearchView({super.key});

  @override
  ConsumerState<FiltersSearchView> createState() => _FiltersSearchViewState();
}

class _FiltersSearchViewState extends ConsumerState<FiltersSearchView> {
  final _searchController = TextEditingController();
  String _selectedDateFilter = 'today';
  String? _selectedStatusFilter;
  DateTimeRange? _customDateRange;

  @override
  void initState() {
    super.initState();
    final state = ref.read(historyNotifierProvider);
    _searchController.text = state.searchQuery;
    _selectedDateFilter = state.activeDateFilter;
    _selectedStatusFilter = state.activeStatusFilter;
    if (state.startDate != null && state.endDate != null && state.activeDateFilter == 'custom') {
      _customDateRange = DateTimeRange(
        start: DateTime.parse(state.startDate!),
        end: DateTime.parse(state.endDate!),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _customDateRange,
      helpText: 'Select Date Range for History',
    );

    if (picked != null) {
      setState(() {
        _customDateRange = picked;
        _selectedDateFilter = 'custom';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search Order ID, Restaurant...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          onChanged: (val) {
            // Live update search query
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Filters
            const Text(
              'FILTER BY STATUS',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatusChip('Completed', 'Completed'),
                const SizedBox(width: 8),
                _buildStatusChip('Cancelled', 'Cancelled'),
                const SizedBox(width: 8),
                _buildStatusChip('Failed', 'Failed'),
              ],
            ),
            const SizedBox(height: 28),

            // Date Filters
            const Text(
              'FILTER BY TIMEFRAME',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(height: 12),
            _buildDateOption('Today', 'today'),
            _buildDateOption('Yesterday', 'yesterday'),
            _buildDateOption('Last 7 Days', 'last_7_days'),
            _buildDateOption('Last 30 Days', 'last_30_days'),
            _buildCustomDateOption(),
            const SizedBox(height: 40),

            // Actions Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        _selectedDateFilter = 'today';
                        _selectedStatusFilter = null;
                        _customDateRange = null;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: Color(0xFFE5E5E5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final notifier = ref.read(historyNotifierProvider.notifier);
                      
                      // Apply search query
                      notifier.updateSearchQuery(_searchController.text.trim());

                      // Apply status filter
                      notifier.updateStatusFilter(_selectedStatusFilter);

                      // Apply date filter
                      if (_selectedDateFilter == 'custom' && _customDateRange != null) {
                        final start = "${_customDateRange!.start.year}-${_customDateRange!.start.month.toString().padLeft(2, '0')}-${_customDateRange!.start.day.toString().padLeft(2, '0')}";
                        final end = "${_customDateRange!.end.year}-${_customDateRange!.end.month.toString().padLeft(2, '0')}-${_customDateRange!.end.day.toString().padLeft(2, '0')}";
                        notifier.updateDateFilter('custom', start: start, end: end);
                      } else {
                        notifier.updateDateFilter(_selectedDateFilter);
                      }

                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, String value) {
    final isSelected = _selectedStatusFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatusFilter = selected ? value : null;
        });
      },
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      side: BorderSide(color: isSelected ? AppColors.primary : const Color(0xFFE5E5E5)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _buildDateOption(String label, String value) {
    final isSelected = _selectedDateFilter == value;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE5E5E5)),
      ),
      child: ListTile(
        onTap: () => setState(() => _selectedDateFilter = value),
        title: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20)
            : const Icon(Icons.circle_outlined, color: Color(0xFFC0C0C0), size: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildCustomDateOption() {
    final isSelected = _selectedDateFilter == 'custom';
    String desc = 'Choose start and end dates';
    if (_customDateRange != null) {
      desc = "${_customDateRange!.start.day}/${_customDateRange!.start.month} - ${_customDateRange!.end.day}/${_customDateRange!.end.month}";
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE5E5E5)),
      ),
      child: ListTile(
        onTap: _selectCustomDateRange,
        title: const Text('Custom Range', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        subtitle: Text(desc, style: const TextStyle(color: AppColors.textPrimary, fontSize: 11)),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20)
            : const Icon(Icons.calendar_month, color: Color(0xFFC0C0C0), size: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

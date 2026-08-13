import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/request_notifier.dart';
import '../widgets/request_card.dart';
import '../widgets/request_empty_state.dart';
import '../widgets/reject_bottom_sheet.dart';

class DeliveryRequestsView extends ConsumerStatefulWidget {
  const DeliveryRequestsView({super.key});

  @override
  ConsumerState<DeliveryRequestsView> createState() => _DeliveryRequestsViewState();
}

class _DeliveryRequestsViewState extends ConsumerState<DeliveryRequestsView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = ref.watch(requestNotifierProvider);
    final filtered = ref.read(requestNotifierProvider.notifier).getFilteredRequests();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: _buildAppBar(context, filtered.length),
      body: _buildBody(context, ref, state, filtered),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, int count) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFFB7122A),
      iconTheme: const IconThemeData(color: Colors.white),
      title: const Row(
        children: [
          Icon(Icons.menu, color: Colors.white),
          SizedBox(width: 16),
          Text(
            'Delivery Requests',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        // Search icon
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () => _showSearchSheet(context),
        ),
        // Filter icon
        IconButton(
          icon: const Icon(Icons.tune, color: Colors.white),
          onPressed: () => _showFilterSheet(context),
        ),
        // Notification bell
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {},
            ),
            if (count > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(color: Color(0xFFB7122A), fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, RequestState state, List<DeliveryRequestModel> filtered) {
    // Loading state
    if (state.status == RequestListStatus.loading) {
      return _buildLoadingState();
    }

    // Error state
    if (state.status == RequestListStatus.error) {
      return _buildErrorState(ref, state);
    }

    // Empty state
    if (filtered.isEmpty) {
      return const RequestEmptyState();
    }

    // Requests list
    return RefreshIndicator(
      onRefresh: () => ref.read(requestNotifierProvider.notifier).fetchRequests(),
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Count line — "Ready to roll? 4 New requests found"
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Ready to roll? ${filtered.length} New request${filtered.length != 1 ? "s" : ""} found',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ...filtered.map((request) => RequestCard(
            request: request,
            onAccept: () => _onAccept(context, ref, request),
            onReject: () => _onReject(context, ref, request),
            onTap: () {
              ref.read(requestNotifierProvider.notifier).selectRequest(request);
              context.push('/request-details');
            },
          )),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Loading requests...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(WidgetRef ref, RequestState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off, size: 48, color: AppColors.error),
            ),
            const SizedBox(height: 20),
            const Text(
              'Connection Error',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              state.errorMessage ?? 'Unable to fetch delivery requests.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.read(requestNotifierProvider.notifier).fetchRequests(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onAccept(BuildContext context, WidgetRef ref, DeliveryRequestModel request) async {
    final success = await ref.read(requestNotifierProvider.notifier).acceptRequest(request.id);
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Request accepted! Proceed to pickup.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      context.go('/active-delivery');
    } else if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Request no longer available.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _onReject(BuildContext context, WidgetRef ref, DeliveryRequestModel request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RejectBottomSheet(
        requestId: request.id,
        onRejected: () {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Request rejected')),
            );
          }
        },
      ),
    );
  }

  void _showSearchSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 24, left: 16, right: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Search Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              onChanged: (val) => ref.read(requestNotifierProvider.notifier).updateSearchQuery(val),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                hintText: 'Restaurant, area, or order ID...',
                filled: true,
                fillColor: const Color(0xFFF9F9F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final filters = ['Nearby', 'Highest Earnings', 'Shortest Distance', 'Newest'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final state = ref.read(requestNotifierProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filter By', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filters.map((f) {
                    final isSelected = state.selectedFilter == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: isSelected,
                      onSelected: (_) {
                        ref.read(requestNotifierProvider.notifier).updateFilter(f);
                        Navigator.pop(ctx);
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: const Color(0xFFF9F9F9),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/reviews_providers.dart';
import '../data/models/reviews_models.dart';

class ReviewsDashboardScreen extends ConsumerStatefulWidget {
  const ReviewsDashboardScreen({super.key});

  @override
  ConsumerState<ReviewsDashboardScreen> createState() => _ReviewsDashboardScreenState();
}

class _ReviewsDashboardScreenState extends ConsumerState<ReviewsDashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _replyController = TextEditingController();
  final TextEditingController _reportController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(reviewsStateProvider.notifier).loadNextPage();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _replyController.dispose();
    _reportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewsState = ref.watch(reviewsStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (reviewsState.isLoading && reviewsState.reviews.isEmpty) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (reviewsState.errorMessage != null && reviewsState.reviews.isEmpty) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.wifi_off, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(reviewsState.errorMessage!, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => ref.read(reviewsStateProvider.notifier).loadInitialReviews(),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      );
    }

    final analytics = reviewsState.analytics;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Reviews & Ratings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(reviewsStateProvider.notifier).loadInitialReviews(),
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: reviewsState.reviews.length + 1 + (reviewsState.isLoading ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (analytics != null) ...[
                    _buildSummaryCard(analytics, isDark),
                    const SizedBox(height: 24),
                  ],
                  const Text(
                    'All Reviews',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            }

            if (index == reviewsState.reviews.length + 1) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              );
            }

            final review = reviewsState.reviews[index - 1];
            return _buildReviewItem(review, isDark);
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ReviewsAnalyticsModel analytics, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Text(
                      '${analytics.overallRating}',
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.amber),
                    ),
                    const Text('Overall Rating', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('${analytics.totalReviews} Reviews', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
              ),
              Container(width: 1, height: 80, color: Colors.grey.withValues(alpha: 0.3)),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Column(
                    children: [
                      _buildBreakdownRow('Food', analytics.foodRating),
                      _buildBreakdownRow('Delivery', analytics.deliveryRating),
                      _buildBreakdownRow('Packaging', analytics.packagingRating),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, double rating) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 14),
              const SizedBox(width: 4),
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(ReviewModel r, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(r.customerName[0], style: const TextStyle(color: AppColors.primary)),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Order: ${r.orderCode}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text('${r.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (r.comment != null && r.comment!.isNotEmpty) ...[
              Text(r.comment!),
              const SizedBox(height: 12),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(r.createdAt.split(' ')[0], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Row(
                  children: [
                    TextButton.icon(
                      icon: const Icon(LucideIcons.flag, size: 14, color: AppColors.error),
                      label: const Text('Report', style: TextStyle(color: AppColors.error, fontSize: 12)),
                      onPressed: () => _showReportDialog(r.id),
                    ),
                    if (r.reply == null)
                      TextButton.icon(
                        icon: const Icon(LucideIcons.message_square, size: 14, color: AppColors.primary),
                        label: const Text('Reply', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                        onPressed: () => _showReplyDialog(r.id),
                      ),
                  ],
                ),
              ],
            ),
            if (r.reply != null) ...[
              const Divider(),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(LucideIcons.corner_down_right, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Reply', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(r.reply!.reply),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showReplyDialog(int reviewId) {
    _replyController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reply to Review'),
        content: TextField(
          controller: _replyController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter your response...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              if (_replyController.text.trim().isEmpty) return;
              Navigator.pop(context);
              try {
                await ref.read(reviewsStateProvider.notifier).replyToReview(reviewId, _replyController.text.trim());
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reply submitted successfully')),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to submit reply: $e')),
                );
              }
            },
            child: const Text('Submit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(int reviewId) {
    _reportController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Review'),
        content: TextField(
          controller: _reportController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Reason for reporting...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              if (_reportController.text.trim().isEmpty) return;
              Navigator.pop(context);
              try {
                await ref.read(reviewsStateProvider.notifier).reportReview(reviewId, _reportController.text.trim());
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Review reported successfully to Administrator')),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to report review: $e')),
                );
              }
            },
            child: const Text('Report', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/reviews_models.dart';
import '../data/repositories/reviews_repository.dart';

class ReviewsState {
  final List<ReviewModel> reviews;
  final ReviewsAnalyticsModel? analytics;
  final bool isLoading;
  final String? errorMessage;
  final int page;
  final bool hasReachedMax;

  ReviewsState({
    required this.reviews,
    this.analytics,
    required this.isLoading,
    this.errorMessage,
    required this.page,
    required this.hasReachedMax,
  });

  ReviewsState.initial()
      : reviews = const [],
        analytics = null,
        isLoading = true,
        errorMessage = null,
        page = 1,
        hasReachedMax = false;

  ReviewsState copyWith({
    List<ReviewModel>? reviews,
    ReviewsAnalyticsModel? analytics,
    bool? isLoading,
    String? errorMessage,
    int? page,
    bool? hasReachedMax,
    bool clearError = false,
  }) {
    return ReviewsState(
      reviews: reviews ?? this.reviews,
      analytics: analytics ?? this.analytics,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class ReviewsNotifier extends StateNotifier<ReviewsState> {
  final ReviewsRepository _repository;

  ReviewsNotifier(this._repository) : super(ReviewsState.initial()) {
    loadInitialReviews();
  }

  Future<void> loadInitialReviews() async {
    state = state.copyWith(isLoading: true, clearError: true, page: 1, hasReachedMax: false);
    try {
      final reviews = await _repository.getReviews(page: 1);
      final analytics = await _repository.getReviewsAnalytics();

      state = ReviewsState(
        reviews: reviews,
        analytics: analytics,
        isLoading: false,
        page: 1,
        hasReachedMax: reviews.length < 15,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load reviews. Tap Retry.',
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.hasReachedMax || state.isLoading) return;

    final nextPage = state.page + 1;
    try {
      final nextReviews = await _repository.getReviews(page: nextPage);
      if (nextReviews.isEmpty) {
        state = state.copyWith(hasReachedMax: true);
      } else {
        state = state.copyWith(
          reviews: [...state.reviews, ...nextReviews],
          page: nextPage,
          hasReachedMax: nextReviews.length < 15,
        );
      }
    } catch (_) {}
  }

  Future<void> replyToReview(int reviewId, String reply) async {
    try {
      await _repository.submitReply(reviewId, reply);
      await loadInitialReviews(); // refresh reviews to show reply instantly
    } catch (e) {
      rethrow;
    }
  }

  Future<void> reportReview(int reviewId, String reason) async {
    try {
      await _repository.reportReview(reviewId, reason);
    } catch (e) {
      rethrow;
    }
  }
}

final reviewsStateProvider = StateNotifierProvider<ReviewsNotifier, ReviewsState>((ref) {
  final repo = ref.watch(reviewsRepositoryProvider);
  return ReviewsNotifier(repo);
});

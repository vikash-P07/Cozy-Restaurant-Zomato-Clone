import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/network/dio_client.dart';
import '../../../../core/utils/logger.dart';
import '../models/reviews_models.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ReviewsRepository(dio);
});

class ReviewsRepository {
  final Dio _dio;

  ReviewsRepository(this._dio);

  /// Fetch Reviews List with filters
  Future<List<ReviewModel>> getReviews({
    int page = 1,
    double? rating,
    String? startDate,
    String? endDate,
    bool? photoReviews,
    bool? replied,
  }) async {
    try {
      final Map<String, dynamic> params = {'page': page};
      if (rating != null) params['rating'] = rating;
      if (startDate != null) params['start_date'] = startDate;
      if (endDate != null) params['end_date'] = endDate;
      if (photoReviews != null) params['photo_reviews'] = photoReviews;
      if (replied != null) params['replied'] = replied;

      final response = await _dio.get('/restaurant/reviews', queryParameters: params);
      if (response.data['success'] == true) {
        final List list = response.data['data']['items'] ?? [];
        return list.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      logger.e('Failed to fetch reviews: $e');
      rethrow;
    }
  }

  /// Fetch Reviews Analytics
  Future<ReviewsAnalyticsModel?> getReviewsAnalytics() async {
    try {
      final response = await _dio.get('/restaurant/reviews/analytics');
      if (response.data['success'] == true) {
        return ReviewsAnalyticsModel.fromJson(response.data['data']);
      }
    } catch (e) {
      logger.e('Failed to fetch reviews analytics: $e');
      rethrow;
    }
    return null;
  }

  /// Submit reply to a review
  Future<void> submitReply(int reviewId, String reply) async {
    await _dio.post('/restaurant/reviews/$reviewId/reply', data: {'reply': reply});
  }

  /// Report a review
  Future<void> reportReview(int reviewId, String reason) async {
    await _dio.post('/restaurant/reviews/$reviewId/report', data: {'reason': reason});
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class PerformanceRepository {
  final DioClient _dioClient;

  PerformanceRepository(this._dioClient);

  Future<Response> getPerformanceStats() async {
    try {
      final response = await _dioClient.dio.get('/rider/performance');
      return response;
    } on DioException catch (e) {
      Logger.error('PerformanceRepository getPerformanceStats error', error: e);
      rethrow;
    }
  }

  Future<Response> getRatingsBreakdown() async {
    try {
      final response = await _dioClient.dio.get('/rider/ratings');
      return response;
    } on DioException catch (e) {
      Logger.error('PerformanceRepository getRatingsBreakdown error', error: e);
      rethrow;
    }
  }

  Future<Response> getAchievements() async {
    try {
      final response = await _dioClient.dio.get('/rider/achievements');
      return response;
    } on DioException catch (e) {
      Logger.error('PerformanceRepository getAchievements error', error: e);
      rethrow;
    }
  }

  Future<Response> getRewards() async {
    try {
      final response = await _dioClient.dio.get('/rider/rewards');
      return response;
    } on DioException catch (e) {
      Logger.error('PerformanceRepository getRewards error', error: e);
      rethrow;
    }
  }

  Future<Response> getChartStatistics(String type) async {
    try {
      final response = await _dioClient.dio.get('/rider/statistics', queryParameters: {
        'type': type,
      });
      return response;
    } on DioException catch (e) {
      Logger.error('PerformanceRepository getChartStatistics error', error: e);
      rethrow;
    }
  }

  Future<Response> reportReview(int reviewId, String reason) async {
    try {
      final response = await _dioClient.dio.post('/rider/report-review', data: {
        'review_id': reviewId,
        'reason': reason,
      });
      return response;
    } on DioException catch (e) {
      Logger.error('PerformanceRepository reportReview error', error: e);
      rethrow;
    }
  }
}

final performanceRepositoryProvider = Provider<PerformanceRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return PerformanceRepository(dioClient);
});

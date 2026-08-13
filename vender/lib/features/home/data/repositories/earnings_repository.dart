import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/constants.dart';
import '../../../../core/services/network/dio_client.dart';
import '../../../../core/utils/logger.dart';
import '../models/earnings_models.dart';

final earningsRepositoryProvider = Provider<EarningsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return EarningsRepository(dio);
});

class EarningsRepository {
  final Dio _dio;

  EarningsRepository(this._dio);

  String _getCacheKey(String suffix) => 'earnings_cache_$suffix';

  /// Get Earnings Dashboard Metrics
  Future<EarningsDashboardModel> getEarningsDashboard() async {
    final response = await _dio.get('/restaurant/earnings/dashboard');
    if (response.data['success'] == true) {
      final dashboard = EarningsDashboardModel.fromJson(response.data['data']);
      final box = await Hive.openBox(AppConstants.cacheBoxName);
      await box.put(_getCacheKey('dashboard'), jsonEncode(response.data['data']));
      return dashboard;
    }
    throw Exception('Failed to fetch earnings dashboard');
  }

  /// Get Settlement History
  Future<List<SettlementModel>> getSettlements() async {
    final response = await _dio.get('/restaurant/settlements');
    if (response.data['success'] == true) {
      final List list = response.data['data']['settlements'] ?? [];
      final settlements = list.map((e) => SettlementModel.fromJson(e as Map<String, dynamic>)).toList();
      
      final box = await Hive.openBox(AppConstants.cacheBoxName);
      await box.put(_getCacheKey('settlements'), jsonEncode(response.data['data']['settlements']));
      
      return settlements;
    }
    return [];
  }

  /// Get Transaction History (paginated)
  Future<List<EarningsTransactionModel>> getTransactions({int page = 1}) async {
    try {
      final response = await _dio.get('/restaurant/transactions', queryParameters: {'page': page});
      if (response.data['success'] == true) {
        final List list = response.data['data']['items'] ?? [];
        return list.map((e) => EarningsTransactionModel.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      logger.e('Failed to fetch transactions: $e');
    }
    return [];
  }

  /// Get Commission settings
  Future<CommissionModel> getCommissionSettings() async {
    final response = await _dio.get('/restaurant/commission');
    return CommissionModel.fromJson(response.data['data']);
  }

  /// Initiate a bank transfer
  Future<String> transferToBank(double amount) async {
    final response = await _dio.post('/restaurant/earnings/transfer', data: {'amount': amount});
    return response.data['message'] ?? 'Transfer initiated successfully!';
  }
}

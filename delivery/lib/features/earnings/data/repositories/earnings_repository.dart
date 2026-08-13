import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class EarningsRepository {
  final DioClient _dioClient;

  EarningsRepository(this._dioClient);

  Future<Response> getEarningsDashboard() async {
    try {
      final response = await _dioClient.dio.get('/rider/earnings/dashboard');
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getEarningsDashboard error', error: e);
      rethrow;
    }
  }

  Future<Response> getEarningsHistory({int page = 1, int limit = 15}) async {
    try {
      final response = await _dioClient.dio.get(
        '/rider/earnings/history',
        queryParameters: {'page': page, 'limit': limit},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getEarningsHistory error', error: e);
      rethrow;
    }
  }

  Future<Response> getWallet() async {
    try {
      final response = await _dioClient.dio.get('/rider/wallet');
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getWallet error', error: e);
      rethrow;
    }
  }

  Future<Response> getWalletTransactions({int page = 1, int limit = 15, String? type}) async {
    try {
      final Map<String, dynamic> queryParams = {'page': page, 'limit': limit};
      if (type != null) {
        queryParams['type'] = type;
      }
      final response = await _dioClient.dio.get(
        '/rider/wallet/transactions',
        queryParameters: queryParams,
      );
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getWalletTransactions error', error: e);
      rethrow;
    }
  }

  Future<Response> getSettlements() async {
    try {
      final response = await _dioClient.dio.get('/rider/settlements');
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getSettlements error', error: e);
      rethrow;
    }
  }

  Future<Response> getIncentives() async {
    try {
      final response = await _dioClient.dio.get('/rider/incentives');
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getIncentives error', error: e);
      rethrow;
    }
  }

  Future<Response> withdrawFunds(double amount) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/wallet/withdraw',
        data: {'amount': amount},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository withdrawFunds error', error: e);
      rethrow;
    }
  }

  Future<Response> getWithdrawalHistory() async {
    try {
      final response = await _dioClient.dio.get('/rider/withdrawal-history');
      return response;
    } on DioException catch (e) {
      Logger.error('EarningsRepository getWithdrawalHistory error', error: e);
      rethrow;
    }
  }
}

final earningsRepositoryProvider = Provider<EarningsRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return EarningsRepository(dioClient);
});

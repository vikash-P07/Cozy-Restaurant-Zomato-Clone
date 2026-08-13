import '../../../core/network/dio_client.dart';
import 'wallet_models.dart';

class WalletRepository {
  final DioClient _dioClient;

  WalletRepository(this._dioClient);

  Future<WalletSummaryModel> getWalletSummary(int userId) async {
    final response = await _dioClient.get('/customer/wallet/summary');
    return WalletSummaryModel.fromJson(response.data['data']);
  }

  Future<List<TransactionRecordModel>> getTransactions() async {
    final response = await _dioClient.get('/customer/wallet/transactions');
    final list = response.data['data'] as List<dynamic>;
    return list.map((e) => TransactionRecordModel.fromJson(e)).toList();
  }

  Future<void> addMoney(double amount) async {
    try {
      await _dioClient.post('/customer/wallet/add-money', data: {'amount': amount});
    } catch (_) {}
  }
}

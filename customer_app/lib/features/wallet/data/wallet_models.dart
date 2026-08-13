class WalletSummaryModel {
  final double balance;
  final double pendingRefunds;
  final double cashbackBalance;
  final int loyaltyPoints;
  final double giftCardBalance;

  WalletSummaryModel({
    required this.balance,
    required this.pendingRefunds,
    required this.cashbackBalance,
    required this.loyaltyPoints,
    required this.giftCardBalance,
  });

  factory WalletSummaryModel.fromJson(Map<String, dynamic> json) {
    return WalletSummaryModel(
      balance: double.tryParse((json['balance'] ?? json['wallet_balance'])?.toString() ?? '0.0') ?? 0.0,
      pendingRefunds: double.tryParse((json['pending_refunds'] ?? json['pendingRefunds'])?.toString() ?? '0.0') ?? 0.0,
      cashbackBalance: double.tryParse((json['cashback_balance'] ?? json['cashbackBalance'])?.toString() ?? '0.0') ?? 0.0,
      loyaltyPoints: (json['loyalty_points'] ?? json['loyaltyPoints']) as int? ?? 0,
      giftCardBalance: double.tryParse((json['gift_card_balance'] ?? json['giftCardBalance'])?.toString() ?? '0.0') ?? 0.0,
    );
  }
}

class TransactionRecordModel {
  final String id;
  final double amount;
  final String type; // credit, debit, refund, cashback
  final String description;
  final DateTime createdAt;
  final String status;

  TransactionRecordModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    required this.createdAt,
    required this.status,
  });

  factory TransactionRecordModel.fromJson(Map<String, dynamic> json) {
    return TransactionRecordModel(
      id: json['id'] as String? ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0,
      type: json['type'] as String? ?? 'debit',
      description: json['description'] as String? ?? '',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      status: json['status'] as String? ?? 'completed',
    );
  }
}

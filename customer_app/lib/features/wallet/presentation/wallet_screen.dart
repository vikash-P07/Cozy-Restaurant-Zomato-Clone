import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import 'wallet_provider.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _addMoney() {
    final amt = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amt > 0) {
      ref.read(walletProvider.notifier).depositMoney(amt);
      _amountController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('₹${amt.toStringAsFixed(0)} added to COZY Wallet!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(walletProvider);
    final notifier = ref.read(walletProvider.notifier);
    final summary = state.summary;

    final filtered = state.transactions.where((t) {
      final matchesFilter = state.selectedFilter == 'All' || t.type.toLowerCase() == state.selectedFilter.toLowerCase();
      final matchesSearch = state.searchQuery.isEmpty ||
          t.id.toLowerCase().contains(state.searchQuery.toLowerCase()) ||
          t.description.toLowerCase().contains(state.searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('COZY Wallet'),
      ),
      body: state.isLoading && summary == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Balance Summary Card Grid
                  if (summary != null) ...[
                    Card(
                      color: AppColors.primary,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Available Balance', style: TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 8),
                            Text('₹${summary.balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildSummaryText('Cashback: ₹${summary.cashbackBalance.toStringAsFixed(0)}'),
                                _buildSummaryText('Loyalty Points: ${summary.loyaltyPoints}'),
                                _buildSummaryText('Gift Card: ₹${summary.giftCardBalance.toStringAsFixed(0)}'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 2. Add Money Module
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Add Money to Wallet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter amount (₹)',
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: _addMoney,
                                style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
                                child: const Text('Add'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [100.0, 500.0, 1000.0].map((quickAmt) {
                              return ActionChip(
                                label: Text('+₹${quickAmt.toStringAsFixed(0)}'),
                                onPressed: () {
                                  _amountController.text = quickAmt.toStringAsFixed(0);
                                },
                              );
                            }).toList(),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Transactions Search & Filters
                  const Text('Transaction History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  TextField(
                    onChanged: notifier.updateSearch,
                    decoration: const InputDecoration(
                      hintText: 'Search by Transaction ID / details...',
                      prefixIcon: Icon(LucideIcons.search, size: 18),
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['All', 'Credit', 'Debit', 'Cashback'].map((filter) {
                        final isSelected = state.selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(filter),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) notifier.updateFilter(filter);
                            },
                            selectedColor: AppColors.primary.withValues(alpha: 0.15),
                            labelStyle: TextStyle(
                              color: isSelected ? AppColors.primary : Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Ledger list
                  filtered.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 32.0),
                            child: Text('No transactions match filters'),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final isCredit = item.type == 'credit' || item.type == 'cashback';
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isCredit
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.red.withValues(alpha: 0.1),
                                  child: Icon(
                                    isCredit ? LucideIcons.arrow_down_left : LucideIcons.arrow_up_right,
                                    color: isCredit ? Colors.green : Colors.red,
                                    size: 18,
                                  ),
                                ),
                                title: Text(item.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                subtitle: Text(item.id, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                trailing: Text(
                                  '${isCredit ? '+' : '-'}₹${item.amount.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isCredit ? Colors.green : Colors.red,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryText(String txt) {
    return Text(txt, style: const TextStyle(color: Colors.white70, fontSize: 11));
  }
}

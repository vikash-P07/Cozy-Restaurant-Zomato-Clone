import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

enum PaymentView { selectMethod, processing, success, failed }

class PaymentScreen extends StatefulWidget {
  final int orderId;
  final double amount;

  const PaymentScreen({
    super.key,
    required this.orderId,
    required this.amount,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentView _currentView = PaymentView.selectMethod;
  String _selectedMethod = 'UPI';

  void _startPaymentSimulation() async {
    setState(() {
      _currentView = PaymentView.processing;
    });

    // Simulate Payment gateway delay (Razorpay SDK checkout popup simulation)
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // 90% chance of success, 10% chance of fail for robust demonstration
    final success = DateTime.now().millisecond % 10 != 0;

    setState(() {
      _currentView = success ? PaymentView.success : PaymentView.failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Disable Back button during processing to prevent navigation issues
    return PopScope(
      canPop: _currentView != PaymentView.processing,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_currentView == PaymentView.success ? 'Payment Success' : 'Secure Payment'),
          automaticallyImplyLeading: _currentView != PaymentView.processing,
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentView) {
      case PaymentView.selectMethod:
        return _buildSelectMethodView();
      case PaymentView.processing:
        return _buildProcessingView();
      case PaymentView.success:
        return _buildSuccessView();
      case PaymentView.failed:
        return _buildFailedView();
    }
  }

  Widget _buildSelectMethodView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Order summary details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('Order #${widget.orderId}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text('₹${widget.amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  const Text('Amount Payable', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text('Select Payment Option', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                _buildMethodTile('UPI (Google Pay, PhonePe)', 'UPI', LucideIcons.smartphone),
                const Divider(height: 1),
                _buildMethodTile('Credit / Debit Card', 'CARD', LucideIcons.credit_card),
                const Divider(height: 1),
                _buildMethodTile('Net Banking', 'NET_BANKING', LucideIcons.landmark),
                const Divider(height: 1),
                _buildMethodTile('Razorpay Wallet', 'WALLET', LucideIcons.wallet),
              ],
            ),
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: _startPaymentSimulation,
            child: Text('Pay Now (₹${widget.amount.toStringAsFixed(0)})'),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTile(String title, String method, IconData icon) {
    final isSelected = _selectedMethod == method;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.primary : Colors.grey, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      trailing: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: isSelected ? AppColors.primary : Colors.grey,
        size: 18,
      ),
      onTap: () {
        setState(() {
          _selectedMethod = method;
        });
      },
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 4),
            const SizedBox(height: 24),
            const Text('Processing Payment...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Please do not press back button or close the app while we complete your transaction.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    final now = DateTime.now();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.green,
              child: Icon(Icons.check, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 24),
            const Text('Payment Successful!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 32),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildReceiptRow('Transaction ID', 'TXN${now.millisecondsSinceEpoch.toString().substring(5)}'),
                    _buildReceiptRow('Payment ID', 'PAY${now.microsecondsSinceEpoch.toString().substring(8)}'),
                    _buildReceiptRow('Order Reference', '#${widget.orderId}'),
                    _buildReceiptRow('Amount Paid', '₹${widget.amount.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),

            ElevatedButton(
              onPressed: () {
                context.go('/tracking/${widget.orderId}?amount=${widget.amount}');
              },
              child: const Text('Track Live Location'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.error,
              child: Icon(Icons.close, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 24),
            const Text('Payment Failed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.error)),
            const SizedBox(height: 8),
            const Text('The transaction was declined by your bank.', style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 48),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  _currentView = PaymentView.selectMethod;
                });
              },
              child: const Text('Retry Payment'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

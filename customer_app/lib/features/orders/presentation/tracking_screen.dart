import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../data/order_model.dart';
import 'orders_provider.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  final int orderId;
  final double amount;

  const TrackingScreen({
    super.key,
    required this.orderId,
    required this.amount,
  });

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  int _currentStep = 0; // -1: Cancelled, 0: Placed, 1: Preparing, 2: Out for Delivery, 3: Delivered
  OrderModel? _orderDetail;
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _pollTimer;

  final List<Map<String, dynamic>> _chatMessages = [
    {'sender': 'driver', 'text': 'I have picked up your order and I am on the way!'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
    // Poll every 5 seconds for status updates
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchOrderDetails(silent: true));
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchOrderDetails({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final order = await ref.read(ordersProvider.notifier).getOrderDetail(widget.orderId);
      if (order != null && mounted) {
        setState(() {
          _orderDetail = order;
          _isLoading = false;
        });
        _mapOrderStatus(order.status);
      } else if (mounted && !silent) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Could not fetch order details";
        });
      }
    } catch (e) {
      if (mounted && !silent) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _mapOrderStatus(String status) {
    final s = status.trim().toLowerCase();
    int step = 0;
    if (s == 'pending' || s == 'restaurant accepted' || s == 'accepted') {
      step = 0;
    } else if (s == 'preparing' || s == 'ready for pickup' || s == 'ready' || s == 'assigned to driver' || s == 'assigned') {
      step = 1;
    } else if (s == 'picked up' || s == 'on the way' || s == 'out for delivery') {
      step = 2;
    } else if (s == 'delivered') {
      step = 3;
      _pollTimer?.cancel();
      // Auto redirect to review after 10 seconds of delivery
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted) {
          context.go('/review/${widget.orderId}');
        }
      });
    } else if (s == 'cancelled' || s == 'rejected' || s == 'refunded') {
      step = -1;
      _pollTimer?.cancel();
    }
    setState(() {
      _currentStep = step;
    });
  }

  String _getETA() {
    if (_orderDetail?.eta != null && _orderDetail!.eta!.isNotEmpty) {
      return _orderDetail!.eta!;
    }
    switch (_currentStep) {
      case 0:
        return '35 Mins';
      case 1:
        return '25 Mins';
      case 2:
        return '10 Mins';
      case 3:
        return 'Delivered';
      case -1:
      default:
        return 'Cancelled';
    }
  }

  double _getDriverX() {
    switch (_currentStep) {
      case 0:
        return 40.0;
      case 1:
        return 100.0;
      case 2:
        return 200.0;
      case 3:
      default:
        return 320.0;
    }
  }

  double _getDriverY() {
    switch (_currentStep) {
      case 0:
        return 200.0;
      case 1:
        return 180.0;
      case 2:
        return 120.0;
      case 3:
      default:
        return 80.0;
    }
  }

  String _getStepMessage() {
    switch (_currentStep) {
      case 0:
        return 'Waiting for restaurant confirmation...';
      case 1:
        return 'Chef is preparing your delicious meal!';
      case 2:
        return 'Delivery partner is on the way to you.';
      case 3:
        return 'Delivered! Please enjoy your food.';
      case -1:
        return 'This order has been cancelled.';
      default:
        return 'Processing order...';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _orderDetail == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null && _orderDetail == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Track Order #${widget.orderId}')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.triangle_alert, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(_errorMessage!, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _fetchOrderDetails(),
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      );
    }

    final order = _orderDetail!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Track Order #${order.orderCode}'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refresh_cw),
            onPressed: () => _fetchOrderDetails(),
          )
        ],
      ),
      body: Column(
        children: [
          // 1. Dynamic Route Animation Area
          Expanded(
            flex: 3,
            child: Container(
              color: AppColors.primary.withValues(alpha: 0.05),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.map, size: 60, color: AppColors.primary),
                        const SizedBox(height: 12),
                        Text(
                          _currentStep == -1 ? 'Order Cancelled' : 'Live Status Tracking',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          _getStepMessage(),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  if (_currentStep >= 0 && _currentStep < 3)
                    AnimatedPositioned(
                      duration: const Duration(seconds: 4),
                      left: _getDriverX(),
                      top: _getDriverY(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, spreadRadius: 2)],
                        ),
                        child: Icon(
                          _currentStep == 2 ? LucideIcons.bike : LucideIcons.store,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                    ),
                  const Positioned(
                    right: 40,
                    top: 60,
                    child: Column(
                      children: [
                        Icon(LucideIcons.map_pin, color: AppColors.success, size: 30),
                        Text('Home', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Stepper & Detailed Info Card Area
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Status Summary
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentStep == -1 ? 'Status: Cancelled' : 'Estimated Delivery Time',
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            Text(
                              _getETA(),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _currentStep == -1 ? Colors.red : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Total: ₹${order.amount.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        )
                      ],
                    ),
                    const Divider(height: 24),

                    // Custom Stepper
                    if (_currentStep == -1) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(LucideIcons.circle_x, color: Colors.red, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Order Cancelled',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                                  ),
                                  Text(
                                    order.cancellationReason ?? 'Cancelled by admin/customer.',
                                    style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ] else ...[
                      Column(
                        children: [
                          _buildStep(0, 'Order Placed', 'Waiting for confirmation from ${order.restaurant.name}', _currentStep >= 0),
                          _buildStepLine(_currentStep >= 1),
                          _buildStep(1, 'Preparing Meal', 'The kitchen is preparing your fresh order', _currentStep >= 1),
                          _buildStepLine(_currentStep >= 2),
                          _buildStep(2, 'Out for Delivery', order.deliveryPartner != null ? 'Partner ${order.deliveryPartner!.name} is delivering your meal' : 'Assigning delivery partner...', _currentStep >= 2),
                          _buildStepLine(_currentStep >= 3),
                          _buildStep(3, 'Delivered', 'Order handed over successfully!', _currentStep >= 3),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Ordered Items List
                    const Text('Items Ordered', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: order.items.length,
                      itemBuilder: (context, idx) {
                        final item = order.items[idx];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.name}  × ${item.quantity}',
                                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                              Text('₹${(item.price * item.quantity).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                        );
                      },
                    ),

                    const Divider(height: 24),

                    // Delivery Details
                    const Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(order.deliveryAddress ?? 'No Address Provided', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    if (order.deliveryPartner != null && _currentStep >= 2) ...[
                      const Divider(height: 24),
                      // Delivery Partner Details Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.secondary.withValues(alpha: 0.2),
                              child: const Icon(LucideIcons.user, color: AppColors.secondary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(order.deliveryPartner!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const Text('Delivery Executive', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                ],
                              ),
                            ),
                            if (order.deliveryPartner!.phone != null) ...[
                              IconButton(
                                icon: const Icon(LucideIcons.phone, color: AppColors.success),
                                onPressed: () {},
                              ),
                              IconButton(
                                icon: const Icon(LucideIcons.message_square, color: AppColors.primary),
                                onPressed: _showDriverChatBottomSheet,
                              ),
                            ]
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int stepIndex, String title, String subtitle, bool isCompleted) {
    Color iconColor = isCompleted ? AppColors.success : Colors.grey;
    if (_currentStep == stepIndex) {
      iconColor = AppColors.primary;
    }

    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isCompleted ? AppColors.success : Colors.transparent,
            border: Border.all(color: iconColor, width: 2),
            shape: BoxShape.circle,
          ),
          child: isCompleted
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentStep == stepIndex ? AppColors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: _currentStep == stepIndex ? AppColors.primary : null,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(left: 11),
      height: 24,
      width: 2,
      color: isCompleted ? AppColors.success : Colors.grey.withValues(alpha: 0.3),
    );
  }

  void _showDriverChatBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final textController = TextEditingController();
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(child: Icon(LucideIcons.user)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_orderDetail?.deliveryPartner?.name ?? 'Delivery Partner', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const Text('Delivery Partner', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _chatMessages.length,
                    itemBuilder: (context, index) {
                      final msg = _chatMessages[index];
                      final isMe = msg['sender'] == 'user';
                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isMe ? AppColors.primary : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            msg['text']!,
                            style: TextStyle(color: isMe ? Colors.white : Colors.black, fontSize: 13),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: ['Leave at door', 'Ring bell', 'Call me', 'OK, thanks!'].map((reply) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ActionChip(
                          label: Text(reply, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            setState(() {
                              _chatMessages.add({'sender': 'user', 'text': reply});
                            });
                            setModalState(() {});
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: textController,
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            border: InputBorder.none,
                          ),
                          onSubmitted: (val) {
                            if (val.trim().isNotEmpty) {
                              setState(() {
                                _chatMessages.add({'sender': 'user', 'text': val.trim()});
                              });
                              setModalState(() {});
                              textController.clear();
                            }
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send, color: AppColors.primary),
                        onPressed: () {
                          if (textController.text.trim().isNotEmpty) {
                            setState(() {
                              _chatMessages.add({'sender': 'user', 'text': textController.text.trim()});
                            });
                            setModalState(() {});
                            textController.clear();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

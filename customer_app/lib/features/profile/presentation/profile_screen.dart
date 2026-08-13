import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../authentication/presentation/auth_provider.dart';

import '../../authentication/data/user_model.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  double _walletBalance = 0.0;
  bool _isLoadingWallet = false;

  @override
  void initState() {
    super.initState();
    _fetchWallet();
  }

  void _fetchWallet() async {
    final user = ref.read(authProvider).user ?? UserModel(id: 1, name: 'John Doe', email: 'johndoe@example.com', phone: '+91 98765 43210');

    setState(() {
      _isLoadingWallet = true;
    });

    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.get('/customer/wallet/${user.id}');
      setState(() {
        _walletBalance = double.tryParse(response.data['balance']?.toString() ?? '0.0') ?? 0.0;
        _isLoadingWallet = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingWallet = false;
      });
    }
  }

  void _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user ?? UserModel(
      id: 1,
      name: 'John Doe',
      email: 'johndoe@example.com',
      phone: '+91 98765 43210',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile details card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            child: Text(
                              user.name.substring(0, 1).toUpperCase(),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            user.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            user.email,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.phone,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 12),
                          user.id == -1
                              ? ElevatedButton(
                                  onPressed: () => context.go('/login'),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(140, 36),
                                    backgroundColor: AppColors.primary,
                                  ),
                                  child: const Text('Log In / Register', style: TextStyle(color: Colors.white)),
                                )
                              : OutlinedButton.icon(
                                  icon: const Icon(LucideIcons.pencil, size: 14),
                                  label: const Text('Edit Profile'),
                                  onPressed: () => context.push('/profile/edit'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(120, 32),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Wallet card
                  Card(
                    child: InkWell(
                      onTap: () => _handlePrivateAction(context, 'Wallet', () => context.push('/wallet')),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                  child: const Icon(LucideIcons.wallet, color: AppColors.secondary),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('COZY Wallet Balance', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                    _isLoadingWallet
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : Text(
                                            '₹${_walletBalance.toStringAsFixed(2)}',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                  ],
                                ),
                              ],
                            ),
                            const Icon(Icons.keyboard_arrow_right, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action links
                  Card(
                    child: Column(
                      children: [
                        _buildListTile(LucideIcons.map_pin, 'Saved Addresses', () => _handlePrivateAction(context, 'Saved Addresses', () => context.push('/address'))),
                        const Divider(height: 1, color: Colors.grey),
                        _buildListTile(LucideIcons.receipt, 'Order History', () => _handlePrivateAction(context, 'Order History', () => context.go('/orders'))),
                        const Divider(height: 1, color: Colors.grey),
                        _buildListTile(LucideIcons.heart, 'My Favorites', () => _handlePrivateAction(context, 'Favorites', () => context.push('/favorites'))),
                        const Divider(height: 1, color: Colors.grey),
                        _buildListTile(LucideIcons.settings, 'Settings', () => context.push('/settings')),
                        const Divider(height: 1, color: Colors.grey),
                        _buildListTile(LucideIcons.circle_question_mark, 'Customer Support', () {
                          showModalBottomSheet(
                            context: context,
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                            builder: (ctx) => Container(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Customer Support', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                  const SizedBox(height: 8),
                                  const Text('We are here to help you with your orders, payments, and other issues.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 20),
                                  ListTile(
                                    leading: const Icon(LucideIcons.phone, color: AppColors.success),
                                    title: const Text('+91 98765 43210', style: TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: const Text('Call Us (9 AM - 11 PM)'),
                                    onTap: () {},
                                  ),
                                  ListTile(
                                    leading: const Icon(LucideIcons.mail, color: AppColors.primary),
                                    title: const Text('support@cozyfood.com', style: TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: const Text('Email Us'),
                                    onTap: () {},
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          );
                        }),
                        const Divider(height: 1, color: Colors.grey),
                        _buildListTile(LucideIcons.log_out, 'Log Out', _logout, isDestructive: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, size: 20, color: isDestructive ? AppColors.error : AppColors.primary),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDestructive ? AppColors.error : null,
        ),
      ),
      trailing: const Icon(Icons.keyboard_arrow_right, size: 16),
      onTap: onTap,
    );
  }

  void _handlePrivateAction(BuildContext context, String featureName, VoidCallback onGranted) {
    final user = ref.read(authProvider).user;
    if (user == null || user.id == -1) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Access Denied'),
          content: Text('Please log in to your account to use $featureName.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/login');
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Log In', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } else {
      onGranted();
    }
  }
}

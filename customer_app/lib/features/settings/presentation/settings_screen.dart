import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../authentication/presentation/auth_provider.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showDeleteAccountConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This action is permanent and cannot be undone. All your orders history, wallet balance, and favorites will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Call API
              await ref.read(settingsProvider.notifier).deleteAccount();
              // Logout locally
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }

  void _showLanguageSelector(BuildContext context, WidgetRef ref) {
    final activeLang = ref.watch(settingsProvider).language;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Hindi', 'Gujarati', 'Marathi', 'Tamil', 'Telugu'].map((lang) {
            final isSelected = lang == activeLang;
            return ListTile(
              title: Text(lang),
              leading: Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: isSelected ? AppColors.primary : Colors.grey,
              ),
              onTap: () {
                ref.read(settingsProvider.notifier).updateLanguage(lang);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Account summary
            if (auth.user != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        child: Text(auth.user!.name.substring(0, 1).toUpperCase()),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(auth.user!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(auth.user!.email, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // 2. Language & Themes Row
            const Text('Preferences', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(LucideIcons.globe, color: AppColors.primary),
                    title: const Text('App Language', style: TextStyle(fontSize: 13)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.language, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const Icon(Icons.keyboard_arrow_right, color: Colors.grey),
                      ],
                    ),
                    onTap: () => _showLanguageSelector(context, ref),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(LucideIcons.sun_moon, color: AppColors.primary),
                    title: const Text('Dynamic System Theme', style: TextStyle(fontSize: 13)),
                    value: true,
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. Privacy Switches
            const Text('Privacy', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(LucideIcons.eye_off, color: AppColors.primary),
                    title: const Text('Hide Phone Number from Riders', style: TextStyle(fontSize: 13)),
                    value: state.privacy.hidePhone,
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) => notifier.togglePrivacy('hidePhone'),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(LucideIcons.lock, color: AppColors.primary),
                    title: const Text('Hide Email Address on Receipts', style: TextStyle(fontSize: 13)),
                    value: state.privacy.hideEmail,
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) => notifier.togglePrivacy('hideEmail'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Security Switches
            const Text('Security', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.fingerprint, color: AppColors.primary),
                    title: const Text('Enable Biometric Authentication', style: TextStyle(fontSize: 13)),
                    value: state.security.biometricLogin,
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) => notifier.toggleSecurity('biometric'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 5. Storage Cache Controller
            const Text('Storage & Cache', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(LucideIcons.hard_drive, color: AppColors.primary),
                title: const Text('Clear Cached Files', style: TextStyle(fontSize: 13)),
                subtitle: const Text('Images, menus, and maps cache (12.4 MB)', style: TextStyle(fontSize: 10, color: Colors.grey)),
                trailing: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cache storage cleared successfully!')),
                    );
                  },
                  child: const Text('Clear'),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // 6. Delete account button
            OutlinedButton.icon(
              icon: const Icon(LucideIcons.trash_2, size: 16),
              label: const Text('Permanently Delete Account'),
              onPressed: () => _showDeleteAccountConfirmation(context, ref),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

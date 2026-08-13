import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/config/constants.dart';
import '../data/models/profile_models.dart';
import '../providers/profile_providers.dart';
import 'reviews_dashboard_screen.dart';

class ProfileDashboardScreen extends ConsumerStatefulWidget {
  const ProfileDashboardScreen({super.key});

  @override
  ConsumerState<ProfileDashboardScreen> createState() => _ProfileDashboardScreenState();
}

class _ProfileDashboardScreenState extends ConsumerState<ProfileDashboardScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isActionLoading = false;

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (profileState.isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final profile = profileState.profile;
    if (profile == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.1),
                  ),
                  child: const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.primary),
                ),
                const SizedBox(height: 24),
                Text(
                  'Profile Unavailable',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  profileState.errorMessage ?? 'Unable to load your profile. Please check your connection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => ref.read(profileStateProvider.notifier).loadProfile(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ─── Premium Header ────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.primary,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => Navigator.maybePop(context),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(LucideIcons.refresh_cw, color: Colors.white, size: 20),
                    onPressed: () => ref.read(profileStateProvider.notifier).loadProfile(),
                    tooltip: 'Refresh',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildHeroHeader(profile, isDark),
                ),
              ),

              // ─── Content ───────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Restaurant Info Card
                    _buildCard(
                      isDark,
                      child: _buildRestaurantInfoSection(profile, isDark),
                    ),
                    const SizedBox(height: 16),

                    // Location Card
                    _buildSectionLabel('ADDRESS & LOCATION', LucideIcons.map_pin, isDark),
                    _buildCard(
                      isDark,
                      child: _buildLocationSection(profile, isDark),
                    ),
                    const SizedBox(height: 16),

                    // Bank Details
                    _buildSectionLabel('BANK DETAILS', LucideIcons.credit_card, isDark),
                    _buildCard(
                      isDark,
                      child: _buildBankSection(profile, isDark),
                    ),
                    const SizedBox(height: 16),

                    // Documents
                    _buildSectionLabel('LEGAL DOCUMENTS', LucideIcons.file_text, isDark),
                    _buildCard(
                      isDark,
                      child: _buildDocumentsSection(profile, isDark),
                    ),
                    const SizedBox(height: 16),

                    // Settings
                    _buildSectionLabel('ORDER SETTINGS', LucideIcons.settings_2, isDark),
                    _buildCard(
                      isDark,
                      child: _buildSettingsSection(profile, isDark),
                    ),
                    const SizedBox(height: 16),

                    // Reviews shortcut
                    _buildSectionLabel('REVIEWS', LucideIcons.star, isDark),
                    _buildCard(
                      isDark,
                      child: _buildReviewsSection(isDark),
                    ),
                    const SizedBox(height: 16),

                    // Security & Logout
                    _buildSectionLabel('ACCOUNT', LucideIcons.shield, isDark),
                    _buildCard(
                      isDark,
                      child: _buildAccountSection(isDark),
                    ),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          ),

          // ─── Loading overlay ───────────────────────────────────────────
          if (_isActionLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black38,
                child: const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Hero Header ─────────────────────────────────────────────────────────
  Widget _buildHeroHeader(RestaurantProfileModel profile, bool isDark) {
    final coverImage = profile.images.firstWhere(
      (e) => e.imageType == 'cover',
      orElse: () => ProfileImageModel(id: 0, imagePath: '', imageType: 'cover'),
    );

    final statusColor = profile.status.toLowerCase() == 'active' ? Colors.green : Colors.orange;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Cover photo
        GestureDetector(
          onTap: () => _pickAndUploadImage(true),
          child: coverImage.imagePath.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: AppConstants.resolveImageUrl(coverImage.imagePath),
                  fit: BoxFit.cover,
                  placeholder: (p1, p2) => Container(color: AppColors.primary.withValues(alpha: 0.3)),
                  errorWidget: (p1, p2, p3) => Container(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    child: const Icon(LucideIcons.image, size: 40, color: Colors.white54),
                  ),
                )
              : Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE23744), Color(0xFFFC8019)],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.image, size: 32, color: Colors.white54),
                      const SizedBox(height: 8),
                      Text('Tap to add cover photo',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                    ],
                  ),
                ),
        ),

        // Dark gradient overlay at bottom
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
        ),

        // Camera icon for cover
        Positioned(
          top: 50,
          right: 16,
          child: GestureDetector(
            onTap: () => _pickAndUploadImage(true),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(LucideIcons.camera, size: 18, color: Colors.white),
            ),
          ),
        ),

        // Bottom row: logo + name + status
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Row(
            children: [
              // Logo
              GestureDetector(
                onTap: () => _pickAndUploadImage(false),
                child: Stack(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                      ),
                      child: ClipOval(
                        child: profile.logo != null && profile.logo!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: AppConstants.resolveImageUrl(profile.logo),
                                fit: BoxFit.cover,
                                placeholder: (p1, p2) => const CircularProgressIndicator(strokeWidth: 2),
                                errorWidget: (p1, p2, p3) =>
                                    const Icon(LucideIcons.store, size: 30, color: Colors.grey),
                              )
                            : const Icon(LucideIcons.store, size: 30, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                        child: const Icon(LucideIcons.camera, size: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Name + status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            profile.status,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (profile.cuisineType != null && profile.cuisineType!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            profile.cuisineType!,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Card wrapper ─────────────────────────────────────────────────────────
  Widget _buildCard(bool isDark, {required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? []
            : [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
        border: isDark ? Border.all(color: AppColors.borderDark) : null,
      ),
      child: child,
    );
  }

  Widget _buildSectionLabel(String label, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Restaurant Info ──────────────────────────────────────────────────────
  Widget _buildRestaurantInfoSection(RestaurantProfileModel profile, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Restaurant Info',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.textPrimaryLight,
                ),
              ),
              _editButton(() => _showEditProfileDialog(profile)),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow(LucideIcons.store, 'Restaurant Name', profile.name, isDark),
          _divider(isDark),
          _infoRow(LucideIcons.user, 'Owner Name', profile.ownerName ?? '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.mail, 'Email', profile.ownerEmail ?? '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.phone, 'Phone', profile.ownerPhone ?? '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.phone_call, 'Contact Number', profile.contactNumber ?? '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.clock, 'Delivery Time', profile.deliveryTime != null ? '${profile.deliveryTime} mins' : '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.navigation, 'Distance', profile.distance != null ? '${profile.distance} km' : '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.file_text, 'Description', profile.description ?? '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.utensils, 'Cuisine', profile.cuisineType ?? '—', isDark),
          _divider(isDark),
          _infoRow(LucideIcons.map_pin, 'City', profile.city ?? '—', isDark),
        ],
      ),
    );
  }

  // ─── Location ─────────────────────────────────────────────────────────────
  Widget _buildLocationSection(RestaurantProfileModel profile, bool isDark) {
    final loc = profile.location;
    final hasLocation = loc != null && (loc.latitude != 0 || loc.longitude != 0);
    final address = loc?.address ?? profile.address ?? '—';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(LucideIcons.map_pin, 'Address', address, isDark),
          if (hasLocation) ...[
            _divider(isDark),
            _infoRow(LucideIcons.navigation, 'Coordinates',
                '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}', isDark),
            _divider(isDark),
            _infoRow(LucideIcons.circle, 'Delivery Radius',
                '${loc.deliveryRadius.toStringAsFixed(1)} km', isDark),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(LucideIcons.map_pin, size: 16),
              label: const Text('Update Location', style: TextStyle(fontWeight: FontWeight.w600)),
              onPressed: () => context.push('/edit-location'),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Bank Details ─────────────────────────────────────────────────────────
  Widget _buildBankSection(RestaurantProfileModel profile, bool isDark) {
    final bank = profile.bankAccount;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    bank != null ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                    size: 16,
                    color: bank != null ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    bank != null ? 'Bank Linked' : 'Not Linked',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: bank != null ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
              _editButton(() => _showEditBankDialog(bank)),
            ],
          ),
          if (bank != null) ...[
            const SizedBox(height: 12),
            _infoRow(LucideIcons.user, 'Account Holder', bank.accountName.isEmpty ? '—' : bank.accountName, isDark),
            _divider(isDark),
            _infoRow(LucideIcons.credit_card, 'Account Number',
                bank.accountNumber.isEmpty ? '—' : '••••${bank.accountNumber.length > 4 ? bank.accountNumber.substring(bank.accountNumber.length - 4) : bank.accountNumber}',
                isDark),
            _divider(isDark),
            _infoRow(LucideIcons.building_2, 'IFSC Code', bank.ifscCode.isEmpty ? '—' : bank.ifscCode, isDark),
            if (bank.upiId != null && bank.upiId!.isNotEmpty) ...[
              _divider(isDark),
              _infoRow(LucideIcons.smartphone, 'UPI ID', bank.upiId!, isDark),
            ],
          ] else ...[
            const SizedBox(height: 12),
            Text(
              'Add your bank account to receive payments.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Documents ────────────────────────────────────────────────────────────
  Widget _buildDocumentsSection(RestaurantProfileModel profile, bool isDark) {
    final docs = [
      {'key': 'fssai_license', 'label': 'FSSAI License'},
      {'key': 'gst_certificate', 'label': 'GST Certificate'},
      {'key': 'restaurant_license', 'label': 'Restaurant License'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: docs.asMap().entries.map((entry) {
          final i = entry.key;
          final d = entry.value;
          final doc = profile.documents.firstWhere(
            (x) => x.documentType == d['key'],
            orElse: () => DocumentModel(documentType: d['key']!, documentPath: '', status: 'Pending'),
          );
          final uploaded = doc.documentPath.isNotEmpty;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: uploaded ? Colors.green.withValues(alpha: 0.12) : Colors.grey.withValues(alpha: 0.12),
                      ),
                      child: Icon(
                        uploaded ? LucideIcons.check : LucideIcons.file_text,
                        size: 16,
                        color: uploaded ? Colors.green : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d['label']!,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : AppColors.textPrimaryLight,
                              )),
                          Text(
                            uploaded ? 'Uploaded · ${doc.status}' : 'Not uploaded yet',
                            style: TextStyle(
                              fontSize: 12,
                              color: uploaded ? Colors.green : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _uploadDoc(d['key']!),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      child: Text(uploaded ? 'Replace' : 'Upload',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              if (i < docs.length - 1) _divider(isDark),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ─── Settings ─────────────────────────────────────────────────────────────
  Widget _buildSettingsSection(RestaurantProfileModel profile, bool isDark) {
    final s = profile.settings;
    return Column(
      children: [
        _switchTile(
          isDark,
          icon: LucideIcons.shopping_bag,
          title: 'Accept Orders',
          subtitle: 'Allow new orders from customers',
          value: s?.acceptOrders ?? true,
          onChanged: (v) => ref.read(profileStateProvider.notifier).updateSettings(acceptOrders: v),
        ),
        _divider(isDark),
        _switchTile(
          isDark,
          icon: LucideIcons.zap,
          title: 'Auto Accept',
          subtitle: 'Instantly confirm incoming orders',
          value: s?.autoAccept ?? false,
          onChanged: (v) => ref.read(profileStateProvider.notifier).updateSettings(autoAccept: v),
        ),
        _divider(isDark),
        _switchTile(
          isDark,
          icon: LucideIcons.bell,
          title: 'Notifications',
          subtitle: 'Receive sound alerts for new orders',
          value: s?.notificationsEnabled ?? true,
          onChanged: (v) => ref.read(profileStateProvider.notifier).updateSettings(notificationsEnabled: v),
        ),
      ],
    );
  }

  // ─── Reviews ──────────────────────────────────────────────────────────────
  Widget _buildReviewsSection(bool isDark) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const ReviewsDashboardScreen())),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(LucideIcons.star, size: 20, color: Colors.amber),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Customer Reviews', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  SizedBox(height: 2),
                  Text('View and reply to customer feedback',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // ─── Account (Security + Logout) ─────────────────────────────────────────
  Widget _buildAccountSection(bool isDark) {
    return Column(
      children: [
        _actionTile(
          isDark,
          icon: LucideIcons.key_round,
          iconColor: AppColors.primary,
          title: 'Change Password',
          onTap: _showChangePasswordDialog,
        ),
        _divider(isDark),
        _actionTile(
          isDark,
          icon: LucideIcons.log_out,
          iconColor: AppColors.error,
          title: 'Logout This Device',
          textColor: AppColors.error,
          onTap: () => _confirmLogout(false),
        ),
        _divider(isDark),
        _actionTile(
          isDark,
          icon: LucideIcons.monitor_off,
          iconColor: AppColors.error,
          title: 'Logout All Devices',
          textColor: AppColors.error,
          onTap: () => _confirmLogout(true),
        ),
      ],
    );
  }

  // ─── Reusable widgets ─────────────────────────────────────────────────────
  Widget _infoRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textPrimaryLight,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
    );
  }

  Widget _editButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.pencil, size: 13, color: AppColors.primary),
            SizedBox(width: 4),
            Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _switchTile(bool isDark,
      {required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  Widget _actionTile(bool isDark,
      {required IconData icon,
      required Color iconColor,
      required String title,
      Color? textColor,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? (isDark ? Colors.white : AppColors.textPrimaryLight),
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight),
          ],
        ),
      ),
    );
  }

  // ─── Actions ─────────────────────────────────────────────────────────────
  Future<void> _pickAndUploadImage(bool isCover) async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (file == null) return;
    setState(() => _isActionLoading = true);
    try {
      final notifier = ref.read(profileStateProvider.notifier);
      if (isCover) {
        await notifier.uploadCover(file.path);
      } else {
        await notifier.uploadLogo(file.path);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${isCover ? "Cover" : "Logo"} updated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Upload failed: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      setState(() => _isActionLoading = false);
    }
  }

  Future<void> _uploadDoc(String docType) async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file == null) return;
    setState(() => _isActionLoading = true);
    try {
      await ref.read(profileStateProvider.notifier).uploadDocuments({docType: file.path});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document uploaded!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Upload failed: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      setState(() => _isActionLoading = false);
    }
  }



  void _confirmLogout(bool allDevices) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(allDevices ? 'Logout All Devices?' : 'Logout?'),
        content: Text(allDevices
            ? 'You will be signed out from all devices.'
            : 'You will be signed out from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              if (allDevices) {
                ref.read(profileStateProvider.notifier).logoutAll();
              } else {
                ref.read(profileStateProvider.notifier).logout();
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(RestaurantProfileModel profile) {
    final nameCtrl = TextEditingController(text: profile.name);
    final ownerCtrl = TextEditingController(text: profile.ownerName);
    final cuisineCtrl = TextEditingController(text: profile.cuisineType);
    final cityCtrl = TextEditingController(text: profile.city);
    final addressCtrl = TextEditingController(text: profile.address);
    final contactCtrl = TextEditingController(text: profile.contactNumber);
    final deliveryTimeCtrl = TextEditingController(text: profile.deliveryTime?.toString() ?? '');
    final distanceCtrl = TextEditingController(text: profile.distance?.toString() ?? '');
    final descCtrl = TextEditingController(text: profile.description);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildBottomSheet(
        title: 'Edit Restaurant Info',
        fields: [
          _dialogField(nameCtrl, 'Restaurant Name', LucideIcons.store),
          _dialogField(ownerCtrl, 'Owner Name', LucideIcons.user),
          _dialogField(cuisineCtrl, 'Cuisine Type', LucideIcons.utensils),
          _dialogField(cityCtrl, 'City', LucideIcons.map_pin),
          _dialogField(addressCtrl, 'Address', LucideIcons.map),
          _dialogField(contactCtrl, 'Contact Number', LucideIcons.phone_call),
          _dialogField(deliveryTimeCtrl, 'Delivery Time (mins)', LucideIcons.clock, keyboardType: TextInputType.number),
          _dialogField(distanceCtrl, 'Distance (km)', LucideIcons.navigation, keyboardType: TextInputType.number),
          _dialogField(descCtrl, 'Description', LucideIcons.file_text),
        ],
        onSave: () async {
          await ref.read(profileStateProvider.notifier).updateProfile({
            'name': nameCtrl.text.trim(),
            'owner_name': ownerCtrl.text.trim(),
            'cuisine_type': cuisineCtrl.text.trim(),
            'city': cityCtrl.text.trim(),
            'address': addressCtrl.text.trim(),
            'contact_number': contactCtrl.text.trim(),
            'delivery_time': int.tryParse(deliveryTimeCtrl.text.trim()),
            'distance': double.tryParse(distanceCtrl.text.trim()),
            'description': descCtrl.text.trim(),
          });
        },
      ),
    );
  }

  void _showEditBankDialog(BankAccountModel? bank) {
    final holderCtrl = TextEditingController(text: bank?.accountName);
    final numberCtrl = TextEditingController(text: bank?.accountNumber);
    final ifscCtrl = TextEditingController(text: bank?.ifscCode);
    final upiCtrl = TextEditingController(text: bank?.upiId);
    final bankNameCtrl = TextEditingController(text: bank?.bankName);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildBottomSheet(
        title: 'Bank Details',
        fields: [
          _dialogField(bankNameCtrl, 'Bank Name', LucideIcons.building_2),
          _dialogField(holderCtrl, 'Account Holder Name', LucideIcons.user),
          _dialogField(numberCtrl, 'Account Number', LucideIcons.credit_card,
              keyboardType: TextInputType.number),
          _dialogField(ifscCtrl, 'IFSC Code', LucideIcons.hash),
          _dialogField(upiCtrl, 'UPI ID (Optional)', LucideIcons.smartphone),
        ],
        onSave: () async {
          await ref.read(profileStateProvider.notifier).updateBankAccount(
                holderCtrl.text.trim(),
                numberCtrl.text.trim(),
                ifscCtrl.text.trim(),
                upiId: upiCtrl.text.trim().isEmpty ? null : upiCtrl.text.trim(),
              );
        },
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildBottomSheet(
        title: 'Change Password',
        fields: [
          _dialogField(currentCtrl, 'Current Password', LucideIcons.lock,
              obscure: true),
          _dialogField(newCtrl, 'New Password', LucideIcons.lock,
              obscure: true),
          _dialogField(confirmCtrl, 'Confirm New Password', LucideIcons.lock,
              obscure: true),
        ],
        onSave: () async {
          if (newCtrl.text != confirmCtrl.text) {
            throw Exception('Passwords do not match');
          }
          await ref.read(profileStateProvider.notifier).changePassword(
                currentCtrl.text,
                newCtrl.text,
              );
        },
      ),
    );
  }

  Widget _buildBottomSheet({
    required String title,
    required List<Widget> fields,
    required Future<void> Function() onSave,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...fields.map((f) => Padding(padding: const EdgeInsets.only(bottom: 12), child: f)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final nav = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  setState(() => _isActionLoading = true);
                  await onSave();
                  nav.pop();
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Saved!'), backgroundColor: Colors.green),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
                  );
                } finally {
                  if (mounted) setState(() => _isActionLoading = false);
                }
              },
              child: const Text('Save Changes',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogField(TextEditingController ctrl, String label, IconData icon,
      {TextInputType? keyboardType, bool obscure = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        filled: true,
        fillColor: isDark ? AppColors.bgDark : const Color(0xFFF8F8F8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}

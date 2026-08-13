import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/dashboard_notifier.dart';
import '../../../navigation/main_nav_screen.dart';

class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({super.key});

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  Timer? _locationCheckTimer;
  bool _isLocationEnabled = true;
  String _currentAddress = "Loading Location...";

  @override
  void initState() {
    super.initState();
    _startLocationChecking();
  }

  @override
  void dispose() {
    _locationCheckTimer?.cancel();
    super.dispose();
  }

  void _startLocationChecking() {
    _locationCheckTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkLocationStatus();
    });
    _checkLocationStatus();
  }

  Future<void> _checkLocationStatus() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (_isLocationEnabled != false) {
          setState(() {
            _isLocationEnabled = false;
            _currentAddress = "GPS Disabled";
          });
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          if (_isLocationEnabled != false) {
            setState(() {
              _isLocationEnabled = false;
              _currentAddress = "Permission Denied";
            });
          }
          return;
        }
      }

      if (!_isLocationEnabled) {
        setState(() {
          _isLocationEnabled = true;
        });
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final pm = placemarks.first;
        final addr = '${pm.subLocality ?? pm.locality ?? ""}, ${pm.locality ?? pm.administrativeArea ?? ""}';
        if (mounted && _currentAddress != addr) {
          setState(() {
            _currentAddress = addr;
          });
        }
      } else {
        final fallback = '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        if (mounted && _currentAddress != fallback) {
          setState(() {
            _currentAddress = fallback;
          });
        }
      }
    } catch (e) {
      if (mounted && _currentAddress != "Mumbai, Maharashtra") {
        setState(() {
          _isLocationEnabled = true;
          _currentAddress = "Mumbai, Maharashtra";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardNotifierProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: _buildHeader(context, ref, state),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            _buildBody(context, ref, state),
            if (!_isLocationEnabled) _buildBlockingLocationOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockingLocationOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off,
              color: Color(0xFFB7122A),
              size: 64,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'GPS Location Required',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Please turn on your device GPS location and authorize permissions. Location access is mandatory to receive delivery orders near you.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () async {
              await Geolocator.openLocationSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB7122A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.gps_fixed),
            label: const Text('Open GPS Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, DashboardState state) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 36, bottom: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFB7122A),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white24,
                    backgroundImage: state.profilePhotoUrl != null ? NetworkImage(state.profilePhotoUrl!) : null,
                    child: state.profilePhotoUrl == null
                        ? const Icon(Icons.person, color: Colors.white)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: state.isOnline ? Colors.greenAccent : Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFB7122A), width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: Colors.white70),
                      SizedBox(width: 2),
                      Text(
                        'Current Location',
                        style: TextStyle(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    width: 150,
                    child: Text(
                      _currentAddress,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              )
            ],
          ),
          Row(
            children: [
              Switch(
                value: state.isOnline,
                onChanged: (_) {
                  ref.read(dashboardNotifierProvider.notifier).toggleOnlineStatus();
                },
                activeThumbColor: Colors.greenAccent,
                activeTrackColor: Colors.white24,
                inactiveThumbColor: Colors.white70,
                inactiveTrackColor: Colors.white12,
              ),
              const SizedBox(width: 4),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white),
                    onPressed: () => context.push('/notifications'),
                  ),
                  if (state.notificationCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${state.notificationCount}',
                          style: const TextStyle(color: Color(0xFFB7122A), fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, DashboardState state) {
    if (state.status == DashboardStatus.loading) {
      return _buildShimmerLoading();
    }

    if (state.status == DashboardStatus.error) {
      return _buildErrorState(ref, state);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardNotifierProvider.notifier).fetchDashboardData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rider Status Card
              _buildRiderStatusCard(ref, state),
              const SizedBox(height: 24),

              // Today's Summary
              _buildTodaySummarySection(state),
              const SizedBox(height: 24),

              // Current Delivery
              _buildCurrentDeliverySection(context, state),
              const SizedBox(height: 24),

              // Available Requests
              _buildAvailableRequestsSection(state),
              const SizedBox(height: 24),

              // Performance
              _buildPerformanceSection(state),
              const SizedBox(height: 24),

              // Quick Actions
              _buildQuickActionsSection(context, ref),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }

  Widget _buildErrorState(WidgetRef ref, DashboardState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.report, color: AppColors.error, size: 64),
            ),
            const SizedBox(height: 24),
            const Text(
              'Failed to load Dashboard',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              state.errorMessage ?? 'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => ref.read(dashboardNotifierProvider.notifier).fetchDashboardData(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiderStatusCard(WidgetRef ref, DashboardState state) {
    if (!state.isOnline) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_off, size: 28, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              "You're currently offline",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            const Text(
              "Go online to start receiving delivery requests in your area.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => ref.read(dashboardNotifierProvider.notifier).toggleOnlineStatus(),
              icon: const Icon(Icons.bolt, size: 18),
              label: const Text('GO ONLINE'),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 20),
              SizedBox(width: 8),
              Text(
                'Current Status: Online',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
              ),
            ],
          ),
          Text(
            'Ready for orders',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTodaySummarySection(DashboardState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Summary",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Text(
              'Details',
              style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildSummaryCard(
                'Earnings',
                '₹${state.todayEarnings.toStringAsFixed(2)}',
                Colors.red.shade50,
                Colors.red.shade900,
                isPrimary: true,
              ),
              const SizedBox(width: 12),
              _buildSummaryCard(
                'Deliveries',
                '${state.todayDeliveries}',
                Colors.white,
                AppColors.textPrimary,
                subText: 'Target: 20',
              ),
              const SizedBox(width: 12),
              _buildSummaryCard(
                'Acceptance',
                '${state.acceptanceRate.toStringAsFixed(0)}%',
                Colors.white,
                AppColors.textPrimary,
                subText: 'Excellent',
              ),
              const SizedBox(width: 12),
              _buildSummaryCard(
                'Rating',
                state.averageRating.toStringAsFixed(1),
                Colors.white,
                AppColors.textPrimary,
                icon: const Icon(Icons.star, color: Colors.amber, size: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String val, Color bg, Color textCol, {bool isPrimary = false, String? subText, Widget? icon}) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primary : bg,
        borderRadius: BorderRadius.circular(12),
        border: isPrimary ? null : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 11, color: isPrimary ? Colors.white.withValues(alpha: 0.9) : AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isPrimary ? Colors.white : textCol),
          ),
          if (subText != null || icon != null) const SizedBox(height: 4),
          if (subText != null)
            Text(
              subText,
              style: TextStyle(fontSize: 9, color: isPrimary ? Colors.white : Colors.green, fontWeight: FontWeight.bold),
            ),
          if (icon != null)
            Row(
              children: [
                icon,
                const SizedBox(width: 4),
                const Text('Platinum', style: TextStyle(fontSize: 9, color: Colors.orange, fontWeight: FontWeight.bold)),
              ],
            )
        ],
      ),
    );
  }

  Widget _buildCurrentDeliverySection(BuildContext context, DashboardState state) {
    if (state.activeDelivery == null) {
      // Empty Active Delivery State
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Current Delivery",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: Icon(Icons.delivery_dining, size: 48, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No active deliveries',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                const Text(
                  "You'll see new requests here once you're online and near popular spots.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          )
        ],
      );
    }

    final delivery = state.activeDelivery!;
    final orderId = delivery['order_id'] ?? 'N/A';
    final estEarnings = delivery['earnings'] ?? '0.00';
    final distance = delivery['distance'] ?? '0.0km';
    final pickupName = delivery['pickup_name'] ?? 'Restaurant';
    final pickupAddress = delivery['pickup_address'] ?? '';
    final dropName = delivery['drop_name'] ?? 'Customer';
    final dropAddress = delivery['drop_address'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Current Delivery",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'ONGOING',
                style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order #$orderId',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Est. Earnings: ₹$estEarnings',
                              style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              distance,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                            ),
                            const Text(
                              'Distance',
                              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Timeline
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Column(
                          children: [
                            Icon(Icons.circle, color: AppColors.primary, size: 12),
                            SizedBox(
                              height: 36,
                              child: VerticalDivider(thickness: 2, color: Colors.grey),
                            ),
                            Icon(Icons.location_on, color: AppColors.textPrimary, size: 12),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('PICKUP', style: TextStyle(fontSize: 8, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                                  Text(pickupName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  Text(pickupAddress, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('DROP-OFF', style: TextStyle(fontSize: 8, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                                  Text(dropName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  Text(dropAddress, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
              const Divider(height: 1),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => context.push('/active-delivery'),
                      child: const Text('View Details', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                  ),
                  Container(width: 1, height: 48, color: AppColors.border),
                  Expanded(
                    child: TextButton(
                      onPressed: () => context.push('/active-delivery'),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomRight: Radius.circular(16))),
                      ),
                      child: const Text('Directions', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvailableRequestsSection(DashboardState state) {
    if (!state.isOnline || state.availableRequests.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Nearby Requests (${state.availableRequests.length})",
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const Text(
              'See All',
              style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...state.availableRequests.take(3).map((order) {
          final title = order['restaurant_name'] ?? 'Restaurant';
          final sub = '${order['area'] ?? "East Plaza"} • ${order['distance'] ?? "1.0km"} away';
          final val = '₹${order['earnings'] ?? "0.00"}';

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.restaurant, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(sub, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green)),
                    const SizedBox(height: 4),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        minimumSize: Size.zero,
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                      ),
                      child: const Text('Accept', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                  ],
                )
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPerformanceSection(DashboardState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Performance",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Text(
              'Insights',
              style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text('WEEKLY', style: TextStyle(fontSize: 8, color: AppColors.textSecondary)),
                  SizedBox(height: 4),
                  Text('₹342.80', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                children: [
                  Text('MONTHLY', style: TextStyle(fontSize: 8, color: AppColors.textSecondary)),
                  SizedBox(height: 4),
                  Text('₹1,240.00', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                children: [
                  Text('TOTAL', style: TextStyle(fontSize: 8, color: AppColors.textSecondary)),
                  SizedBox(height: 4),
                  Text('842', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Actions",
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _buildActionCard(Icons.history, 'Delivery History', Colors.teal.shade50, Colors.teal, () {
              context.push('/delivery-history');
            }),
            _buildActionCard(Icons.payments, 'My Earnings', Colors.orange.shade50, Colors.orange, () {
              ref.read(mainTabProvider.notifier).state = 2; // Switch to Earnings Tab
            }),
            _buildActionCard(Icons.description, 'Documents', Colors.red.shade50, AppColors.primary, () {
              context.push('/documents');
            }),
            _buildActionCard(Icons.help_center, 'Support', Colors.grey.shade100, AppColors.textPrimary, () {
              context.push('/help-support');
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(IconData icon, String title, Color containerBg, Color iconColor, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: containerBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

}

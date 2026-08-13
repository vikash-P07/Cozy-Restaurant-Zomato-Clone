import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/performance_notifier.dart';

class AchievementsRewardsView extends ConsumerWidget {
  const AchievementsRewardsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(performanceNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Achievements & Rewards', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(performanceNotifierProvider.notifier).loadAllPerformanceData(),
        color: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rewards Progress Card
              _buildRewardsLevelCard(state),
              const SizedBox(height: 28),

              // Badges Grid Section
              const Text('EARNED BADGES', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: state.achievements.length,
                itemBuilder: (context, index) {
                  final ach = state.achievements[index];
                  return _buildBadgeCard(ach);
                },
              ),
              const SizedBox(height: 28),

              // Upcoming Benefits Section
              const Text('UPCOMING BENEFITS', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E5E5)),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.upcomingRewards.length,
                  itemBuilder: (context, index) {
                    final item = state.upcomingRewards[index];
                    return Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            child: const Icon(Icons.lock, color: AppColors.primary, size: 18),
                          ),
                          title: Text(item['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                          subtitle: Text('Requires ${item['points_required']} pts • ${item['benefit']}', style: const TextStyle(fontSize: 11, color: AppColors.textPrimary)),
                        ),
                        if (index < state.upcomingRewards.length - 1)
                          Container(height: 0.5, color: const Color(0xFFE5E5E5)),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardsLevelCard(PerformanceState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('REWARD POINTS', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    '${state.rewardPoints} pts',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Level ${state.currentLevel}',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Next level progress: ${state.levelProgress.toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const Text('Level 5', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: state.levelProgress / 100,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeCard(dynamic ach) {
    final bool isUnlocked = ach['unlocked'] ?? false;
    final String iconName = ach['icon'] ?? 'military_tech';

    IconData badgeIcon = Icons.military_tech;
    if (iconName == 'local_shipping') {
      badgeIcon = Icons.local_shipping;
    } else if (iconName == 'airport_shuttle') {
      badgeIcon = Icons.airport_shuttle;
    } else if (iconName == 'rocket_launch') {
      badgeIcon = Icons.rocket_launch;
    } else if (iconName == 'workspace_premium') {
      badgeIcon = Icons.workspace_premium;
    } else if (iconName == 'speed') {
      badgeIcon = Icons.speed;
    } else if (iconName == 'celebration') {
      badgeIcon = Icons.celebration;
    } else if (iconName == 'groups') {
      badgeIcon = Icons.groups;
    }

    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked ? const Color(0xFFFFF8F7) : const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isUnlocked ? AppColors.primary.withValues(alpha: 0.2) : const Color(0xFFE5E5E5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: isUnlocked ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFE5E5E5),
            child: Icon(badgeIcon, color: isUnlocked ? AppColors.primary : Colors.grey, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            ach['title'] ?? '',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isUnlocked ? AppColors.textPrimary : Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            ach['description'] ?? '',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: Colors.white, height: 1.3),
          ),
          if (isUnlocked && ach['unlocked_date'] != null) ...[
            const SizedBox(height: 6),
            Text(
              'Unlocked ${ach['unlocked_date']}',
              style: const TextStyle(fontSize: 8, color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );

    if (isUnlocked) {
      return card;
    } else {
      // Premium Grayscale Shader Effect
      return ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0,      0,      0,      1, 0,
        ]),
        child: card,
      );
    }
  }
}

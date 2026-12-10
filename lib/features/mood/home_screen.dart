import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/mood_log.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/mood_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/glass_card.dart';

/// Home Screen — Mood check-in dashboard with calming aesthetics.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int? _selectedIndex;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _displayName() {
    final user = ref.read(authNotifierProvider).user;
    final meta = user?.userMetadata?['display_name'];
    if (meta is String && meta.trim().isNotEmpty) return meta.trim();
    final email = user?.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'there';
  }

  Future<void> _logMood(_MoodItem item, int index) async {
    setState(() => _selectedIndex = index);
    try {
      await ref.read(moodRepositoryProvider).insertMood(item.label);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please sign in to log your mood.'),
            backgroundColor: AppColors.emergency,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.label} saved'),
          backgroundColor: item.color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());
    final recentMoods = ref.watch(recentMoodsProvider);
    final theme = Theme.of(context);
    final moods = _MoodItem.values;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AmbientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}, ${_displayName()}.',
                          style: theme.textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(today, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.6),
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.surfaceVariant,
                        child: Icon(
                          Icons.person_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How are you feeling today?',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List.generate(moods.length, (index) {
                        final item = moods[index];
                        final isSelected = _selectedIndex == index;
                        return GestureDetector(
                          onTap: () => _logMood(item, index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? item.color.withValues(alpha: 0.25)
                                  : AppColors.surfaceVariant,
                              border: Border.all(
                                color: isSelected
                                    ? item.color
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(item.icon, color: item.color, size: 22),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Recent Reflections', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 16),
              recentMoods.when(
                data: (moods) {
                  if (moods.isEmpty) {
                    return GlassCard(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Column(
                            children: [
                              const Text('🌱', style: TextStyle(fontSize: 40)),
                              const SizedBox(height: 12),
                              Text(
                                'No reflections yet',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Start by checking in above!',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: moods
                        .take(5)
                        .map((mood) => _RecentMoodTile(mood: mood))
                        .toList(),
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (e, _) => GlassCard(
                  child: Center(child: Text('Unable to load moods: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodItem {
  final String label;
  final IconData icon;
  final int score;
  final Color color;

  const _MoodItem({
    required this.label,
    required this.icon,
    required this.score,
    required this.color,
  });

  static const values = [
    _MoodItem(
      label: 'Radiant',
      icon: Icons.wb_sunny,
      score: 5,
      color: AppColors.moodGreat,
    ),
    _MoodItem(
      label: 'Calm',
      icon: Icons.cloud_queue,
      score: 4,
      color: AppColors.moodGood,
    ),
    _MoodItem(
      label: 'Fluid',
      icon: Icons.water_drop,
      score: 3,
      color: AppColors.moodOkay,
    ),
    _MoodItem(
      label: 'Restless',
      icon: Icons.air,
      score: 2,
      color: AppColors.moodBad,
    ),
    _MoodItem(
      label: 'Stormy',
      icon: Icons.thunderstorm,
      score: 1,
      color: AppColors.moodAwful,
    ),
  ];
}

class _RecentMoodTile extends StatelessWidget {
  final MoodLog mood;

  const _RecentMoodTile({required this.mood});

  String get _emoji {
    switch (mood.moodType.toLowerCase()) {
      case 'radiant':
        return '😄';
      case 'calm':
        return '😊';
      case 'fluid':
        return '😐';
      case 'restless':
        return '😟';
      case 'stormy':
        return '😢';
      default:
        return '😐';
    }
  }

  Color get _color {
    switch (mood.moodType.toLowerCase()) {
      case 'radiant':
        return AppColors.moodGreat;
      case 'calm':
        return AppColors.moodGood;
      case 'fluid':
        return AppColors.moodOkay;
      case 'restless':
        return AppColors.moodBad;
      case 'stormy':
        return AppColors.moodAwful;
      default:
        return AppColors.moodOkay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeAgo = _formatTimeAgo(mood.createdAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _color.withValues(alpha: 0.15),
                borderRadius: AppRadius.mdBorder,
              ),
              child: Center(
                child: Text(_emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mood.moodType,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  if ((mood.note ?? '').isNotEmpty)
                    Text(
                      mood.note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
            Text(
              timeAgo,
              style: TextStyle(color: AppColors.textHint, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dateTime);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/pill_button.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _dailyReminders = true;
  bool _darkMode = true;
  bool _focusMode = false;

  String _displayName() {
    final user = ref.read(authNotifierProvider).user;
    final meta = user?.userMetadata?['display_name'];
    if (meta is String && meta.trim().isNotEmpty) return meta.trim();
    return user?.email?.split('@').first ?? 'Guest';
  }

  String _memberSince() {
    final user = ref.read(authNotifierProvider).user;
    final created = user?.createdAt;
    if (created == null) return 'Member since 2024';
    final parsed = DateTime.tryParse(created);
    if (parsed == null) return 'Member since 2024';
    return 'Member since ${parsed.year}';
  }

  Future<void> _logout() async {
    await ref.read(authNotifierProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AmbientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.surfaceVariant,
                        child: Icon(
                          Icons.person_rounded,
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(_displayName(), style: theme.textTheme.headlineLarge),
                    const SizedBox(height: 4),
                    Text(
                      _memberSince(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _StatTile(
                      label: 'Days Streak',
                      value: '15',
                      fullWidth: true,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: const [
                        Expanded(
                          child: _StatTile(
                            label: 'Meditations',
                            value: '12',
                            fullWidth: false,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _StatTile(
                            label: 'Reflections',
                            value: '5',
                            fullWidth: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _ToggleRow(
                      label: 'Daily Reminders',
                      value: _dailyReminders,
                      onChanged: (val) => setState(() => _dailyReminders = val),
                    ),
                    const Divider(height: 24),
                    _ToggleRow(
                      label: 'Dark Mode',
                      value: _darkMode,
                      onChanged: (val) => setState(() => _darkMode = val),
                    ),
                    const Divider(height: 24),
                    _ToggleRow(
                      label: 'Focus Mode',
                      value: _focusMode,
                      onChanged: (val) => setState(() => _focusMode = val),
                    ),
                    const Divider(height: 24),
                    _NavRow(label: 'Privacy'),
                    const Divider(height: 24),
                    _NavRow(label: 'Subscription'),
                    const Divider(height: 24),
                    _NavRow(label: 'Help Center'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PillButton(
                label: 'Logout',
                onPressed: _logout,
                backgroundColor: AppColors.emergency,
                isOutlined: true,
                icon: Icons.logout_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final bool fullWidth;

  const _StatTile({
    required this.label,
    required this.value,
    required this.fullWidth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.lgBorder,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}

class _NavRow extends StatelessWidget {
  final String label;

  const _NavRow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
      ],
    );
  }
}

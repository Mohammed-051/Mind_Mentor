import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/pill_button.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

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
              Text('Resource Library', style: theme.textTheme.headlineLarge),
              const SizedBox(height: 6),
              Text(
                'Meditations, articles, and exercises',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.textHint),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search meditations, articles, exercises',
                          border: InputBorder.none,
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isActive = index == 0;
                    return PillButton(
                      label: category,
                      onPressed: () {},
                      height: 40,
                      backgroundColor: AppColors.primary,
                      isOutlined: !isActive,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended for You',
                    style: theme.textTheme.headlineMedium,
                  ),
                  TextButton(onPressed: () {}, child: const Text('See all')),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _recommended.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final item = _recommended[index];
                    return _RecommendedCard(item: item);
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Recent Articles & Guides',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              ..._articles.map(
                (article) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: AppRadius.mdBorder,
                          ),
                          child: Icon(article.icon, color: AppColors.primary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                article.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                article.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.bookmark_border_rounded,
                          color: AppColors.textHint,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  final _RecommendedItem item;

  const _RecommendedCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: AppRadius.lgBorder,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2A2F34), Color(0xFF111417)],
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.lgBorder,
                  color: Colors.black.withValues(alpha: 0.2),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Text(
                  item.category,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    item.duration,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedItem {
  final String title;
  final String category;
  final String duration;

  const _RecommendedItem({
    required this.title,
    required this.category,
    required this.duration,
  });
}

class _ArticleItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ArticleItem({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

const _categories = [
  'All',
  'Meditation',
  'Sleep',
  'Focus',
  'Stress',
  'Breathwork',
];

const _recommended = [
  _RecommendedItem(
    title: 'Deep Sleep Journey',
    category: 'Sleep',
    duration: '45 min',
  ),
  _RecommendedItem(
    title: 'Morning Clarity',
    category: 'Focus',
    duration: '12 min',
  ),
  _RecommendedItem(
    title: 'Calm Reset',
    category: 'Meditation',
    duration: '9 min',
  ),
];

const _articles = [
  _ArticleItem(
    title: 'Understanding Mindfulness',
    subtitle: '5 min read · Article',
    icon: Icons.self_improvement,
  ),
  _ArticleItem(
    title: 'Evening Wind Down',
    subtitle: '12 min read · Exercise',
    icon: Icons.nightlight_round,
  ),
  _ArticleItem(
    title: 'The Science of Stress',
    subtitle: '8 min read · Guide',
    icon: Icons.science,
  ),
];

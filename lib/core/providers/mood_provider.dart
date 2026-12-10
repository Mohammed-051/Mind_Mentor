import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mood_log.dart';
import '../services/mood_repository.dart';

final moodRepositoryProvider = Provider<MoodRepository>((ref) {
  return MoodRepository();
});

final recentMoodsProvider = StreamProvider<List<MoodLog>>((ref) {
  return ref.watch(moodRepositoryProvider).getRecentMoods();
});

final monthlyMoodsProvider = FutureProvider.family<List<MoodLog>, DateTime>((
  ref,
  month,
) async {
  return ref.watch(moodRepositoryProvider).getMoodsForMonth(month);
});

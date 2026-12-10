import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/mood_log.dart';

class MoodRepository {
  final SupabaseClient _client;

  MoodRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<void> insertMood(String moodType, {String? note}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    await _client.from('mood_logs').insert({
      'user_id': userId,
      'mood_type': moodType,
      'note': note,
    });
  }

  Stream<List<MoodLog>> getRecentMoods({int limit = 10}) {
    return _client
        .from('mood_logs')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(limit)
        .map(
          (rows) =>
              rows.map((row) => MoodLog.fromJson(row)).toList(growable: false),
        );
  }

  Future<List<MoodLog>> getMoodsForMonth(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    final rows = await _client
        .from('mood_logs')
        .select()
        .gte('created_at', start.toIso8601String())
        .lt('created_at', end.toIso8601String())
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => MoodLog.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }
}

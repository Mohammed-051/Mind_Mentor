import 'package:flutter_test/flutter_test.dart';
import 'package:mindmentor/core/models/mood_log.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('MoodLog', () {
    // ── fromJson Tests ─────────────────────────────────────────────────
    group('fromJson', () {
      test('parses standard Supabase row correctly', () {
        final json = createMoodLogJson(
          id: 'uuid-abc',
          userId: 'user-456',
          moodType: 'Radiant',
          note: 'Amazing day!',
          createdAt: DateTime(2026, 5, 8, 14, 30),
        );

        final mood = MoodLog.fromJson(json);

        expect(mood.id, 'uuid-abc');
        expect(mood.userId, 'user-456');
        expect(mood.moodType, 'Radiant');
        expect(mood.note, 'Amazing day!');
        expect(mood.createdAt, DateTime(2026, 5, 8, 14, 30));
      });

      test('handles null note by keeping it null', () {
        final json = createMoodLogJson();
        json['note'] = null;

        final mood = MoodLog.fromJson(json);
        expect(mood.note, isNull);
      });

      test('handles ISO 8601 date strings with timezone', () {
        final json = createMoodLogJson();
        json['created_at'] = '2026-05-08T14:30:00.000Z';

        final mood = MoodLog.fromJson(json);
        expect(mood.createdAt.year, 2026);
        expect(mood.createdAt.month, 5);
        expect(mood.createdAt.day, 8);
      });

      test('derives moodScore for known mood types', () {
        final map = {
          'Radiant': 5,
          'Calm': 4,
          'Fluid': 3,
          'Restless': 2,
          'Stormy': 1,
        };

        map.forEach((type, score) {
          final mood = MoodLog.fromJson(createMoodLogJson(moodType: type));
          expect(mood.moodScore, score);
        });
      });
    });

    // ── toJson Tests ───────────────────────────────────────────────────
    group('toJson', () {
      test('serializes to correct Supabase insert format', () {
        final mood = MoodLog(
          id: 'test-id',
          userId: 'user-789',
          moodType: 'Fluid',
          note: 'Just another day',
          createdAt: DateTime(2026, 5, 8, 10, 0),
        );

        final json = mood.toJson();

        expect(json['user_id'], 'user-789');
        expect(json['mood_type'], 'Fluid');
        expect(json['note'], 'Just another day');
      });

      test('does NOT include id in toJson (server-generated)', () {
        final mood = MoodLog(
          id: 'should-not-appear',
          userId: 'user-789',
          moodType: 'Stormy',
          note: null,
          createdAt: DateTime.now(),
        );

        final json = mood.toJson();
        expect(json.containsKey('id'), isFalse);
      });

      test('does NOT include created_at in toJson (server-generated)', () {
        final mood = MoodLog(
          id: 'test',
          userId: 'user',
          moodType: 'Calm',
          note: null,
          createdAt: DateTime.now(),
        );

        final json = mood.toJson();
        expect(json.containsKey('created_at'), isFalse);
      });
    });

    // ── Equality Tests ─────────────────────────────────────────────────
    group('equality', () {
      test('two MoodLogs with same id are equal', () {
        final a = MoodLog(
          id: 'same-id',
          userId: 'u1',
          moodType: 'Fluid',
          note: null,
          createdAt: DateTime(2026, 1, 1),
        );
        final b = MoodLog(
          id: 'same-id',
          userId: 'u2', // Different userId but same id
          moodType: 'Radiant',
          note: 'Different',
          createdAt: DateTime(2026, 2, 1),
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
      });

      test('two MoodLogs with different ids are not equal', () {
        final a = MoodLog(
          id: 'id-1',
          userId: 'u1',
          moodType: 'Fluid',
          note: null,
          createdAt: DateTime.now(),
        );
        final b = MoodLog(
          id: 'id-2',
          userId: 'u1',
          moodType: 'Fluid',
          note: null,
          createdAt: DateTime.now(),
        );

        expect(a, isNot(equals(b)));
      });
    });

    // ── copyWith Tests ─────────────────────────────────────────────────
    group('copyWith', () {
      test('creates a copy with modified fields', () {
        final original = MoodLog(
          id: 'test-id',
          userId: 'user-1',
          moodType: 'Fluid',
          note: 'Original',
          createdAt: DateTime(2026, 5, 1),
        );

        final copy = original.copyWith(moodType: 'Radiant');

        expect(copy.moodType, 'Radiant');
        expect(copy.id, 'test-id'); // Unchanged
        expect(copy.note, 'Original'); // Unchanged
      });
    });
  });
}

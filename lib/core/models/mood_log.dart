/// Immutable data model for mood log entries from Supabase `mood_logs` table.
class MoodLog {
  final String id;
  final String userId;
  final String moodType;
  final String? note;
  final DateTime createdAt;

  const MoodLog({
    required this.id,
    required this.userId,
    required this.moodType,
    required this.note,
    required this.createdAt,
  });

  /// Construct from Supabase row JSON.
  factory MoodLog.fromJson(Map<String, dynamic> json) {
    return MoodLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      moodType: json['mood_type'] as String,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Serialize to JSON for Supabase insert.
  Map<String, dynamic> toJson() {
    return {'user_id': userId, 'mood_type': moodType, 'note': note};
  }

  MoodLog copyWith({
    String? id,
    String? userId,
    String? moodType,
    String? note,
    DateTime? createdAt,
  }) {
    return MoodLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      moodType: moodType ?? this.moodType,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  int get moodScore => _scoreForType(moodType);

  static int _scoreForType(String moodType) {
    switch (moodType.toLowerCase()) {
      case 'radiant':
        return 5;
      case 'calm':
        return 4;
      case 'fluid':
        return 3;
      case 'restless':
        return 2;
      case 'stormy':
        return 1;
      default:
        return 3;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoodLog && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

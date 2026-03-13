enum SessionStatus { active, overtime, completed, abandoned }

class SessionEntity {
  const SessionEntity({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.baseDurationMin,
    required this.actualDurationMin,
    required this.overtimeMin,
    required this.status,
    required this.capturedBugId,
    required this.date,
  });

  final int id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int baseDurationMin;
  final int actualDurationMin;
  final int overtimeMin;
  final SessionStatus status;
  final int? capturedBugId;
  final String date;

  SessionEntity copyWith({
    int? id,
    DateTime? startedAt,
    DateTime? endedAt,
    int? baseDurationMin,
    int? actualDurationMin,
    int? overtimeMin,
    SessionStatus? status,
    int? capturedBugId,
    String? date,
    bool clearEndedAt = false,
    bool clearCapturedBugId = false,
  }) {
    return SessionEntity(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: clearEndedAt ? null : endedAt ?? this.endedAt,
      baseDurationMin: baseDurationMin ?? this.baseDurationMin,
      actualDurationMin: actualDurationMin ?? this.actualDurationMin,
      overtimeMin: overtimeMin ?? this.overtimeMin,
      status: status ?? this.status,
      capturedBugId: clearCapturedBugId
          ? null
          : capturedBugId ?? this.capturedBugId,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
      'baseDurationMin': baseDurationMin,
      'actualDurationMin': actualDurationMin,
      'overtimeMin': overtimeMin,
      'status': status.name,
      'capturedBugId': capturedBugId,
      'date': date,
    };
  }

  factory SessionEntity.fromJson(Map<String, dynamic> json) {
    return SessionEntity(
      id: json['id'] as int,
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: json['endedAt'] == null
          ? null
          : DateTime.parse(json['endedAt'] as String),
      baseDurationMin: json['baseDurationMin'] as int,
      actualDurationMin: json['actualDurationMin'] as int,
      overtimeMin: json['overtimeMin'] as int,
      status: SessionStatus.values.firstWhere(
        (SessionStatus value) => value.name == json['status'],
      ),
      capturedBugId: json['capturedBugId'] as int?,
      date: json['date'] as String,
    );
  }
}

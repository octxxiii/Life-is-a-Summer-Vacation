import 'evolution_rules.dart';

class CapturedBugEntity {
  const CapturedBugEntity({
    required this.id,
    required this.speciesId,
    required this.displayName,
    required this.rarity,
    required this.evolutionStage,
    required this.spriteKey,
    required this.overtimeMinutes,
    required this.caughtAt,
    required this.sessionId,
  });

  final int id;
  final String speciesId;
  final String displayName;
  final Rarity rarity;
  final EvolutionStage evolutionStage;
  final String spriteKey;
  final int overtimeMinutes;
  final DateTime caughtAt;
  final int sessionId;

  CapturedBugEntity copyWith({
    int? id,
    String? speciesId,
    String? displayName,
    Rarity? rarity,
    EvolutionStage? evolutionStage,
    String? spriteKey,
    int? overtimeMinutes,
    DateTime? caughtAt,
    int? sessionId,
  }) {
    return CapturedBugEntity(
      id: id ?? this.id,
      speciesId: speciesId ?? this.speciesId,
      displayName: displayName ?? this.displayName,
      rarity: rarity ?? this.rarity,
      evolutionStage: evolutionStage ?? this.evolutionStage,
      spriteKey: spriteKey ?? this.spriteKey,
      overtimeMinutes: overtimeMinutes ?? this.overtimeMinutes,
      caughtAt: caughtAt ?? this.caughtAt,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'speciesId': speciesId,
      'displayName': displayName,
      'rarity': rarity.name,
      'evolutionStage': evolutionStage.name,
      'spriteKey': spriteKey,
      'overtimeMinutes': overtimeMinutes,
      'caughtAt': caughtAt.toIso8601String(),
      'sessionId': sessionId,
    };
  }

  factory CapturedBugEntity.fromJson(Map<String, dynamic> json) {
    return CapturedBugEntity(
      id: json['id'] as int,
      speciesId: json['speciesId'] as String,
      displayName: json['displayName'] as String,
      rarity: Rarity.values.firstWhere(
        (Rarity value) => value.name == json['rarity'],
      ),
      evolutionStage: EvolutionStage.values.firstWhere(
        (EvolutionStage value) =>
            value.name == json['evolutionStage'],
      ),
      spriteKey: json['spriteKey'] as String,
      overtimeMinutes: json['overtimeMinutes'] as int,
      caughtAt: DateTime.parse(json['caughtAt'] as String),
      sessionId: json['sessionId'] as int,
    );
  }
}

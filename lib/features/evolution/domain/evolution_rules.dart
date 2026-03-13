import 'dart:math';

enum EvolutionStage { egg, larva, pupa, adult }

enum Rarity { common, uncommon, rare, epic, legendary }

class BugSpecies {
  const BugSpecies({
    required this.id,
    required this.displayName,
    required this.rarity,
    required this.spriteKey,
  });

  final String id;
  final String displayName;
  final Rarity rarity;
  final String spriteKey;
}

class EvolutionRules {
  const EvolutionRules._();

  static const Map<EvolutionStage, int> stageThresholdMinutes =
      <EvolutionStage, int>{
    EvolutionStage.egg: 0,
    EvolutionStage.larva: 5,
    EvolutionStage.pupa: 15,
    EvolutionStage.adult: 25,
  };

  static const Map<String, Map<Rarity, double>> rarityTables =
      <String, Map<Rarity, double>>{
    '25-34': <Rarity, double>{
      Rarity.common: 60,
      Rarity.uncommon: 25,
      Rarity.rare: 10,
      Rarity.epic: 4,
      Rarity.legendary: 1,
    },
    '35-44': <Rarity, double>{
      Rarity.common: 35,
      Rarity.uncommon: 30,
      Rarity.rare: 20,
      Rarity.epic: 10,
      Rarity.legendary: 5,
    },
    '45-59': <Rarity, double>{
      Rarity.common: 15,
      Rarity.uncommon: 25,
      Rarity.rare: 30,
      Rarity.epic: 20,
      Rarity.legendary: 10,
    },
    '60+': <Rarity, double>{
      Rarity.common: 5,
      Rarity.uncommon: 15,
      Rarity.rare: 25,
      Rarity.epic: 30,
      Rarity.legendary: 25,
    },
  };

  static const List<BugSpecies> speciesMaster = <BugSpecies>[
    BugSpecies(
      id: 'ant',
      displayName: '개미',
      rarity: Rarity.common,
      spriteKey: 'adult_common',
    ),
    BugSpecies(
      id: 'ladybug',
      displayName: '무당벌레',
      rarity: Rarity.uncommon,
      spriteKey: 'adult_common',
    ),
    BugSpecies(
      id: 'beetle',
      displayName: '사슴벌레',
      rarity: Rarity.rare,
      spriteKey: 'adult_common',
    ),
    BugSpecies(
      id: 'moth',
      displayName: '나방',
      rarity: Rarity.epic,
      spriteKey: 'adult_common',
    ),
    BugSpecies(
      id: 'firefly',
      displayName: '반딧불이',
      rarity: Rarity.legendary,
      spriteKey: 'adult_common',
    ),
    // c) 현실에서 조금 무섭게 느껴지는 곤충들
    BugSpecies(
      id: 'mantis',
      displayName: '사마귀',
      rarity: Rarity.epic,
      spriteKey: 'adult_mantis',
    ),
    // b) 날개가 화려한 곤충들
    BugSpecies(
      id: 'tiger_butterfly',
      displayName: '호랑나비',
      rarity: Rarity.rare,
      spriteKey: 'adult_swallowtail',
    ),
    // a) 딱정벌레 계열의 강렬한 곤충
    BugSpecies(
      id: 'rhinobeetle',
      displayName: '장수풍뎅이',
      rarity: Rarity.legendary,
      spriteKey: 'adult_rhinobeetle',
    ),
  ];

  static EvolutionStage getStage(int overtimeMinutes) {
    if (overtimeMinutes >= stageThresholdMinutes[EvolutionStage.adult]!) {
      return EvolutionStage.adult;
    }
    if (overtimeMinutes >= stageThresholdMinutes[EvolutionStage.pupa]!) {
      return EvolutionStage.pupa;
    }
    if (overtimeMinutes >= stageThresholdMinutes[EvolutionStage.larva]!) {
      return EvolutionStage.larva;
    }
    return EvolutionStage.egg;
  }

  static Rarity determineRarity(
    int overtimeMinutes,
    int streak, {
    Random? random,
  }) {
    final Random seededRandom = random ?? Random();
    final int clamped = overtimeMinutes.clamp(25, 120);
    final String bucket = clamped >= 60
        ? '60+'
        : clamped >= 45
            ? '45-59'
            : clamped >= 35
                ? '35-44'
                : '25-34';

    final Map<Rarity, double> weights =
        Map<Rarity, double>.from(rarityTables[bucket]!);
    if (streak >= 7) {
      weights[Rarity.rare] = weights[Rarity.rare]! * 1.5;
      weights[Rarity.epic] = weights[Rarity.epic]! * 1.5;
      weights[Rarity.legendary] = weights[Rarity.legendary]! * 1.5;
    }

    final double total = weights.values.fold<double>(0, (a, b) => a + b);
    double cursor = seededRandom.nextDouble() * total;
    for (final MapEntry<Rarity, double> entry in weights.entries) {
      cursor -= entry.value;
      if (cursor <= 0) {
        return entry.key;
      }
    }
    return Rarity.common;
  }

  static BugSpecies selectSpecies(
    Rarity rarity,
    Set<String> discovered, {
    Random? random,
  }) {
    final Random seededRandom = random ?? Random();
    final List<BugSpecies> pool = speciesMaster
        .where((BugSpecies species) => species.rarity == rarity)
        .toList();
    final List<BugSpecies> undiscovered = pool
        .where((BugSpecies species) => !discovered.contains(species.id))
        .toList();

    if (undiscovered.isNotEmpty && seededRandom.nextDouble() < 0.7) {
      return undiscovered[seededRandom.nextInt(undiscovered.length)];
    }
    return pool[seededRandom.nextInt(pool.length)];
  }
}

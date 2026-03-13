import '../../features/evolution/domain/evolution_rules.dart';

class EvolutionConfig {
  const EvolutionConfig._();

  static const Map<EvolutionStage, int> stageThresholdMinutes =
      EvolutionRules.stageThresholdMinutes;

  static const Map<String, Map<Rarity, double>> rarityTables =
      EvolutionRules.rarityTables;

  static const List<BugSpecies> speciesMaster = EvolutionRules.speciesMaster;
}

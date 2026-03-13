import 'package:flutter_test/flutter_test.dart';
import 'package:life_is_summer_vacation/features/evolution/domain/evolution_rules.dart';

void main() {
  group('EvolutionRules', () {
    test('returns expected stage thresholds', () {
      expect(EvolutionRules.getStage(0), EvolutionStage.egg);
      expect(EvolutionRules.getStage(5), EvolutionStage.larva);
      expect(EvolutionRules.getStage(15), EvolutionStage.pupa);
      expect(EvolutionRules.getStage(25), EvolutionStage.adult);
    });

    test('rarity simulation favors higher rarities with more overtime', () {
      int legendaryLow = 0;
      int legendaryHigh = 0;

      for (int i = 0; i < 1000; i += 1) {
        if (EvolutionRules.determineRarity(25, 0).name == 'legendary') {
          legendaryLow += 1;
        }
        if (EvolutionRules.determineRarity(80, 0).name == 'legendary') {
          legendaryHigh += 1;
        }
      }

      expect(legendaryHigh, greaterThan(legendaryLow));
    });

    test('streak bonus improves rare+ outcomes', () {
      int rarePlusWithoutStreak = 0;
      int rarePlusWithStreak = 0;

      for (int i = 0; i < 1000; i += 1) {
        final Rarity base = EvolutionRules.determineRarity(45, 0);
        final Rarity boosted = EvolutionRules.determineRarity(45, 7);
        if (base == Rarity.rare ||
            base == Rarity.epic ||
            base == Rarity.legendary) {
          rarePlusWithoutStreak += 1;
        }
        if (boosted == Rarity.rare ||
            boosted == Rarity.epic ||
            boosted == Rarity.legendary) {
          rarePlusWithStreak += 1;
        }
      }

      expect(rarePlusWithStreak, greaterThan(rarePlusWithoutStreak));
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../app/theme/pixel_text_style.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../shared/widgets/retro_scaffold.dart';
import '../data/bug_repository.dart';
import '../domain/bug_entity.dart';
import '../domain/evolution_rules.dart';
import '../../timer/presentation/widgets/bug_sprite_widget.dart';

class PokedexScreen extends ConsumerWidget {
  const PokedexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RetroScaffold(
      navIndex: 2,
      onNavTap: (int i) => navigateFromIndex(context, i),
      dialogText: '수집한 벌레들을 한눈에 볼 수 있다.',
      body: Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: RetroTheme.panel,
            child: Text('POKEDEX', style: PixelTextStyle.screenTitle),
          ),
          Expanded(
            child: FutureBuilder<List<CapturedBugEntity>>(
              future: ref.read(bugRepositoryProvider).getAll(),
              builder: (
                BuildContext context,
                AsyncSnapshot<List<CapturedBugEntity>> snapshot,
              ) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final List<CapturedBugEntity> bugs = snapshot.data ?? <CapturedBugEntity>[];
                final Map<String, List<CapturedBugEntity>> bySpecies =
                    <String, List<CapturedBugEntity>>{};
                for (final CapturedBugEntity bug in bugs) {
                  bySpecies.putIfAbsent(bug.speciesId, () => <CapturedBugEntity>[]).add(bug);
                }

                final List<_DexEntry> entries = <_DexEntry>[];
                int number = 1;
                for (final BugSpecies species in EvolutionRules.speciesMaster) {
                  final List<CapturedBugEntity> captured =
                      bySpecies[species.id] ?? <CapturedBugEntity>[];
                  final int bestOvertime = captured.isEmpty
                      ? 0
                      : captured
                          .map((CapturedBugEntity b) => b.overtimeMinutes)
                          .fold<int>(0, (int a, int b) => b > a ? b : a);
                  entries.add(
                    _DexEntry(
                      number: number,
                      species: species,
                      count: captured.length,
                      bestOvertime: bestOvertime,
                    ),
                  );
                  number += 1;
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: entries.length,
                  itemBuilder: (BuildContext context, int index) {
                    final _DexEntry entry = entries[index];
                    final bool discovered = entry.count > 0;
                    final Color rarityColor = _rarityColor(entry.species.rarity);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: RetroTheme.panel,
                          border: Border.all(
                            color: discovered ? rarityColor : RetroTheme.border,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: BugSpriteWidget(
                                stage: EvolutionStage.adult,
                                rarity: entry.species.rarity,
                                speciesId: entry.species.id,
                                size: 48,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'No.${entry.number.toString().padLeft(3, '0')} '
                                    '${discovered ? entry.species.displayName : '???'}',
                                    style: PixelTextStyle.body.copyWith(
                                      color: discovered
                                          ? RetroTheme.cream
                                          : RetroTheme.border,
                                    ),
                                  ),
                                  Text(
                                    discovered
                                        ? '잡은 횟수 ${entry.count}  최고 overtime +${entry.bestOvertime}min'
                                        : '아직 발견하지 못한 벌레다...',
                                    style: PixelTextStyle.caption,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              entry.species.rarity.name.toUpperCase(),
                              style: PixelTextStyle.tag.copyWith(
                                color: discovered ? rarityColor : RetroTheme.border,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Color _rarityColor(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return RetroTheme.cream;
      case Rarity.uncommon:
        return RetroTheme.hp;
      case Rarity.rare:
        return RetroTheme.water;
      case Rarity.epic:
        return const Color(0xFFC77DFF);
      case Rarity.legendary:
        return RetroTheme.accent;
    }
  }
}

class _DexEntry {
  const _DexEntry({
    required this.number,
    required this.species,
    required this.count,
    required this.bestOvertime,
  });

  final int number;
  final BugSpecies species;
  final int count;
  final int bestOvertime;
}


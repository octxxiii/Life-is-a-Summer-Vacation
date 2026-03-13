import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/pixel_text_style.dart';
import '../../../../app/theme/retro_theme.dart';
import '../../../evolution/domain/bug_entity.dart';
import '../../../evolution/domain/evolution_rules.dart';
import '../../../timer/presentation/widgets/bug_sprite_widget.dart';
import '../../domain/grass_tile_entity.dart';

class PokedexSheet extends StatelessWidget {
  const PokedexSheet({
    super.key,
    required this.tile,
    required this.bugs,
  });

  final GrassTile tile;
  final List<CapturedBugEntity> bugs;

  @override
  Widget build(BuildContext context) {
    final bool showAllSpecies = kDebugMode;
    final List<BugSpecies> allSpecies = EvolutionRules.speciesMaster;

    // Group bugs in this tile by species.
    final Map<String, List<CapturedBugEntity>> bySpecies =
        <String, List<CapturedBugEntity>>{};
    for (final CapturedBugEntity bug in bugs) {
      bySpecies.putIfAbsent(bug.speciesId, () => <CapturedBugEntity>[]).add(bug);
    }

    // Build Pokédex-style entries: one row per species.
    final Iterable<BugSpecies> visibleSpecies = showAllSpecies
        ? allSpecies
        : allSpecies.where((BugSpecies s) => bySpecies.containsKey(s.id));

    final List<_DexEntry> entries = <_DexEntry>[];
    int index = 1;
    for (final BugSpecies species in visibleSpecies) {
      final List<CapturedBugEntity> captured =
          bySpecies[species.id] ?? <CapturedBugEntity>[];
      final bool discovered = captured.isNotEmpty;
      final int count = captured.length;
      final int bestOvertime = discovered
          ? captured
              .map((CapturedBugEntity b) => b.overtimeMinutes)
              .fold<int>(0, (int a, int b) => b > a ? b : a)
          : 0;
      entries.add(
        _DexEntry(
          number: index,
          species: species,
          discovered: discovered,
          count: count,
          bestOvertime: bestOvertime,
        ),
      );
      index += 1;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RetroTheme.bgMid,
        border: Border.all(color: RetroTheme.border, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            showAllSpecies ? 'POKEDEX' : tile.date,
            style: PixelTextStyle.sectionTitle,
          ),
          const SizedBox(height: 6),
          if (!showAllSpecies)
            Text(
              'FOCUS ${tile.totalMinutes}min  SESSION ${tile.sessionCount}',
              style: PixelTextStyle.caption.copyWith(color: RetroTheme.accent),
            )
          else
            Text(
              'DEBUG: 모든 벌레 종을 도감에서 미리 볼 수 있습니다.',
              style: PixelTextStyle.caption.copyWith(color: RetroTheme.accent),
            ),
          const SizedBox(height: 10),
          Container(
            height: 2,
            color: RetroTheme.border,
          ),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            Text(
              'No catches yet.',
              style: PixelTextStyle.body.copyWith(color: RetroTheme.border),
            )
          else
            SizedBox(
              // Pokédex list area
              height: 320,
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (BuildContext context, int i) {
                  final _DexEntry entry = entries[i];
                  final Rarity rarity = entry.species.rarity;
                  final Color rarityColor = _rarityColor(rarity);
                  final bool discovered = entry.discovered || showAllSpecies;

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
                          // Mini sprite preview
                          SizedBox(
                            width: 40,
                            height: 40,
                            child: BugSpriteWidget(
                              stage: EvolutionStage.adult,
                              rarity: rarity,
                              speciesId: entry.species.id,
                              size: 40,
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
                            rarity.name.toUpperCase(),
                            style: PixelTextStyle.tag.copyWith(
                              color: discovered ? rarityColor : RetroTheme.border,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Color _rarityColor(Rarity rarity) {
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
    required this.discovered,
    required this.count,
    required this.bestOvertime,
  });

  final int number;
  final BugSpecies species;
  final bool discovered;
  final int count;
  final int bestOvertime;
}

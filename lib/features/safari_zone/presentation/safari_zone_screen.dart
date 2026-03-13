import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/pixel_text_style.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../shared/widgets/pixel_button.dart';
import '../../../shared/widgets/retro_scaffold.dart';
import '../../evolution/data/bug_repository.dart';
import '../../evolution/domain/bug_entity.dart';
import '../data/collection_repository.dart';
import '../domain/grass_tile_entity.dart';
import 'widgets/grass_grid_widget.dart';
import 'widgets/pokedex_sheet.dart';

class SafariZoneScreen extends ConsumerStatefulWidget {
  const SafariZoneScreen({super.key});

  @override
  ConsumerState<SafariZoneScreen> createState() => _SafariZoneScreenState();
}

class _SafariZoneScreenState extends ConsumerState<SafariZoneScreen> {
  DateTime _visibleMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<GrassTile>> tilesAsync =
        ref.watch(grassMapProvider(_visibleMonth));
    final AsyncValue<dynamic> collectionAsync =
        ref.watch(collectionSummaryProvider);

    return RetroScaffold(
      navIndex: 1,
      onNavTap: (int i) => _navigate(context, i),
      dialogText: '풀숲을 누르면 그날의 채집 기록을 볼 수 있다.',
      body: Column(
        children: <Widget>[
          // Title
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: RetroTheme.panel,
            child: Text('SAFARI ZONE', style: PixelTextStyle.screenTitle),
          ),
          // Month selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: RetroTheme.bgMid,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                PixelButton(
                  label: '<',
                  size: 28,
                  fillColor: RetroTheme.panel,
                  textColor: RetroTheme.cream,
                  onPressed: () {
                    setState(() {
                      _visibleMonth = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month - 1,
                        1,
                      );
                    });
                  },
                ),
                Text(
                  '${_visibleMonth.year}.${_visibleMonth.month.toString().padLeft(2, '0')}',
                  style: PixelTextStyle.sectionTitle,
                ),
                PixelButton(
                  label: '>',
                  size: 28,
                  fillColor: RetroTheme.panel,
                  textColor: RetroTheme.cream,
                  onPressed: () {
                    setState(() {
                      _visibleMonth = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month + 1,
                        1,
                      );
                    });
                  },
                ),
              ],
            ),
          ),
          // Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: tilesAsync.when(
                data: (List<GrassTile> tiles) => GrassGridWidget(
                  tiles: tiles,
                  onTileTap: (GrassTile tile) => _openPokedex(context, tile),
                ),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: Text(
                    'ERROR',
                    style:
                        PixelTextStyle.body.copyWith(color: RetroTheme.alert),
                  ),
                ),
              ),
            ),
          ),
          // Stats
          collectionAsync.when(
            data: (dynamic s) => Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: RetroTheme.panel,
              child: Text(
                'CAUGHT ${s.totalBugs}  '
                'FOCUS ${s.totalFocusMinutes}min  '
                'RATE ${(s.discoveryRate * 100).round()}%',
                style: PixelTextStyle.caption.copyWith(
                  color: RetroTheme.accent,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        break;
      case 2:
        context.go('/dex');
      case 3:
        context.go('/settings');
    }
  }

  Future<void> _openPokedex(BuildContext context, GrassTile tile) async {
    final List<CapturedBugEntity> bugs =
        await ref.read(bugRepositoryProvider).getAll();
    final List<CapturedBugEntity> filtered = bugs
        .where((CapturedBugEntity item) => tile.bugIds.contains(item.id))
        .toList();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: RetroTheme.bgMid,
      shape: const RoundedRectangleBorder(),
      builder: (_) => PokedexSheet(tile: tile, bugs: filtered),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../app/theme/pixel_text_style.dart';
import '../../../../app/theme/retro_theme.dart';
import '../../domain/grass_tile_entity.dart';

/// Contribution-style compact grid: one small cell per day, color = activity level.
/// Tap a day with activity to open that day's record (no per-cell "what" shown).
class GrassGridWidget extends StatelessWidget {
  const GrassGridWidget({
    super.key,
    required this.tiles,
    required this.onTileTap,
  });

  final List<GrassTile> tiles;
  final ValueChanged<GrassTile> onTileTap;

  static const int _columns = 7;
  static const double _cellPx = 14;
  static const double _spacing = 2;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RetroTheme.bgDark,
        border: Border.all(color: RetroTheme.border, width: 2),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: _columns * _cellPx + (_columns - 1) * _spacing,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiles.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                mainAxisSpacing: _spacing,
                crossAxisSpacing: _spacing,
                childAspectRatio: 1,
              ),
              itemBuilder: (BuildContext context, int index) {
                final GrassTile tile = tiles[index];
                return GestureDetector(
                  onTap: tile.grassLevel > 0 ? () => onTileTap(tile) : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _tileColor(tile.grassLevel),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text('Less', style: PixelTextStyle.caption),
              const SizedBox(width: 8),
              ...List<Widget>.generate(5, (int i) {
                return Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(left: 2),
                  decoration: BoxDecoration(
                    color: _tileColor(i),
                    borderRadius: BorderRadius.circular(1),
                  ),
                );
              }),
              const SizedBox(width: 8),
              Text('More', style: PixelTextStyle.caption),
            ],
          ),
        ],
      ),
    );
  }

  static Color _tileColor(int level) {
    switch (level) {
      case 0:
        return const Color(0xFF21262D);
      case 1:
        return const Color(0xFF2D4A2A);
      case 2:
        return const Color(0xFF3B6B35);
      case 3:
        return const Color(0xFF4A8C42);
      case 4:
        return const Color(0xFF5BA352);
      default:
        return const Color(0xFF21262D);
    }
  }
}

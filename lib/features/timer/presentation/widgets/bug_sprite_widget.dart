import 'package:flutter/material.dart';

import '../../../evolution/domain/evolution_rules.dart';
import 'bug_sprite_data.dart';

class BugSpriteWidget extends StatefulWidget {
  const BugSpriteWidget({
    super.key,
    required this.stage,
    this.rarity,
    this.speciesId,
    this.size = 144,
  });

  final EvolutionStage stage;
  final Rarity? rarity;
  final String? speciesId;
  final double size;

  @override
  State<BugSpriteWidget> createState() => _BugSpriteWidgetState();
}

class _BugSpriteWidgetState extends State<BugSpriteWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _wobble;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    // Sine-like left-right wobble: -1 → 1 → -1
    _wobble = Tween<double>(begin: -1, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Wobble intensity in pixels by stage (Pokemon-style idle).
  double get _wobblePixels {
    switch (widget.stage) {
      case EvolutionStage.egg:
        return 5;
      case EvolutionStage.larva:
        return 4;
      case EvolutionStage.pupa:
        return 2;
      case EvolutionStage.adult:
        return 3;
    }
  }

  /// Slight vertical bounce at wobble extremes (egg/larva).
  double _bounceY(double value) {
    if (widget.stage == EvolutionStage.egg ||
        widget.stage == EvolutionStage.larva) {
      // Slightly up when tilting (|value| near 1)
      return -2 * (1 - value.abs());
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _wobble,
      builder: (BuildContext context, Widget? child) {
        final double v = _wobble.value;
        final double dx = v * _wobblePixels;
        final double dy = _bounceY(v);
        return Transform.translate(
          offset: Offset(dx, dy),
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _BugPainter(
              stage: widget.stage,
              rarity: widget.rarity,
              speciesId: widget.speciesId,
            ),
          ),
        );
      },
    );
  }
}

class _BugPainter extends CustomPainter {
  const _BugPainter({
    required this.stage,
    required this.rarity,
    required this.speciesId,
  });

  final EvolutionStage stage;
  final Rarity? rarity;
  final String? speciesId;

  static const int _grid = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final BugSpriteSet set = BugSpriteCatalog.forSprite(
      stage: stage,
      speciesId: speciesId,
    );
    final BugSpritePalette palette = BugSpriteCatalog.paletteFor(
      stage: stage,
      rarity: rarity,
      speciesId: speciesId,
    );
    final BugSpriteFrame frame = set.frames.first;
    final double px = size.width / _grid;

    for (int y = 0; y < frame.rows.length; y += 1) {
      final String row = frame.rows[y];
      for (int x = 0; x < row.length; x += 1) {
        final Color? color = _colorFor(row[x], palette);
        if (color == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * px, y * px, px, px),
          Paint()..color = color,
        );
      }
    }
  }

  Color? _colorFor(String ch, BugSpritePalette palette) {
    switch (ch) {
      case '.':
        return null;
      case 'B':
      case 'b':
        return palette.body;
      case 'd':
      case 'D':
      case 'x':
      case 'h':
        return palette.dark;
      case 'L':
        return palette.light;
      case 'E':
      case 'e':
        return palette.eye;
      case 's':
        return palette.spot;
      case 'w':
        return palette.wing;
      case 't':
        return palette.branch;
      case 'G':
        return palette.glow;
      default:
        return palette.body;
    }
  }

  @override
  bool shouldRepaint(covariant _BugPainter oldDelegate) {
    return oldDelegate.stage != stage ||
        oldDelegate.rarity != rarity ||
        oldDelegate.speciesId != speciesId;
  }
}

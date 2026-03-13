import 'package:flutter/material.dart';

import '../../../../app/theme/retro_theme.dart';
import '../../../../shared/widgets/pixel_button.dart';

class GameboyDpad extends StatelessWidget {
  const GameboyDpad({
    super.key,
    this.onUp,
    this.onDown,
    this.onLeft,
    this.onRight,
  });

  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback? onLeft;
  final VoidCallback? onRight;

  static const double _btnSize = 44;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        PixelButton(label: '▲', onPressed: onUp, size: _btnSize),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PixelButton(label: '◄', onPressed: onLeft, size: _btnSize),
            const SizedBox(width: 2),
            const _DpadCenter(size: _btnSize),
            const SizedBox(width: 2),
            PixelButton(label: '►', onPressed: onRight, size: _btnSize),
          ],
        ),
        const SizedBox(height: 2),
        PixelButton(label: '▼', onPressed: onDown, size: _btnSize),
      ],
    );
  }
}

class _DpadCenter extends StatelessWidget {
  const _DpadCenter({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          color: RetroTheme.panel,
          border: Border.fromBorderSide(
            BorderSide(color: RetroTheme.border, width: 3),
          ),
        ),
      ),
    );
  }
}

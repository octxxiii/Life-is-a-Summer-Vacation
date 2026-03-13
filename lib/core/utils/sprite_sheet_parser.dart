import 'dart:ui';

class SpriteSheetParser {
  const SpriteSheetParser({
    required this.frameWidth,
    required this.frameHeight,
    required this.columns,
  });

  final double frameWidth;
  final double frameHeight;
  final int columns;

  Rect frameRect(int frameIndex) {
    final int row = frameIndex ~/ columns;
    final int column = frameIndex % columns;
    return Rect.fromLTWH(
      column * frameWidth,
      row * frameHeight,
      frameWidth,
      frameHeight,
    );
  }
}

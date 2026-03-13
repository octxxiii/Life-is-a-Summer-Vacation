import 'package:flutter/material.dart';

import '../../../../app/theme/pixel_text_style.dart';

class PixelTimerDisplay extends StatelessWidget {
  const PixelTimerDisplay({
    super.key,
    required this.remaining,
    required this.overtime,
  });

  final Duration remaining;
  final Duration overtime;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(_format(remaining), style: PixelTextStyle.timer),
        const SizedBox(height: 8),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: overtime > Duration.zero
              ? PixelTextStyle.overtime
              : PixelTextStyle.body,
          child: Text(
            overtime > Duration.zero ? '+${_format(overtime)}' : '집중 중',
          ),
        ),
      ],
    );
  }

  String _format(Duration duration) {
    final int totalSeconds = duration.inSeconds;
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

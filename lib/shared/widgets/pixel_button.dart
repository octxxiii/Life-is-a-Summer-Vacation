import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/pixel_text_style.dart';
import '../../app/theme/retro_theme.dart';

class PixelButton extends StatelessWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = 52,
    this.fillColor = RetroTheme.accent,
    this.textColor = RetroTheme.textDark,
  });

  final String label;
  final VoidCallback? onPressed;
  final double size;
  final Color fillColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;
    return Opacity(
      opacity: isDisabled ? 0.35 : 1.0,
      child: GestureDetector(
        onTap: isDisabled
            ? null
            : () {
                HapticFeedback.lightImpact();
                onPressed?.call();
              },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fillColor,
            border: Border.all(color: RetroTheme.bgDark, width: 2),
            boxShadow: isDisabled
                ? null
                : const <BoxShadow>[
                    BoxShadow(
                      color: Colors.black38,
                      blurRadius: 0,
                      offset: Offset(2, 2),
                    ),
                  ],
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                label,
                style: PixelTextStyle.button.copyWith(color: textColor),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

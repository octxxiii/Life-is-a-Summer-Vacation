import 'package:flutter/material.dart';

import '../../app/theme/pixel_text_style.dart';
import '../../app/theme/retro_theme.dart';

class RetroScaffold extends StatelessWidget {
  const RetroScaffold({
    super.key,
    required this.body,
    this.dialogText,
    required this.navIndex,
    required this.onNavTap,
    this.actions,
  });

  final Widget body;
  final String? dialogText;
  final int navIndex;
  final ValueChanged<int> onNavTap;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetroTheme.bgDark,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(child: body),
            if (dialogText != null) _DialogBox(text: dialogText!),
            if (actions != null && actions!.isNotEmpty)
              _ActionBar(actions: actions!),
            _GameNav(activeIndex: navIndex, onTap: onNavTap),
          ],
        ),
      ),
    );
  }
}

class _DialogBox extends StatelessWidget {
  const _DialogBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RetroTheme.bgMid,
        border: Border.all(color: RetroTheme.cream, width: 3),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '\u25B6 ',
            style: PixelTextStyle.body.copyWith(color: RetroTheme.accent),
          ),
          Expanded(
            child: Text(text, style: PixelTextStyle.body),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: RetroTheme.panel,
        border: Border.all(color: RetroTheme.border, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < actions.length; i += 1) ...<Widget>[
            if (i > 0) const SizedBox(width: 12),
            actions[i],
          ],
        ],
      ),
    );
  }
}

class _GameNav extends StatelessWidget {
  const _GameNav({required this.activeIndex, required this.onTap});

  final int activeIndex;
  final ValueChanged<int> onTap;

  static const List<String> _labels = <String>['TIMER', 'MAP', 'DEX', 'CAMP'];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: RetroTheme.bgMid,
        border: Border.all(color: RetroTheme.border, width: 2),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _labels.length; i += 1)
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == activeIndex
                        ? RetroTheme.accent
                        : Colors.transparent,
                    border: i == activeIndex
                        ? Border.all(color: RetroTheme.bgDark, width: 2)
                        : null,
                  ),
                  child: Text(
                    _labels[i],
                    textAlign: TextAlign.center,
                    style: PixelTextStyle.button.copyWith(
                      color: i == activeIndex
                          ? RetroTheme.textDark
                          : RetroTheme.border,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

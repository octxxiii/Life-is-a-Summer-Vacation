import 'package:flutter/material.dart';

class EvolutionAnimation extends StatelessWidget {
  const EvolutionAnimation({
    super.key,
    required this.child,
    required this.isActive,
  });

  final Widget child;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 300),
      scale: isActive ? 1.08 : 1,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isActive ? 1 : 0.88,
        child: child,
      ),
    );
  }
}

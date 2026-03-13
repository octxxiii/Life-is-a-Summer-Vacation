import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<HapticService> hapticServiceProvider =
    Provider<HapticService>((ref) => const HapticService());

class HapticService {
  const HapticService();

  Future<void> dpadTap() => HapticFeedback.lightImpact();

  Future<void> evolutionImpact() => HapticFeedback.heavyImpact();

  Future<void> catchComplete() => HapticFeedback.vibrate();
}

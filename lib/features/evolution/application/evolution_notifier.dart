import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/haptic_service.dart';
import '../../../core/services/native_timer_bridge.dart';
import '../../user/data/user_repository.dart';
import '../data/bug_repository.dart';
import '../domain/bug_entity.dart';
import '../domain/evolution_rules.dart';

final StateNotifierProvider<EvolutionNotifier, EvolutionState>
    evolutionProvider =
    StateNotifierProvider<EvolutionNotifier, EvolutionState>(
  (ref) => EvolutionNotifier(
    bugRepository: ref.watch(bugRepositoryProvider),
    hapticService: ref.watch(hapticServiceProvider),
    nativeTimerBridge: ref.watch(nativeTimerBridgeProvider),
    userRepository: ref.watch(userRepositoryProvider),
  ),
);

class EvolutionState {
  const EvolutionState({
    required this.currentStage,
    required this.currentRarity,
    required this.previewSpecies,
    required this.overtimeElapsed,
    required this.streak,
  });

  const EvolutionState.initial()
      : currentStage = EvolutionStage.egg,
        currentRarity = null,
        previewSpecies = null,
        overtimeElapsed = Duration.zero,
        streak = 0;

  final EvolutionStage currentStage;
  final Rarity? currentRarity;
  final BugSpecies? previewSpecies;
  final Duration overtimeElapsed;
  final int streak;

  EvolutionState copyWith({
    EvolutionStage? currentStage,
    Rarity? currentRarity,
    BugSpecies? previewSpecies,
    Duration? overtimeElapsed,
    int? streak,
    bool clearPreview = false,
  }) {
    return EvolutionState(
      currentStage: currentStage ?? this.currentStage,
      currentRarity: currentRarity ?? this.currentRarity,
      previewSpecies: clearPreview ? null : previewSpecies ?? this.previewSpecies,
      overtimeElapsed: overtimeElapsed ?? this.overtimeElapsed,
      streak: streak ?? this.streak,
    );
  }
}

class EvolutionNotifier extends StateNotifier<EvolutionState> {
  EvolutionNotifier({
    required BugRepository bugRepository,
    required HapticService hapticService,
    required NativeTimerBridge nativeTimerBridge,
    required UserRepository userRepository,
  })  : _bugRepository = bugRepository,
        _hapticService = hapticService,
        _nativeTimerBridge = nativeTimerBridge,
        _userRepository = userRepository,
        super(const EvolutionState.initial());

  final BugRepository _bugRepository;
  final HapticService _hapticService;
  final NativeTimerBridge _nativeTimerBridge;
  final UserRepository _userRepository;

  Future<void> updateOvertime(Duration overtime) async {
    final EvolutionStage newStage = EvolutionRules.getStage(overtime.inMinutes);
    if (newStage != state.currentStage) {
      await _hapticService.evolutionImpact();
      await _nativeTimerBridge.updateEvolution(
        stage: newStage.name,
        spriteKey: newStage.name,
      );
    }

    Rarity? rarity = state.currentRarity;
    BugSpecies? preview = state.previewSpecies;
    int streak = state.streak;
    if (newStage == EvolutionStage.adult) {
      final user = await _userRepository.getUser();
      final Set<String> discovered = await _bugRepository.getDiscoveredSpecies();
      streak = user.currentStreak;
      rarity = EvolutionRules.determineRarity(overtime.inMinutes, streak);
      preview = EvolutionRules.selectSpecies(rarity, discovered);
    }

    state = state.copyWith(
      currentStage: newStage,
      currentRarity: rarity,
      previewSpecies: preview,
      overtimeElapsed: overtime,
      streak: streak,
    );
  }

  Future<CapturedBugEntity> finalizeCatch(int sessionId) async {
    final BugSpecies species =
        state.previewSpecies ?? EvolutionRules.speciesMaster.first;
    final Rarity rarity = state.currentRarity ?? Rarity.common;
    final CapturedBugEntity bug = CapturedBugEntity(
      id: DateTime.now().millisecondsSinceEpoch,
      speciesId: species.id,
      displayName: species.displayName,
      rarity: rarity,
      evolutionStage: state.currentStage,
      spriteKey: species.spriteKey,
      overtimeMinutes: state.overtimeElapsed.inMinutes,
      caughtAt: DateTime.now().toUtc(),
      sessionId: sessionId,
    );
    final CapturedBugEntity saved = await _bugRepository.save(bug);
    state = const EvolutionState.initial();
    return saved;
  }

  void reset() {
    state = const EvolutionState.initial();
  }
}

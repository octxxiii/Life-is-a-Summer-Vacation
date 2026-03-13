import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/pixel_text_style.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../core/services/native_timer_bridge.dart';
import '../../../shared/widgets/pixel_button.dart';
import '../../../shared/widgets/retro_scaffold.dart';
import '../../evolution/application/evolution_notifier.dart';
import '../../evolution/domain/evolution_rules.dart';
import '../../evolution/presentation/evolution_animation.dart';
import '../application/timer_notifier.dart';
import '../domain/timer_state.dart';
import 'widgets/bug_sprite_widget.dart';
import 'widgets/pixel_timer_display.dart';

class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({
    super.key,
    this.resumeOnOpen = false,
  });

  final bool resumeOnOpen;

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        ref.read(timerProvider.notifier).recoverFromBackground();
      },
    );
    NativeTimerBridge.registerTimerCompleteHandler(
      ref.read(timerProvider.notifier).stopAndCatch,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(timerProvider.notifier).recoverFromBackground();
    });
  }

  @override
  void dispose() {
    NativeTimerBridge.registerTimerCompleteHandler(null);
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TimerState ts = ref.watch(timerProvider);
    final EvolutionState es = ref.watch(evolutionProvider);
    final TimerNotifier notifier = ref.read(timerProvider.notifier);

    return RetroScaffold(
      navIndex: 0,
      onNavTap: (int i) => _navigate(context, i),
      dialogText: _dialogText(ts, es),
      actions: <Widget>[
        if (ts.isRunning) ...[
          PixelButton(
            label: ts.isPaused ? 'RESUME' : 'PAUSE',
            onPressed: ts.isPaused ? notifier.resume : notifier.pause,
            size: 48,
            fillColor: RetroTheme.panel,
            textColor: RetroTheme.cream,
          ),
          PixelButton(
            label: 'STOP',
            onPressed: notifier.stopAndCatch,
            size: 56,
          ),
        ] else
          PixelButton(
            label: 'START',
            onPressed: notifier.startFocus,
            size: 56,
          ),
      ],
      body: Container(
        color: RetroTheme.bgDark,
        child: Column(
          children: <Widget>[
            // Top status bar
            _StatusBar(phase: _phaseLabel(ts), stage: es.currentStage.name),
            // Main game view
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0xFF1A2838),
                      Color(0xFF0E1E10),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    PixelTimerDisplay(
                      remaining: ts.remaining,
                      overtime: ts.overtime,
                    ),
                    const SizedBox(height: 24),
                    EvolutionAnimation(
                      isActive: ts.phase == TimerPhase.overtime,
                      child: BugSpriteWidget(
                        stage: es.currentStage,
                        rarity: es.currentRarity,
                        speciesId: es.previewSpecies?.id,
                        size: 120,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      es.previewSpecies?.displayName ?? '???',
                      style: PixelTextStyle.sectionTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _flavorText(ts, es),
                      style: PixelTextStyle.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        break;
      case 1:
        context.go('/safari');
      case 2:
        context.go('/dex');
      case 3:
        context.go('/settings');
    }
  }

  String _dialogText(TimerState ts, EvolutionState es) {
    if (!ts.isRunning) {
      return '풀숲에서 곤충을 기다리고 있다...';
    }
    if (ts.isPaused) {
      return '잠시 멈춰 있다. 다시 시작할까?';
    }
    if (ts.phase == TimerPhase.overtime) {
      return '${es.currentStage.name}(으)로 진화하고 있다!';
    }
    return '채집 중... 조용히 기다리면 곤충을 만날 수 있다.';
  }

  String _phaseLabel(TimerState ts) {
    if (ts.isPaused) return 'PAUSED';
    switch (ts.phase) {
      case TimerPhase.idle:
        return 'IDLE';
      case TimerPhase.focus:
        return 'FOCUS';
      case TimerPhase.overtime:
        return 'OVERTIME';
      case TimerPhase.completed:
        return 'COMPLETE';
    }
  }

  String _flavorText(TimerState ts, EvolutionState es) {
    if (!ts.isRunning) return '매미 소리가 들린다...';
    if (ts.phase == TimerPhase.overtime) {
      return '더 오래 머무르면 희귀종을 만날지도.';
    }
    return '풀숲이 바스락거린다...';
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.phase, required this.stage});

  final String phase;
  final String stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: RetroTheme.panel,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(phase, style: PixelTextStyle.tag),
          Text(
            stage.toUpperCase(),
            style: PixelTextStyle.tag,
          ),
        ],
      ),
    );
  }
}

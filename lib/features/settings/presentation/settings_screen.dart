import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme/pixel_text_style.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../core/services/cloud_backup_service.dart';
import '../../../shared/widgets/pixel_button.dart';
import '../../../shared/widgets/retro_scaffold.dart';
import '../../evolution/data/bug_repository.dart';
import '../../timer/data/session_repository.dart';
import '../../user/data/user_repository.dart';
import '../../user/domain/user_entity.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _soundOn = true;
  bool _hapticOn = true;
  int _focusLengthMinutes = 25;
  DateTime? _lastBackupTime;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final UserEntity user = await ref.read(userRepositoryProvider).getUser();
    final DateTime? lastBackupTime =
        await ref.read(cloudBackupServiceProvider).getLastBackupTime();
    if (!mounted) return;
    setState(() {
      _soundOn = user.settings.soundOn;
      _hapticOn = user.settings.hapticOn;
      _focusLengthMinutes = user.settings.focusLengthMinutes;
      _lastBackupTime = lastBackupTime;
    });
    await prefs.setBool('settings_sound_on', _soundOn);
    await prefs.setBool('settings_haptic_on', _hapticOn);
    await prefs.setInt('settings_focus_length', _focusLengthMinutes);
  }

  Future<void> _persistPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('settings_sound_on', _soundOn);
    await prefs.setBool('settings_haptic_on', _hapticOn);
    await prefs.setInt('settings_focus_length', _focusLengthMinutes);
    await ref.read(userRepositoryProvider).updateSettings(
          UserSettingsEntity(
            focusLengthMinutes: _focusLengthMinutes,
            soundOn: _soundOn,
            hapticOn: _hapticOn,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final CloudBackupService backupService =
        ref.watch(cloudBackupServiceProvider);

    return RetroScaffold(
      navIndex: 3,
      onNavTap: (int i) => _navigate(context, i),
      dialogText: '장비와 기록을 정리할 수 있다.',
      body: Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: RetroTheme.panel,
            child: Text('CAMP', style: PixelTextStyle.screenTitle),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: <Widget>[
                _Row(
                  label: 'SOUND',
                  child: PixelButton(
                    label: _soundOn ? 'ON' : 'OFF',
                    onPressed: () {
                      setState(() => _soundOn = !_soundOn);
                      _persistPrefs();
                    },
                    size: 40,
                    fillColor:
                        _soundOn ? RetroTheme.hp : RetroTheme.panel,
                    textColor:
                        _soundOn ? RetroTheme.textDark : RetroTheme.cream,
                  ),
                ),
                _Row(
                  label: 'HAPTIC',
                  child: PixelButton(
                    label: _hapticOn ? 'ON' : 'OFF',
                    onPressed: () {
                      setState(() => _hapticOn = !_hapticOn);
                      _persistPrefs();
                    },
                    size: 40,
                    fillColor:
                        _hapticOn ? RetroTheme.hp : RetroTheme.panel,
                    textColor:
                        _hapticOn ? RetroTheme.textDark : RetroTheme.cream,
                  ),
                ),
                _Row(
                  label: 'FOCUS',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      PixelButton(
                        label: '-',
                        onPressed: _focusLengthMinutes <= 15
                            ? null
                            : () {
                                setState(() => _focusLengthMinutes -= 5);
                                _persistPrefs();
                              },
                        size: 28,
                        fillColor: RetroTheme.panel,
                        textColor: RetroTheme.cream,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${_focusLengthMinutes}m',
                          style: PixelTextStyle.sectionTitle,
                        ),
                      ),
                      PixelButton(
                        label: '+',
                        onPressed: _focusLengthMinutes >= 60
                            ? null
                            : () {
                                setState(() => _focusLengthMinutes += 5);
                                _persistPrefs();
                              },
                        size: 28,
                        fillColor: RetroTheme.panel,
                        textColor: RetroTheme.cream,
                      ),
                    ],
                  ),
                ),
                const _Divider(),
                _Row(
                  label: 'SAVE',
                  child: PixelButton(
                    label: 'GO',
                    onPressed: () async {
                      await backupService.backup();
                      final DateTime? t =
                          await backupService.getLastBackupTime();
                      if (!mounted) return;
                      setState(() => _lastBackupTime = t);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved.')),
                      );
                    },
                    size: 36,
                  ),
                ),
                _Row(
                  label: 'LOAD',
                  child: PixelButton(
                    label: 'GO',
                    onPressed: () async {
                      await backupService.restore();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Loaded.')),
                      );
                    },
                    size: 36,
                  ),
                ),
                if (_lastBackupTime != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Text(
                      'LAST: ${_lastBackupTime!.toLocal().toString().substring(0, 16)}',
                      style: PixelTextStyle.caption,
                    ),
                  ),
                const _Divider(),
                _Row(
                  label: 'RESET',
                  child: PixelButton(
                    label: 'DEL',
                    onPressed: () async {
                      await ref.read(sessionRepositoryProvider).clearAll();
                      await ref.read(bugRepositoryProvider).clearAll();
                      await ref.read(userRepositoryProvider).clearProgress();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All data cleared.')),
                      );
                    },
                    size: 36,
                    fillColor: RetroTheme.alert,
                    textColor: RetroTheme.cream,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/safari');
      case 2:
        context.go('/dex');
      case 3:
        break;
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: PixelTextStyle.body),
          child,
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(height: 2, color: RetroTheme.border),
    );
  }
}

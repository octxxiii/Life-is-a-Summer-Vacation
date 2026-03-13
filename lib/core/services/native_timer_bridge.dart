import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<NativeTimerBridge> nativeTimerBridgeProvider =
    Provider<NativeTimerBridge>((ref) => const NativeTimerBridge());

class NativeTimerBridge {
  const NativeTimerBridge();

  static const MethodChannel _channel = MethodChannel('com.app.lisv/timer');
  static Future<void> Function()? _timerCompleteHandler;

  static void registerTimerCompleteHandler(
    Future<void> Function()? handler,
  ) {
    _timerCompleteHandler = handler;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'onTimerComplete') {
        await _timerCompleteHandler?.call();
      }
      return null;
    });
  }

  Future<void> startTimer({
    required int startedAtEpochMs,
    required int baseDurationMin,
  }) async {
    try {
      await _channel.invokeMethod<void>(
        'startTimer',
        <String, dynamic>{
          'startedAt': startedAtEpochMs,
          'baseDurationMin': baseDurationMin,
        },
      );
    } on PlatformException {
      // Native integration is optional because epoch recovery is authoritative.
    } on MissingPluginException {
      // Native integration is optional because epoch recovery is authoritative.
    }
  }

  Future<void> updateEvolution({
    required String stage,
    required String spriteKey,
  }) async {
    try {
      await _channel.invokeMethod<void>(
        'updateEvolution',
        <String, dynamic>{
          'stage': stage,
          'spriteKey': spriteKey,
        },
      );
    } on PlatformException {
      // Silent fallback keeps Dart-side timer authoritative.
    } on MissingPluginException {
      // Silent fallback keeps Dart-side timer authoritative.
    }
  }

  Future<void> stopTimer() async {
    try {
      await _channel.invokeMethod<void>('stopTimer');
    } on PlatformException {
      // Silent fallback keeps Dart-side timer authoritative.
    } on MissingPluginException {
      // Silent fallback keeps Dart-side timer authoritative.
    }
  }

  Future<Map<String, dynamic>> getTimerState() async {
    try {
      final Map<Object?, Object?>? result =
          await _channel.invokeMapMethod<Object?, Object?>('getTimerState');
      return result?.map(
            (Object? key, Object? value) => MapEntry(
              key.toString(),
              value,
            ),
          ) ??
          <String, dynamic>{};
    } on PlatformException {
      return <String, dynamic>{};
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }
}

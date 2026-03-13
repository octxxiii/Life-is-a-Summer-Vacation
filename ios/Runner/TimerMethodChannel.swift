import Flutter
import Foundation

final class TimerMethodChannel {
    private static var timerChannel: FlutterMethodChannel?

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.app.lisv/timer",
            binaryMessenger: registrar.messenger()
        )
        timerChannel = channel
        let manager = TimerManager()

        channel.setMethodCallHandler { call, result in
            switch call.method {
            case "startTimer":
                manager.start(call.arguments as? [String: Any] ?? [:])
                result(nil)
            case "stopTimer":
                manager.stop()
                result(nil)
            case "updateEvolution":
                manager.updateEvolution(call.arguments as? [String: Any] ?? [:])
                result(nil)
            case "getTimerState":
                result(manager.currentState())
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    static func notifyTimerComplete() {
        timerChannel?.invokeMethod("onTimerComplete", arguments: [:])
    }
}

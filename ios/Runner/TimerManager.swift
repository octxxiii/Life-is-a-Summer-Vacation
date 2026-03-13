import BackgroundTasks
import Foundation
import UserNotifications

final class TimerManager {
    private var activePayload: [String: Any] = [:]
    private var startedAtEpochMs: Int64?
    private var baseDurationMin: Int = 25

    func start(_ payload: [String: Any]) {
        activePayload = payload
        startedAtEpochMs = payload["startedAt"] as? Int64
        if let duration = payload["baseDurationMin"] as? Int {
            baseDurationMin = duration
        }
        scheduleFocusNotification(payload)
    }

    func stop() {
        activePayload = [:]
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["lisv_focus_complete"]
        )
    }

    func updateEvolution(_ payload: [String: Any]) {
        activePayload.merge(payload) { _, new in new }
    }

    func currentState() -> [String: Any] {
        var state = activePayload
        state["isRunning"] = !activePayload.isEmpty
        if let startedAtEpochMs {
            let now = Int64(Date().timeIntervalSince1970 * 1000)
            state["elapsedMs"] = now - startedAtEpochMs
        }
        return state
    }

    private func scheduleFocusNotification(_ payload: [String: Any]) {
        let content = UNMutableNotificationContent()
        content.title = "집중 완료"
        content.body = "벌레가 다음 단계로 진화할 준비를 마쳤어요."
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 25 * 60, repeats: false)
        let request = UNNotificationRequest(
            identifier: "lisv_focus_complete",
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    func handleFocusTimerComplete() {
        TimerMethodChannel.notifyTimerComplete()
    }
}

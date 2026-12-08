import ActivityKit
import Foundation

/// Dynamic Island: пока Zayn думает — маскот в «острове», потом ответ.
enum LiveActivities {
    typealias ZaynActivity = Activity<ZaynActivityAttributes>

    static var enabled: Bool {
        UserDefaults.standard.object(forKey: "liveActivity") as? Bool ?? true
    }

    static func start(question: String) -> ZaynActivity? {
        guard enabled, ActivityAuthorizationInfo().areActivitiesEnabled else { return nil }
        let state = ZaynActivityAttributes.ContentState(phase: .thinking, text: "Думаю…")
        return try? Activity.request(
            attributes: ZaynActivityAttributes(question: question),
            content: ActivityContent(state: state, staleDate: nil),
            pushType: nil
        )
    }

    /// Показать результат, а через несколько секунд убрать из «острова».
    /// На экране блокировки ответ остаётся ещё полторы минуты.
    static func finish(_ activity: ZaynActivity?, phase: ZaynPhase, text: String) {
        guard let activity else { return }
        let state = ZaynActivityAttributes.ContentState(phase: phase, text: String(text.prefix(400)))
        let content = ActivityContent(state: state, staleDate: nil)
        Task {
            await activity.update(
                content,
                alertConfiguration: AlertConfiguration(
                    title: "Zayn",
                    body: LocalizedStringResource(stringLiteral: phase.title),
                    sound: .default
                )
            )
            try? await Task.sleep(for: .seconds(8))
            await activity.end(content, dismissalPolicy: .after(.now.addingTimeInterval(90)))
        }
    }

    /// Пример без ключа и без запроса — посмотреть, как выглядит «остров».
    static func demo() {
        let activity = start(question: "Какая завтра погода?")
        Task {
            try? await Task.sleep(for: .seconds(4))
            finish(activity, phase: .done, text: "Это пример: так в Dynamic Island появится ответ Zayn.")
        }
    }
}

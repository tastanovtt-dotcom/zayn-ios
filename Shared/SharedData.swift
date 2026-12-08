import Foundation
import WidgetKit

/// Последний ответ для виджета.
struct LastAnswer: Codable {
    var question: String
    var answer: String
    var date: Date
}

/// Заметка для виджета — только то, что он показывает.
struct NoteSnapshot: Codable, Identifiable {
    var id: UUID
    var text: String
    var tag: String?
    var date: Date
}

/// Данные, которые приложение передаёт виджетам через общую группу.
///
/// С бесплатным Apple ID группы может не оказаться — тогда `UserDefaults(suiteName:)`
/// пишет в собственные настройки, приложение работает как обычно,
/// а виджеты просто показывают подсказку вместо данных.
enum SharedStore {
    static let group = "group.app.zayn.notch"
    static var defaults: UserDefaults { UserDefaults(suiteName: group) ?? .standard }

    static var lastAnswer: LastAnswer? {
        get { read("lastAnswer") }
        set { write(newValue, "lastAnswer") }
    }

    static var notes: [NoteSnapshot] {
        get { read("notes") ?? [] }
        set { write(newValue, "notes") }
    }

    static func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func read<T: Decodable>(_ key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private static func write<T: Encodable>(_ value: T?, _ key: String) {
        guard let value, let data = try? JSONEncoder().encode(value) else {
            defaults.removeObject(forKey: key)
            return
        }
        defaults.set(data, forKey: key)
    }
}

import ActivityKit
import SwiftUI

/// Этап ответа в Dynamic Island и на экране блокировки.
enum ZaynPhase: String, Codable, Hashable {
    case thinking, done, error

    var symbol: String {
        switch self {
        case .thinking: return "sparkles"
        case .done: return "checkmark.circle.fill"
        case .error: return "exclamationmark.triangle.fill"
        }
    }

    var title: String {
        switch self {
        case .thinking: return "Думаю…"
        case .done: return "Готово"
        case .error: return "Ошибка"
        }
    }

    var color: Color {
        switch self {
        case .thinking: return Palette.koi
        case .done: return .green
        case .error: return .red
        }
    }
}

/// Live Activity: вопрос не меняется, а этап и текст — по ходу ответа.
struct ZaynActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var phase: ZaynPhase
        var text: String
    }

    var question: String
}

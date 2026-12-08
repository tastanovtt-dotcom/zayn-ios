import Observation
import SwiftUI

/// Карточка бенто.
enum Card: String, Hashable {
    case chat, notes, pc

    var title: String {
        switch self {
        case .chat: return "Чат с ИИ"
        case .notes: return "Заметки"
        case .pc: return "Компьютер"
        }
    }

    var background: Color {
        self == .chat ? Palette.pond : Palette.card
    }
}

/// Какая карточка раскрыта и открыты ли настройки.
@Observable
final class Router {
    var expanded: Card?
    var showSettings = false

    /// Скорость раскрытия, как на ПК: медленно / средне / быстро.
    var animation: Animation {
        switch UserDefaults.standard.string(forKey: "speed") ?? "medium" {
        case "slow": return .spring(duration: 0.75, bounce: 0.12)
        case "fast": return .spring(duration: 0.3, bounce: 0.1)
        default: return .spring(duration: 0.5, bounce: 0.14)
        }
    }

    func open(_ card: Card) {
        withAnimation(animation) { expanded = card }
    }

    func close() {
        withAnimation(animation) { expanded = nil }
    }

    func open(url: URL) {
        guard url.scheme == "zayn" else { return }
        if url.host == "settings" {
            showSettings = true
        } else if let card = Card(rawValue: url.host ?? "") {
            open(card)
        }
    }
}

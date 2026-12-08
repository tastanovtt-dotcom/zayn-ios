import Foundation
import Observation
import SwiftUI

/// Метка заметки — как на ПК.
enum NoteTag: String, CaseIterable, Codable, Identifiable {
    case idea = "Идея"
    case todo = "Дело"
    case important = "Важно"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .idea: return .purple
        case .todo: return .blue
        case .important: return Palette.koi
        }
    }
}

struct Note: Identifiable, Codable, Hashable {
    var id = UUID()
    var text: String
    var tag: NoteTag?
    var date = Date()
}

/// Заметки: новые сверху. Пять последних уходят в виджет.
@MainActor
@Observable
final class NotesStore {
    private(set) var notes: [Note] = []
    private let key = "notes"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Note].self, from: data) {
            notes = saved
        }
    }

    func add(_ raw: String, tag: NoteTag?) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        notes.insert(Note(text: text, tag: tag), at: 0)
        save()
    }

    func update(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        if note.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            notes.remove(at: index)
        } else {
            notes[index] = note
        }
        save()
    }

    func delete(_ id: UUID) {
        notes.removeAll { $0.id == id }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: key)
        }
        SharedStore.notes = notes.prefix(5).map {
            NoteSnapshot(id: $0.id, text: $0.text, tag: $0.tag?.rawValue, date: $0.date)
        }
        SharedStore.reloadWidgets()
    }
}

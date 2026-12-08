import SwiftUI
import WidgetKit

struct NotesEntry: TimelineEntry {
    let date: Date
    let notes: [NoteSnapshot]
}

struct NotesProvider: TimelineProvider {
    func placeholder(in context: Context) -> NotesEntry {
        NotesEntry(date: .now, notes: [
            NoteSnapshot(id: UUID(), text: "Купить молоко", tag: "Дело", date: .now),
            NoteSnapshot(id: UUID(), text: "Идея для диплома", tag: "Идея", date: .now),
        ])
    }

    func getSnapshot(in context: Context, completion: @escaping (NotesEntry) -> Void) {
        let notes = SharedStore.notes
        completion(notes.isEmpty ? placeholder(in: context) : NotesEntry(date: .now, notes: notes))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NotesEntry>) -> Void) {
        completion(Timeline(entries: [NotesEntry(date: .now, notes: SharedStore.notes)], policy: .never))
    }
}

/// Виджет заметок: последние записи. Нажатие открывает заметки.
struct NotesWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ZaynNotes", provider: NotesProvider()) { entry in
            NotesWidgetView(entry: entry)
                .containerBackground(for: .widget) { Palette.card }
                .widgetURL(URL(string: "zayn://notes"))
        }
        .configurationDisplayName("Zayn: заметки")
        .description("Последние заметки.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct NotesWidgetView: View {
    let entry: NotesEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Заметки", systemImage: "note.text")
                .font(.caption.weight(.bold))
                .foregroundStyle(Palette.koi)
            if entry.notes.isEmpty {
                Text("Пока пусто — нажмите, чтобы записать.")
                    .font(.caption)
                    .foregroundStyle(Palette.muted)
            } else {
                ForEach(entry.notes.prefix(family == .systemSmall ? 3 : 4)) { note in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Circle()
                            .fill(color(note.tag))
                            .frame(width: 6, height: 6)
                        Text(note.text)
                            .font(.caption)
                            .foregroundStyle(Palette.ink)
                            .lineLimit(family == .systemSmall ? 1 : 2)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func color(_ tag: String?) -> Color {
        switch tag {
        case "Идея": return .purple
        case "Дело": return .blue
        case "Важно": return Palette.koi
        default: return Palette.muted
        }
    }
}

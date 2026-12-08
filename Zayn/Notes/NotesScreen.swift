import SwiftUI

/// Раскрытая карточка заметок: быстрая запись сверху и лента по дням.
struct NotesScreen: View {
    @Environment(NotesStore.self) private var store
    @State private var draft = ""
    @State private var tag: NoteTag?
    @State private var filter: NoteTag?
    @State private var editing: Note?

    var body: some View {
        VStack(spacing: 10) {
            composer
            filters
            if shown.isEmpty {
                Spacer()
                Text(store.notes.isEmpty ? "Заметок пока нет" : "С этой меткой заметок нет")
                    .foregroundStyle(Palette.muted)
                Spacer()
            } else {
                List {
                    ForEach(days, id: \.day) { group in
                        Section {
                            ForEach(group.notes) { note in
                                NoteRow(note: note)
                                    .contentShape(Rectangle())
                                    .onTapGesture { editing = note }
                                    .listRowBackground(Palette.bubble)
                                    .swipeActions {
                                        Button(role: .destructive) {
                                            store.delete(note.id)
                                        } label: {
                                            Label("Удалить", systemImage: "trash")
                                        }
                                    }
                            }
                        } header: {
                            Text(group.day)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.top, 4)
        .sheet(item: $editing) { note in
            NoteEditor(note: note) { store.update($0) }
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 8) {
                TextField("Быстрая заметка…", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.bubble))
                Button {
                    store.add(draft, tag: tag)
                    draft = ""
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Palette.koi))
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Добавить заметку")
            }
            HStack(spacing: 6) {
                ForEach(NoteTag.allCases) { t in
                    Chip(text: t.rawValue, color: t.color, selected: tag == t) {
                        tag = tag == t ? nil : t
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                Chip(text: "Все", color: Palette.ink, selected: filter == nil) { filter = nil }
                ForEach(NoteTag.allCases) { t in
                    Chip(text: t.rawValue, color: t.color, selected: filter == t) {
                        filter = filter == t ? nil : t
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .opacity(store.notes.isEmpty ? 0 : 1)
    }

    private var shown: [Note] {
        guard let filter else { return store.notes }
        return store.notes.filter { $0.tag == filter }
    }

    /// Лента по дням: «Сегодня», «Вчера», дальше дата.
    private var days: [DayGroup] {
        var result: [DayGroup] = []
        for note in shown {
            let day = Self.dayTitle(note.date)
            if let last = result.indices.last, result[last].day == day {
                result[last].notes.append(note)
            } else {
                result.append(DayGroup(day: day, notes: [note]))
            }
        }
        return result
    }

    static func dayTitle(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Сегодня" }
        if calendar.isDateInYesterday(date) { return "Вчера" }
        return date.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "ru_RU")))
    }
}

struct DayGroup {
    var day: String
    var notes: [Note]
}

struct NoteRow: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(note.text)
                .font(.callout)
                .lineLimit(6)
            HStack(spacing: 6) {
                if let tag = note.tag {
                    Text(tag.rawValue)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(tag.color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(tag.color.opacity(0.15)))
                }
                Text(note.date.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(Palette.muted)
            }
        }
        .padding(.vertical, 4)
    }
}

struct Chip: View {
    let text: String
    let color: Color
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundStyle(selected ? Color.white : color)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(Capsule().fill(selected ? color : color.opacity(0.12)))
        }
        .buttonStyle(.plain)
    }
}

/// Правка заметки. Пустой текст — заметка удаляется.
struct NoteEditor: View {
    @State var note: Note
    let onSave: (Note) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                TextEditor(text: $note.text)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.bubble))
                HStack(spacing: 6) {
                    ForEach(NoteTag.allCases) { t in
                        Chip(text: t.rawValue, color: t.color, selected: note.tag == t) {
                            note.tag = note.tag == t ? nil : t
                        }
                    }
                }
            }
            .padding(16)
            .background(Palette.bg)
            .navigationTitle("Заметка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") {
                        onSave(note)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

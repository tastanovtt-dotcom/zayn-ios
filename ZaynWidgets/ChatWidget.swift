import SwiftUI
import WidgetKit

struct ChatEntry: TimelineEntry {
    let date: Date
    let answer: LastAnswer?
}

struct ChatProvider: TimelineProvider {
    func placeholder(in context: Context) -> ChatEntry {
        ChatEntry(date: .now, answer: LastAnswer(question: "Как дела?", answer: "Всё спокойно — спрашивай!", date: .now))
    }

    func getSnapshot(in context: Context, completion: @escaping (ChatEntry) -> Void) {
        completion(ChatEntry(date: .now, answer: SharedStore.lastAnswer ?? placeholder(in: context).answer))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ChatEntry>) -> Void) {
        // Приложение само просит обновить виджет после каждого ответа.
        completion(Timeline(entries: [ChatEntry(date: .now, answer: SharedStore.lastAnswer)], policy: .never))
    }
}

/// Виджет чата: маскот и последний ответ. Нажатие открывает чат.
struct ChatWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ZaynChat", provider: ChatProvider()) { entry in
            ChatWidgetView(entry: entry)
                .containerBackground(for: .widget) { Palette.pond }
                .widgetURL(URL(string: "zayn://chat"))
        }
        .configurationDisplayName("Zayn: чат")
        .description("Последний ответ Zayn. Нажмите, чтобы спросить ещё.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct ChatWidgetView: View {
    let entry: ChatEntry
    @Environment(\.widgetFamily) private var family

    private var answer: String {
        entry.answer?.answer ?? "Нажмите, чтобы спросить Zayn."
    }

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Mascot(size: 26)
            }
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("Zayn").font(.headline)
                Text(answer).font(.caption).lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .systemMedium:
            HStack(alignment: .top, spacing: 12) {
                Mascot(size: 40)
                VStack(alignment: .leading, spacing: 6) {
                    if let question = entry.answer?.question {
                        Text(question)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1)
                    }
                    Text(answer)
                        .font(.callout)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(4)
                    Spacer(minLength: 0)
                    askPill
                }
            }
        default:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Mascot(size: 28)
                    Spacer()
                    Image(systemName: "sparkles").foregroundStyle(Palette.koi)
                }
                Text(answer)
                    .font(.caption)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(4)
                Spacer(minLength: 0)
            }
        }
    }

    private var askPill: some View {
        HStack {
            Text("Спросить…").font(.caption).foregroundStyle(Palette.muted)
            Spacer()
            Image(systemName: "arrow.up.circle.fill").foregroundStyle(Palette.koi)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(Palette.bubble))
    }
}

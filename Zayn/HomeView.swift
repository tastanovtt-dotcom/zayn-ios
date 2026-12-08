import SwiftUI

/// Сетка бенто: большой чат сверху, заметки и компьютер под ним.
struct HomeView: View {
    let ns: Namespace.ID
    @Environment(Router.self) private var router
    @Environment(ChatModel.self) private var chat

    var body: some View {
        let away = router.expanded != nil
        VStack(spacing: 12) {
            header
            tile(.chat, height: 300) { ChatCard() }
            HStack(spacing: 12) {
                tile(.notes, height: 160) { NotesCard() }
                tile(.pc, height: 160) { PCCard() }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .foregroundStyle(Palette.ink)
        // Остальные карточки размываются и тают, пока одна раскрыта.
        .blur(radius: away ? 14 : 0)
        .opacity(away ? 0 : 1)
        .allowsHitTesting(!away)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Mascot(size: 30, thinking: chat.busy)
            VStack(alignment: .leading, spacing: 1) {
                Text("zayn")
                    .font(.system(.title2, design: .rounded, weight: .heavy))
                Text(chat.busy ? "думаю…" : "всё спокойно")
                    .font(.caption)
                    .foregroundStyle(Palette.muted)
            }
            Spacer()
            Button {
                router.showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Palette.card))
            }
            .accessibilityLabel("Настройки")
        }
        .padding(.vertical, 6)
    }

    /// Карточка сетки. Пока она раскрыта, её место пустое — фон «улетел» наверх.
    private func tile<Content: View>(
        _ card: Card,
        height: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ZStack(alignment: .topLeading) {
            if router.expanded != card {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(card.background)
                    .matchedGeometryEffect(id: card.rawValue, in: ns)
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
                content()
                    .padding(16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .transition(.opacity)
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .onTapGesture { router.open(card) }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Маленькие карточки

struct CardTitle: View {
    let icon: String
    let text: String

    var body: some View {
        Label(text, systemImage: icon)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(Palette.muted)
    }
}

struct ChatCard: View {
    @Environment(ChatModel.self) private var chat

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardTitle(icon: "sparkles", text: "Чат с ИИ")
            HStack(alignment: .top, spacing: 10) {
                Mascot(size: 34, thinking: chat.busy)
                Text(preview)
                    .font(.callout)
                    .lineLimit(7)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.bubble))
            }
            Spacer(minLength: 0)
            HStack {
                Text("Спросить Zayn…")
                    .foregroundStyle(Palette.muted)
                Spacer()
                Image(systemName: "arrow.up")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Palette.koi))
            }
            .padding(.leading, 14)
            .padding(.trailing, 5)
            .padding(.vertical, 5)
            .background(Capsule().fill(Palette.bubble))
        }
    }

    private var preview: String {
        if chat.busy { return "Думаю…" }
        if let last = chat.messages.last(where: { $0.role == .model }) { return last.text }
        return "Привет! Я Zayn. Спроси что угодно — отвечу здесь, а пока думаю, покажу это в Dynamic Island."
    }
}

struct NotesCard: View {
    @Environment(NotesStore.self) private var notes

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardTitle(icon: "note.text", text: "Заметки")
            if let first = notes.notes.first {
                Text(first.text)
                    .font(.callout)
                    .lineLimit(3)
                Spacer(minLength: 0)
                Text("\(notes.notes.count) шт.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.koi)
            } else {
                Text("Пока пусто — нажмите, чтобы записать мысль.")
                    .font(.callout)
                    .foregroundStyle(Palette.muted)
            }
        }
    }
}

struct PCCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardTitle(icon: "desktopcomputer", text: "Компьютер")
            Spacer(minLength: 0)
            Image(systemName: "laptopcomputer.and.iphone")
                .font(.system(size: 34))
                .foregroundStyle(Palette.koi)
            Text("Связь с ПК — скоро")
                .font(.caption)
                .foregroundStyle(Palette.muted)
        }
    }
}

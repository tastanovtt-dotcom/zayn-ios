import SwiftUI

/// Раскрытая карточка чата: переписка и поле ввода.
struct ChatScreen: View {
    @Environment(ChatModel.self) private var chat
    @Environment(Router.self) private var router
    @State private var draft = ""
    @State private var hasKey = Keychain.read() != nil
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            if !hasKey {
                keyBanner
            }

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        if chat.messages.isEmpty {
                            empty
                        }
                        ForEach(chat.messages) { message in
                            Bubble(message: message)
                                .id(message.id)
                        }
                        if chat.busy {
                            HStack(spacing: 8) {
                                Mascot(size: 26, thinking: true)
                                ProgressView()
                                Text("Думаю…").foregroundStyle(Palette.muted)
                                Spacer()
                            }
                            .id("busy")
                        }
                        if let error = chat.error {
                            Text(error)
                                .font(.footnote)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id("error")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: chat.messages.count) { scrollDown(proxy) }
                .onChange(of: chat.busy) { scrollDown(proxy) }
                .onAppear { scrollDown(proxy, animated: false) }
            }

            inputBar
        }
        .onChange(of: router.showSettings) { hasKey = Keychain.read() != nil }
    }

    private var keyBanner: some View {
        Button {
            router.showSettings = true
        } label: {
            HStack {
                Image(systemName: "key.fill")
                Text("Добавьте ключ Gemini в настройках")
                Spacer()
                Image(systemName: "chevron.right")
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.white)
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.koi))
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    private var empty: some View {
        VStack(spacing: 12) {
            Mascot(size: 56)
            Text("Спросите что-нибудь")
                .font(.headline)
            Text("Пока Zayn думает, ответ появится в Dynamic Island — можно свернуть приложение.")
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
        .padding(.horizontal, 24)
    }

    private var inputBar: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if !chat.messages.isEmpty {
                Button {
                    chat.clear()
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.muted)
                        .frame(width: 38, height: 38)
                }
                .accessibilityLabel("Очистить чат")
            }
            TextField("Спросить Zayn…", text: $draft, axis: .vertical)
                .lineLimit(1...5)
                .focused($focused)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.bubble))
                .submitLabel(.send)
                .onSubmit(send)
            Button(action: send) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(canSend ? Palette.koi : Palette.muted.opacity(0.4)))
            }
            .disabled(!canSend)
            .accessibilityLabel("Отправить")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var canSend: Bool {
        !chat.busy && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func send() {
        guard canSend else { return }
        let text = draft
        draft = ""
        Task { await chat.send(text) }
    }

    private func scrollDown(_ proxy: ScrollViewProxy, animated: Bool = true) {
        let target: AnyHashable
        if chat.busy {
            target = "busy"
        } else if chat.error != nil {
            target = "error"
        } else if let id = chat.messages.last?.id {
            target = id
        } else {
            return
        }
        if animated {
            withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo(target, anchor: .bottom) }
        } else {
            proxy.scrollTo(target, anchor: .bottom)
        }
    }
}

/// Сообщение: свои — справа оранжевые, ответы Zayn — слева с маскотом.
struct Bubble: View {
    let message: ChatMessage

    var body: some View {
        let mine = message.role == .user
        HStack(alignment: .top, spacing: 8) {
            if mine {
                Spacer(minLength: 40)
            } else {
                Mascot(size: 26)
            }
            Text(Self.markdown(message.text))
                .font(.callout)
                .textSelection(.enabled)
                .foregroundStyle(mine ? Color.white : Palette.ink)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(mine ? Palette.koi : Palette.bubble)
                )
            if !mine {
                Spacer(minLength: 24)
            }
        }
    }

    /// Жирный, курсив, `код` и ссылки; переносы строк сохраняем.
    static func markdown(_ text: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
    }
}

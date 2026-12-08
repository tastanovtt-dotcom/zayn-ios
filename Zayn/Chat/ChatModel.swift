import Foundation
import Observation

struct ChatMessage: Identifiable, Codable, Hashable {
    enum Role: String, Codable { case user, model }

    var id = UUID()
    var role: Role
    var text: String
    var date = Date()
}

/// Переписка с Gemini. История хранится на телефоне, в настройках приложения.
@MainActor
@Observable
final class ChatModel {
    private(set) var messages: [ChatMessage] = []
    private(set) var busy = false
    var error: String?

    private let key = "chat.messages"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([ChatMessage].self, from: data) {
            messages = saved
        }
    }

    func send(_ raw: String) async {
        let question = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !busy else { return }

        messages.append(ChatMessage(role: .user, text: question))
        save()
        busy = true
        error = nil
        let activity = LiveActivities.start(question: question)

        do {
            let answer = try await Gemini.generate(history: messages)
            messages.append(ChatMessage(role: .model, text: answer))
            save()
            SharedStore.lastAnswer = LastAnswer(question: question, answer: answer, date: .now)
            SharedStore.reloadWidgets()
            LiveActivities.finish(activity, phase: .done, text: answer)
        } catch {
            let text = error.localizedDescription
            self.error = text
            LiveActivities.finish(activity, phase: .error, text: text)
        }
        busy = false
    }

    func clear() {
        messages = []
        error = nil
        save()
    }

    private func save() {
        // Храним последние 200 сообщений — этого хватает и не раздувает настройки.
        let tail = Array(messages.suffix(200))
        if let data = try? JSONEncoder().encode(tail) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

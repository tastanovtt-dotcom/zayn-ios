import Foundation

enum GeminiError: LocalizedError {
    case noKey
    case http(Int, String)
    case empty

    var errorDescription: String? {
        switch self {
        case .noKey:
            return "Нет ключа Gemini. Добавьте его в настройках (шестерёнка)."
        case let .http(code, message):
            return message.isEmpty ? "Gemini ответил ошибкой \(code)." : "Gemini (\(code)): \(message)"
        case .empty:
            return "Gemini прислал пустой ответ. Попробуйте ещё раз."
        }
    }
}

/// Запрос к Gemini — так же, как на ПК (`gemini.rs`).
enum Gemini {
    static let defaultModel = "gemini-flash-latest"
    static let models = ["gemini-flash-latest", "gemini-2.5-flash", "gemini-2.5-pro"]

    static let system = """
    Ты — Zayn, дружелюбный помощник в iPhone. Отвечай кратко и по делу, \
    на языке пользователя. Можно использовать **жирный** и списки.
    """

    static var model: String {
        UserDefaults.standard.string(forKey: "model") ?? defaultModel
    }

    static func generate(history: [ChatMessage]) async throws -> String {
        guard let key = Keychain.read(), !key.isEmpty else { throw GeminiError.noKey }

        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 90
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "x-goog-api-key")

        let body = Request(
            contents: history.suffix(30).map {
                Content(role: $0.role.rawValue, parts: [Part(text: $0.text)])
            },
            systemInstruction: Content(role: nil, parts: [Part(text: system)])
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else {
            let message = (try? JSONDecoder().decode(ErrorBody.self, from: data))?.error.message ?? ""
            throw GeminiError.http(code, message)
        }

        let decoded = try JSONDecoder().decode(Response.self, from: data)
        let text = decoded.candidates?.first?.content?.parts?
            .compactMap(\.text)
            .joined()
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { throw GeminiError.empty }
        return text
    }

    private struct Part: Codable { var text: String? }
    private struct Content: Codable {
        var role: String?
        var parts: [Part]?
    }
    private struct Request: Encodable {
        var contents: [Content]
        var systemInstruction: Content
    }
    private struct Response: Decodable {
        struct Candidate: Decodable { var content: Content? }
        var candidates: [Candidate]?
    }
    private struct ErrorBody: Decodable {
        struct Inner: Decodable { var message: String }
        var error: Inner
    }
}

import ActivityKit
import SwiftUI

/// Настройки. Ключ Gemini вводится здесь и сразу уходит в Связку ключей.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("model") private var model = Gemini.defaultModel
    @AppStorage("theme") private var theme = "system"
    @AppStorage("speed") private var speed = "medium"
    @AppStorage("liveActivity") private var liveActivity = true
    @State private var keyInput = ""
    @State private var hasKey = Keychain.read() != nil

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Ключ")
                        Spacer()
                        Text(hasKey ? "сохранён" : "нет")
                            .foregroundStyle(hasKey ? .green : .secondary)
                    }
                    SecureField(hasKey ? "Новый ключ, чтобы заменить" : "Вставьте ключ", text: $keyInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Сохранить ключ") {
                        hasKey = Keychain.save(keyInput)
                        keyInput = ""
                    }
                    .disabled(keyInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    if hasKey {
                        Button("Удалить ключ", role: .destructive) {
                            Keychain.delete()
                            hasKey = false
                        }
                    }
                    Link("Получить ключ в Google AI Studio", destination: URL(string: "https://aistudio.google.com/apikey")!)
                } header: {
                    Text("Gemini")
                } footer: {
                    Text("Ключ хранится только в Связке ключей этого iPhone и уходит лишь в Google при запросе.")
                }

                Section("Модель") {
                    Picker("Модель", selection: $model) {
                        ForEach(Gemini.models, id: \.self) { Text($0).tag($0) }
                    }
                }

                Section("Вид") {
                    Picker("Тема", selection: $theme) {
                        Text("Как в системе").tag("system")
                        Text("Светлая").tag("light")
                        Text("Тёмная").tag("dark")
                    }
                    Picker("Раскрытие карточек", selection: $speed) {
                        Text("Медленно").tag("slow")
                        Text("Средне").tag("medium")
                        Text("Быстро").tag("fast")
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Toggle("Ответ в Dynamic Island", isOn: $liveActivity)
                    Button("Показать пример") {
                        LiveActivities.demo()
                        dismiss()
                    }
                    .disabled(!liveActivity)
                } header: {
                    Text("Dynamic Island")
                } footer: {
                    if !ActivityAuthorizationInfo().areActivitiesEnabled {
                        Text("Live Activities выключены: Настройки → Zayn → Live Activities.")
                    } else {
                        Text("Пока Zayn думает, маскот живёт в «острове», а потом там же показывается ответ.")
                    }
                }

                Section {
                    LabeledContent("Версия", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—")
                } footer: {
                    Text("Прототип. Установлен через Sideloadly — с бесплатным Apple ID его нужно переустанавливать раз в 7 дней.")
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }
}

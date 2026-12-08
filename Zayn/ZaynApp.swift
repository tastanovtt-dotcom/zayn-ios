import SwiftUI

@main
struct ZaynApp: App {
    @State private var router = Router()
    @State private var chat = ChatModel()
    @State private var notes = NotesStore()
    @AppStorage("theme") private var theme = "system"

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
                .environment(chat)
                .environment(notes)
                .preferredColorScheme(theme == "light" ? .light : theme == "dark" ? .dark : nil)
                .tint(Palette.koi)
                // Виджеты и Dynamic Island открывают нужную карточку: zayn://chat, zayn://notes.
                .onOpenURL { router.open(url: $0) }
        }
    }
}

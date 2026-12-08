import SwiftUI

/// Главный экран: сетка бенто, а поверх неё — раскрытая карточка.
///
/// Фон карточки «перелетает» из сетки на весь экран (matchedGeometryEffect),
/// а остальные карточки размываются и тают — как в вырезе на ПК.
struct RootView: View {
    @Environment(Router.self) private var router
    @Namespace private var ns

    var body: some View {
        @Bindable var router = router
        ZStack {
            Palette.bg.ignoresSafeArea()
            DotPattern().ignoresSafeArea()

            HomeView(ns: ns)

            if let card = router.expanded {
                ExpandedCard(card: card, ns: ns)
                    .zIndex(1)
            }
        }
        .sheet(isPresented: $router.showSettings) {
            SettingsView()
        }
    }
}

/// Раскрытая карточка на весь экран.
struct ExpandedCard: View {
    let card: Card
    let ns: Namespace.ID
    @Environment(Router.self) private var router

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(card.title)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Spacer()
                Button {
                    router.close()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Palette.ink)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Palette.ink.opacity(0.08)))
                }
                .accessibilityLabel("Свернуть")
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 6)

            Group {
                switch card {
                case .chat: ChatScreen()
                case .notes: NotesScreen()
                case .pc: PCScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(Palette.ink)
        .transition(.blurReplace)
        .background {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(card.background)
                .matchedGeometryEffect(id: card.rawValue, in: ns)
                .ignoresSafeArea(edges: .bottom)
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
    }
}

import SwiftUI

/// Связь с компьютером — следующий этап. Пока объясняем, что здесь будет.
struct PCScreen: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "laptopcomputer.and.iphone")
                .font(.system(size: 64))
                .foregroundStyle(Palette.koi)
            Text("Связь с ПК — скоро")
                .font(.title3.weight(.bold))
            Text("Здесь появятся музыка и громкость компьютера, полка файлов и общие заметки с вырезом Zayn на Windows.")
                .font(.callout)
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
        }
    }
}

import SwiftUI

/// Маскот Zayn: белый скруглённый блок с двумя глазами.
/// `thinking` — глаза смотрят вверх, как на ПК, пока идёт ответ.
struct Mascot: View {
    var size: CGFloat = 28
    var thinking = false

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(Color.white)
            .frame(width: size, height: size * 0.82)
            .overlay {
                HStack(spacing: size * 0.22) {
                    eye
                    eye
                }
                .offset(y: thinking ? -size * 0.1 : 0)
            }
            .shadow(color: .black.opacity(0.12), radius: size * 0.06, y: size * 0.03)
    }

    private var eye: some View {
        RoundedRectangle(cornerRadius: size * 0.04, style: .continuous)
            .fill(Color.black)
            .frame(width: size * 0.12, height: size * (thinking ? 0.16 : 0.24))
    }
}

import SwiftUI
import UIKit

/// Цвета Zayn — те же, что в вырезе на ПК: светлая и тёмная тема сами по системе.
enum Palette {
    static let koi = Color(red: 0.976, green: 0.451, blue: 0.086)
    static let bg = dynamic(light: 0xF4F1EA, dark: 0x0E0F12)
    static let card = dynamic(light: 0xFFFFFF, dark: 0x1A1C21)
    static let pond = dynamic(light: 0xE6F0F2, dark: 0x13212A)
    static let ink = dynamic(light: 0x1B1B1F, dark: 0xF2F2F5)
    static let muted = dynamic(light: 0x6B6B73, dark: 0x9A9AA5)
    static let bubble = dynamic(light: 0xFFFFFF, dark: 0x22252C)

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// Пиксельные точки на фоне, как на ПК.
struct DotPattern: View {
    var spacing: CGFloat = 14
    var opacity: Double = 0.07

    var body: some View {
        Canvas { ctx, size in
            var y = spacing / 2
            while y < size.height {
                var x = spacing / 2
                while x < size.width {
                    ctx.fill(
                        Path(CGRect(x: x - 1, y: y - 1, width: 2, height: 2)),
                        with: .color(Palette.ink.opacity(opacity))
                    )
                    x += spacing
                }
                y += spacing
            }
        }
        .allowsHitTesting(false)
    }
}

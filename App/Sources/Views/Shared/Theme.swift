import SwiftUI

enum BetterLoopTheme {
    enum Colors {
        static let background = Color(hex: "050914")
        static let card = Color(hex: "0F1E28")
        static let primaryText = Color(hex: "E5ECF2")
        static let secondaryText = Color(hex: "9BA8B5")
        static let accent = Color(hex: "FF6B4A")
        static let calmAccent = Color(hex: "8B7CFF")
        static let moveAccent = Color(hex: "1CDBA3")
        static let divider = Color(hex: "1E2C36")
        static let warning = Color(hex: "FF4F5E")
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")

        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}

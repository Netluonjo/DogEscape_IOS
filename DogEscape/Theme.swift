import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    static let warmOrange = Color(hex: 0xFF7A3D)
    static let warmAmber = Color(hex: 0xFFB74D)
    static let mintGreen = Color(hex: 0x38B889)
    static let skyBlue = Color(hex: 0x3A86FF)
    static let creamBg = Color(hex: 0xFFF8F1)
    static let cardSurface = Color(hex: 0xFFFFFF)
    static let deepBrown = Color(hex: 0x3B2A20)
    static let mutedBrown = Color(hex: 0x7D6B5D)
    static let softPeach = Color(hex: 0xFFEFE2)
}

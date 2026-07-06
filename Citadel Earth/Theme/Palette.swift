import SwiftUI

struct Palette: Equatable {
    let backgroundTop: Color
    let backgroundBottom: Color
    let planetCore: Color
    let planetGlow: Color
    let fire: Color
    let fireGlow: Color
    let ice: Color
    let iceGlow: Color
    let accent: Color
}

extension Color {
    init(hex: UInt32) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue)
    }
}

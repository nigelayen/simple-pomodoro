import SwiftUI
import AppKit

enum Theme {
    static let red = Color(red: 0xD3 / 255, green: 0x2F / 255, blue: 0x2F / 255)
    static let white = Color.white
    static let black = Color(red: 0x11 / 255, green: 0x11 / 255, blue: 0x11 / 255)

    static let nsRed = NSColor(red: 0xD3 / 255, green: 0x2F / 255, blue: 0x2F / 255, alpha: 1)
}

struct PrimaryButtonStyle: ButtonStyle {
    var fill: Color = Theme.red
    var foreground: Color = Theme.white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(foreground)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 8).fill(fill))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

struct OutlineButtonStyle: ButtonStyle {
    var color: Color = Theme.white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 8).stroke(color.opacity(0.6), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

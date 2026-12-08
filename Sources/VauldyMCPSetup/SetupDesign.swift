import AppKit
import SwiftUI

/// Gemeinsame, zurückhaltende Gestaltung der nativen Begleit-App.
/// Die Farben folgen dem Erscheinungsbild des Macs; Systemfokus und Tastaturbedienung bleiben erhalten.
enum SetupDesign {
    static var accent: Color { adaptive(light: 0x24262B, dark: 0xE9EBF0) }
    static var onAccent: Color { adaptive(light: 0xFFFFFF, dark: 0x202126) }
    static var paper: Color { adaptive(light: 0xFFFFFF, dark: 0x23252A) }
    static var ground: Color { adaptive(light: 0xF6F6F7, dark: 0x17181B) }
    static var text: Color { adaptive(light: 0x1C1D22, dark: 0xF3F4F6) }
    static var secondary: Color { adaptive(light: 0x686D76, dark: 0xA7ABB4) }
    static var line: Color { adaptive(light: 0xE0E2E6, dark: 0x383B43) }
    static var soft: Color { adaptive(light: 0xECEEF2, dark: 0x30333A) }
    static var warning: Color { adaptive(light: (0.49, 0.34, 0.14), dark: (0.87, 0.76, 0.58)) }
    static var warningSurface: Color { adaptive(light: (0.96, 0.94, 0.88), dark: (0.25, 0.22, 0.15)) }

    static let title = Font.system(size: 28, weight: .semibold)
    static let welcomeTitle = Font.system(size: 34, weight: .semibold)
    static let body = Font.system(size: 14)
    static let caption = Font.system(size: 12)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        func channels(_ hex: UInt32) -> (CGFloat, CGFloat, CGFloat) {
            (CGFloat((hex >> 16) & 0xFF) / 255,
             CGFloat((hex >> 8) & 0xFF) / 255,
             CGFloat(hex & 0xFF) / 255)
        }
        return adaptive(light: channels(light), dark: channels(dark))
    }

    private static func adaptive(
        light: (CGFloat, CGFloat, CGFloat),
        dark: (CGFloat, CGFloat, CGFloat)
    ) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let values = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: values.0, green: values.1, blue: values.2, alpha: 1)
        })
    }
}

struct SetupPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 15)
            .padding(.vertical, 9)
            .frame(minHeight: 36)
            .foregroundStyle(SetupDesign.onAccent)
            .background(SetupDesign.accent.opacity(configuration.isPressed ? 0.88 : 1), in: RoundedRectangle(cornerRadius: 7))
            .opacity(isEnabled ? 1 : 0.48)
            .contentShape(RoundedRectangle(cornerRadius: 7))
    }
}

struct SetupSecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .frame(minHeight: 36)
            .foregroundStyle(SetupDesign.text)
            .background(configuration.isPressed ? SetupDesign.ground : SetupDesign.paper, in: RoundedRectangle(cornerRadius: 7))
            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(SetupDesign.line))
            .opacity(isEnabled ? 1 : 0.48)
            .contentShape(RoundedRectangle(cornerRadius: 7))
    }
}

private struct SetupPanelStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(SetupDesign.paper, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(SetupDesign.line))
    }
}

extension View {
    /// Nur die Oberfläche; der aufrufende Inhalt bestimmt seinen Abstand.
    func setupPanel() -> some View { modifier(SetupPanelStyle()) }
}

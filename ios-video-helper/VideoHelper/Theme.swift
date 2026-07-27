import SwiftUI

/// One place for the sizes and colours, so the whole app stays kid-sized.
enum Theme {
    static let ink = Color(red: 0.13, green: 0.13, blue: 0.18)
    static let accent = Color(red: 0.36, green: 0.30, blue: 0.86)
    static let accentSoft = Color(red: 0.93, green: 0.92, blue: 1.00)
    static let sunny = Color(red: 1.00, green: 0.78, blue: 0.24)
    static let card = Color(.secondarySystemBackground)
    static let canvas = Color(.systemBackground)

    static let corner: CGFloat = 22
    static let tileCorner: CGFloat = 26
}

/// The big friendly button used for every primary action.
struct BigButtonStyle: ButtonStyle {
    var tint: Color = Theme.accent
    var textColor: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 26, weight: .heavy, design: .rounded))
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .background(tint, in: RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

extension View {
    func cardBackground() -> some View {
        padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
    }
}

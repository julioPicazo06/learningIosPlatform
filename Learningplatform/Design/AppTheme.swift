import SwiftUI

enum AnswerTone {
    case neutral
    case correct
    case incorrect
}

enum ColorRole {
    case tip
    case warning
    case challenge
    case correct
    case incorrect
    case secondary
}

struct AppPalette: Equatable {
    let choice: PaletteChoice
    let tip: Color
    let warning: Color
    let challenge: Color
    let correct: Color
    let incorrect: Color
    let secondary: Color

    func color(for role: ColorRole) -> Color {
        switch role {
        case .tip:
            tip
        case .warning:
            warning
        case .challenge:
            challenge
        case .correct:
            correct
        case .incorrect:
            incorrect
        case .secondary:
            secondary
        }
    }

    func choiceFill(_ tone: AnswerTone) -> Color {
        switch tone {
        case .neutral:
            Color.primary.opacity(AppTheme.choiceNeutralOpacity)
        case .correct:
            correct.opacity(AppTheme.choiceMarkedOpacity)
        case .incorrect:
            incorrect.opacity(AppTheme.choiceMarkedOpacity)
        }
    }

    func blankFill(_ tone: AnswerTone) -> Color {
        switch tone {
        case .neutral:
            Color.primary.opacity(AppTheme.blankNeutralOpacity)
        case .correct:
            correct.opacity(AppTheme.choiceMarkedOpacity)
        case .incorrect:
            incorrect.opacity(AppTheme.choiceMarkedOpacity)
        }
    }

    func toneColor(_ tone: AnswerTone) -> Color {
        switch tone {
        case .neutral:
            secondary
        case .correct:
            correct
        case .incorrect:
            incorrect
        }
    }
}

enum AppTheme {
    static let screenSpacing: CGFloat = 20
    static let blockSpacing: CGFloat = 16
    static let headerSpacing: CGFloat = 6
    static let cardSpacing: CGFloat = 8
    static let lineSpacing: CGFloat = 6
    static let pagePadding: CGFloat = 16
    static let cardRadius: CGFloat = 16
    static let panelRadius: CGFloat = 12
    static let choiceRadius: CGFloat = 10
    static let chipRadius: CGFloat = 8
    static let blankRadius: CGFloat = 6
    static let calloutSpacing: CGFloat = 6
    static let quizSpacing: CGFloat = 8
    static let fillSpacing: CGFloat = 10
    static let chipGridSpacing: CGFloat = 8
    static let chipMinWidth: CGFloat = 72
    static let choicePadding: CGFloat = 10
    static let chipVerticalPadding: CGFloat = 8
    static let blankHorizontalPadding: CGFloat = 6
    static let blankVerticalPadding: CGFloat = 2

    static let calloutOpacity = 0.12
    static let choiceNeutralOpacity = 0.06
    static let choiceMarkedOpacity = 0.25
    static let chipUsedOpacity = 0.04
    static let chipReadyOpacity = 0.08
    static let blankNeutralOpacity = 0.08

    static let titleFont = Font.largeTitle.bold()
    static let sectionFont = Font.title2.bold()
    static let subtitleFont = Font.title3
    static let headlineFont = Font.headline
    static let supportingFont = Font.subheadline
    static let captionFont = Font.caption
    static let captionBoldFont = Font.caption.bold()
    static let emojiFont = Font.largeTitle
    static let codeFont = Font.system(.body, design: .monospaced)

    /// Tokens de Afinador (Monokai Soft). El Model solo guarda el hex del mundo.
    static let canvas = Color(hex: "#10171B")
    static let chrome = Color(hex: "#263238")
    static let paper = Color(hex: "#F4F7F8")
    static let ink = Color(hex: "#B1BFC2")
    static let inkMuted = Color(hex: "#696D75")
    static let accent = Color(hex: "#F92672")
    static let emphasis = Color(hex: "#EECA4E")
    static let success = Color(hex: "#A3D53E")
    static let info = Color(hex: "#6DCEE0")
    static let numeric = Color(hex: "#A6A9EE")
    static let warningColor = Color(hex: "#EE7F17")
    static let danger = Color(hex: "#D54A36")

    static let reward = emphasis
    static let courseAccent = accent

    static let bosque = AppPalette(
        choice: .bosque,
        tip: success,
        warning: warningColor,
        challenge: accent,
        correct: success,
        incorrect: danger,
        secondary: .secondary
    )

    static let tinta = AppPalette(
        choice: .tinta,
        tip: .cyan,
        warning: .pink,
        challenge: .blue,
        correct: .cyan,
        incorrect: .pink,
        secondary: .secondary
    )

    static func palette(_ choice: PaletteChoice) -> AppPalette {
        switch choice {
        case .bosque:
            bosque
        case .tinta:
            tinta
        }
    }

    static func chipFill(isUsed: Bool) -> Color {
        Color.primary.opacity(isUsed ? chipUsedOpacity : chipReadyOpacity)
    }
}

private struct AppPaletteKey: EnvironmentKey {
    static let defaultValue = AppTheme.bosque
}

private struct CourseBarHiddenKey: EnvironmentKey {
    static let defaultValue: (Bool) -> Void = { _ in }
}

private struct PushBackKey: EnvironmentKey {
    static let defaultValue: (@escaping () -> Void) -> UUID = { _ in UUID() }
}

private struct PopBackKey: EnvironmentKey {
    static let defaultValue: (UUID) -> Void = { _ in }
}

extension EnvironmentValues {
    var appPalette: AppPalette {
        get { self[AppPaletteKey.self] }
        set { self[AppPaletteKey.self] = newValue }
    }

    var setCourseBarHidden: (Bool) -> Void {
        get { self[CourseBarHiddenKey.self] }
        set { self[CourseBarHiddenKey.self] = newValue }
    }

    var pushBack: (@escaping () -> Void) -> UUID {
        get { self[PushBackKey.self] }
        set { self[PushBackKey.self] = newValue }
    }

    var popBack: (UUID) -> Void {
        get { self[PopBackKey.self] }
        set { self[PopBackKey.self] = newValue }
    }
}

extension Color {
    init(hex: String) {
        var number: UInt64 = 0
        for character in hex where character.isHexDigit {
            number *= 16
            number += UInt64(character.hexDigitValue ?? 0)
        }
        let red = Double((number >> 16) & 0xFF) / 255
        let green = Double((number >> 8) & 0xFF) / 255
        let blue = Double(number & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

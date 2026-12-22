import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

extension View {
    @ViewBuilder
    func hiddenNavigationBar() -> some View {
        #if os(macOS)
        self
        #else
        self
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
        #endif
    }

    @ViewBuilder
    func shownNavigationBar() -> some View {
        #if os(macOS)
        self
        #else
        self
            .navigationBarBackButtonHidden(false)
            .toolbar(.visible, for: .navigationBar)
        #endif
    }
}

struct AppBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        colorScheme == .dark ? AppTheme.canvas : AppTheme.paper
    }
}

struct ScreenColumn<Content: View>: View {
    var spacing: CGFloat = AppTheme.screenSpacing
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                content()
            }
            .padding(AppTheme.pagePadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background {
            AppBackdrop()
                .ignoresSafeArea()
        }
    }
}

struct HeaderStack<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.headerSpacing) {
            content()
        }
    }
}

struct TitleText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppTheme.titleFont)
    }
}

struct SubtitleText: View {
    let text: String
    @Environment(\.appPalette) private var palette

    var body: some View {
        Text(text)
            .font(AppTheme.subtitleFont)
            .foregroundStyle(palette.secondary)
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppTheme.sectionFont)
    }
}

struct HeadlineText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppTheme.headlineFont)
    }
}

struct BodyText: View {
    let text: String

    var body: some View {
        Text(text)
    }
}

struct QuestionText: View {
    let text: String

    var body: some View {
        Text(text)
    }
}

struct SupportingText: View {
    let text: String
    @Environment(\.appPalette) private var palette

    var body: some View {
        Text(text)
            .font(AppTheme.supportingFont)
            .foregroundStyle(palette.secondary)
    }
}

struct CaptionLabel: View {
    let text: String
    var role: ColorRole = .secondary
    var bold = false
    @Environment(\.appPalette) private var palette

    var body: some View {
        Text(text)
            .font(bold ? AppTheme.captionBoldFont : AppTheme.captionFont)
            .foregroundStyle(palette.color(for: role))
    }
}

struct EmojiText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppTheme.emojiFont)
    }
}

struct StatusText: View {
    let text: String
    let isReady: Bool
    @Environment(\.appPalette) private var palette

    var body: some View {
        Text(text)
            .font(AppTheme.captionFont)
            .foregroundStyle(isReady ? palette.correct : palette.secondary)
    }
}

struct RewardText: View {
    let text: String
    var prominent = false

    var body: some View {
        Text(text)
            .font(prominent ? AppTheme.supportingFont : AppTheme.captionBoldFont)
            .foregroundStyle(AppTheme.reward)
    }
}

struct ListGlyph: View {
    let assetName: String
    var size: CGFloat = 52
    var plate: Color = AppTheme.chrome
    var isSelected: Bool = false
    var isLocked: Bool = false

    var body: some View {
        let metrics = SceneArt.listMetrics(for: assetName)
        let renderedWidth = size * metrics.aspect
        let shiftX = renderedWidth * (0.5 - metrics.anchorX)
        let shiftY = size * (0.5 - metrics.anchorY)
        Image(assetName)
            .resizable()
            .scaledToFill()
            .saturation(isLocked ? 0 : 1)
            .frame(width: renderedWidth, height: size)
            .offset(x: shiftX, y: shiftY)
            .frame(width: size, height: size)
            .background(plate, in: Circle())
            .clipShape(Circle())
            .overlay {
                if isSelected {
                    Circle().strokeBorder(AppTheme.success, lineWidth: 3)
                }
            }
    }
}

struct QuietRow: View {
    let title: String
    let detail: String
    var art: String
    var plate: Color = AppTheme.chrome
    var isSelected: Bool = false
    var isLocked: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            ListGlyph(assetName: art, plate: plate, isSelected: isSelected, isLocked: isLocked)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(isLocked ? AppTheme.inkMuted : .primary)
                Text(detail)
                    .font(AppTheme.captionFont)
                    .foregroundStyle(isLocked ? AppTheme.inkMuted : .secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
                .backgroundStyle(.background)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.primary.opacity(0.08))
                .frame(height: 1)
        }
    }
}

enum AvatarInk {
    static func plate(for species: String) -> Color {
        species == "Gato" ? AppTheme.success : AppTheme.info
    }
}

struct AvatarPortrait: View {
    let assetName: String
    var size: CGFloat = 96
    var plate: Color = AppTheme.info

    var body: some View {
        Image(assetName)
            .resizable()
            .scaledToFill()
            .frame(width: size * 1.45, height: size * 1.45)
            .frame(width: size, height: size)
            .background(plate, in: Circle())
            .clipShape(Circle())
    }
}

struct CourseBar: View {
    let avatarAsset: String
    let avatarSpecies: String
    let name: String
    let action: () -> Void
    var onBack: (() -> Void)?
    var showsDevelopment = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(backPlate, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Atrás")
            }
            Button(action: action) {
                HStack(spacing: 8) {
                    AvatarPortrait(
                        assetName: avatarAsset,
                        size: 64,
                        plate: AvatarInk.plate(for: avatarSpecies)
                    )
                    VStack(alignment: .leading, spacing: 0) {
                        Text(showsDevelopment ? "Desarrollo" : "Ver progreso")
                            .font(AppTheme.captionFont)
                            .foregroundStyle(showsDevelopment ? AppTheme.courseAccent : .secondary)
                        Text(name)
                            .font(AppTheme.headlineFont)
                            .foregroundStyle(.primary)
                    }
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppTheme.pagePadding)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colorScheme == .dark ? AppTheme.chrome : AppTheme.paper)
    }

    private var backPlate: Color {
        colorScheme == .dark ? AppTheme.canvas : AppTheme.chrome.opacity(0.18)
    }
}

struct StepMeter: View {
    let count: Int
    let cleared: Int
    let current: Int
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<max(count, 1), id: \.self) { index in
                Circle()
                    .fill(nodeFill(index))
                    .overlay {
                        Circle().strokeBorder(accent, lineWidth: index == current ? 3 : 1)
                    }
                    .frame(width: index == current ? 18 : 12, height: index == current ? 18 : 12)
                    .frame(width: 22, height: 22)
                if index < max(count, 1) - 1 {
                    Rectangle()
                        .fill(index < cleared ? accent : accent.opacity(0.25))
                        .frame(height: 3)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, AppTheme.pagePadding)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(colorScheme == .dark ? AppTheme.canvas : AppTheme.paper)
    }

    private func nodeFill(_ index: Int) -> Color {
        if index == current {
            return accent
        }
        if index < cleared {
            return accent.opacity(0.85)
        }
        return accent.opacity(0.16)
    }
}

/// Baja desde la lección de arriba y dobla, con la punta hacia la de al lado.
private struct LessonPathArrow: View {
    let accent: Color
    /// La punta mira a la izquierda.
    let pointsLeading: Bool

    var body: some View {
        Canvas { context, size in
            let headLength: CGFloat = 22
            let headHalf: CGFloat = 9
            let midY = min(64, size.height * 0.4)
            let start = CGPoint(x: size.width * 0.42, y: 0)
            let control = CGPoint(x: start.x, y: midY + 16)
            let end = CGPoint(x: size.width - 2, y: midY)

            func place(_ point: CGPoint) -> CGPoint {
                pointsLeading ? CGPoint(x: size.width - point.x, y: point.y) : point
            }

            let travel = CGPoint(x: end.x - control.x, y: end.y - control.y)
            let length = hypot(travel.x, travel.y)
            let ux = (pointsLeading ? -travel.x : travel.x) / length
            let uy = travel.y / length
            let tip = place(end)
            let base = CGPoint(x: tip.x - ux * headLength, y: tip.y - uy * headLength)

            var curve = Path()
            curve.move(to: place(start))
            curve.addQuadCurve(to: base, control: place(control))
            context.stroke(
                curve,
                with: .color(accent),
                style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
            )

            let notch = CGPoint(x: base.x + ux * 8, y: base.y + uy * 8)
            let px = -uy
            let py = ux
            var head = Path()
            head.move(to: tip)
            head.addLine(to: CGPoint(x: base.x + px * headHalf, y: base.y + py * headHalf))
            head.addLine(to: notch)
            head.addLine(to: CGPoint(x: base.x - px * headHalf, y: base.y - py * headHalf))
            head.closeSubpath()
            context.fill(head, with: .color(accent))
        }
    }
}

struct LessonPathStop: Identifiable, Equatable {
    let id: String
    let number: Int
    let title: String
    let detail: String
    let isReady: Bool
    let isCurrent: Bool
}

struct LessonPathMap: View {
    let stops: [LessonPathStop]
    let accent: Color
    var onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
                HStack(alignment: .top, spacing: 0) {
                    if index.isMultiple(of: 2) {
                        stopButton(stop)
                        pathLink(showsArrow: index > 0, pointsLeading: true)
                    } else {
                        pathLink(showsArrow: true, pointsLeading: false)
                        stopButton(stop)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func pathLink(showsArrow: Bool, pointsLeading: Bool) -> some View {
        if showsArrow {
            LessonPathArrow(accent: accent, pointsLeading: pointsLeading)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .frame(minHeight: 96)
                .accessibilityHidden(true)
        } else {
            Spacer(minLength: 36)
        }
    }

    private func stopButton(_ stop: LessonPathStop) -> some View {
        let diameter: CGFloat = stop.isCurrent ? 108 : 92
        let isLocked = !stop.isReady && !stop.isCurrent
        return Button {
            onSelect(stop.id)
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(plate(for: stop, locked: isLocked))
                    if SceneArt.hasLessonArt(id: stop.id) {
                        Image(SceneArt.lessonAsset(id: stop.id))
                            .resizable()
                            .scaledToFit()
                            .frame(width: diameter * 0.86, height: diameter * 0.86)
                    } else {
                        Text("\(stop.number)")
                            .font(.title3.bold())
                            .foregroundStyle(isLocked ? AppTheme.inkMuted : .black.opacity(0.75))
                    }
                    Circle()
                        .strokeBorder(ring(for: stop, locked: isLocked), lineWidth: stop.isCurrent ? 4 : 2)
                }
                .frame(width: diameter, height: diameter)
                Text(stop.title)
                    .font(AppTheme.headlineFont)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(isLocked ? .secondary : .primary)
                if !stop.detail.isEmpty {
                    Text(stop.detail)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 180)
            .padding(10)
            .background(
                stop.isCurrent ? accent.opacity(0.12) : Color.clear,
                in: RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
    }

    private func plate(for stop: LessonPathStop, locked: Bool) -> Color {
        if locked {
            return AppTheme.inkMuted.opacity(0.35)
        }
        if stop.isReady {
            return AppTheme.success
        }
        if stop.isCurrent {
            return accent
        }
        return accent.opacity(0.16)
    }

    private func ring(for stop: LessonPathStop, locked: Bool) -> Color {
        if locked {
            return AppTheme.inkMuted
        }
        if stop.isReady {
            return AppTheme.success
        }
        return accent
    }
}

enum SceneArt {
    static let courseHeader = "header_curso"

    /// Un presentador por mundo. Con cuatro dibujos, el reparto se repite en orden.
    static func presenterAsset(worldID: String) -> String {
        let worlds = [
            "fundamentos", "tipos", "avanzado", "profundo", "ui",
            "swiftui-pro", "arquitecturas", "arq-pro", "librerias", "calidad", "proyecto"
        ]
        let cast = [
            "profesor_mapache_libro",
            "profesor_zorro_varita",
            "profesor_perro_pergamino",
            "profesor_cuervo_libro"
        ]
        let index = worlds.firstIndex(of: worldID) ?? 0
        return cast[index % cast.count]
    }

    static func rankAsset(level: Int) -> String {
        let names = [
            "nivel_01_aprendiz",
            "nivel_02_explorador",
            "nivel_03_programador",
            "nivel_04_dev",
            "nivel_05_arquitecto",
            "nivel_06_senior",
            "nivel_07_maestro"
        ]
        let index = min(max(level, 1) - 1, names.count - 1)
        return names[index]
    }

    /// Centro del dibujo dentro del PNG, para que el círculo no se quede con el paisaje a un lado.
    static func listMetrics(for assetName: String) -> (aspect: CGFloat, anchorX: CGFloat, anchorY: CGFloat) {
        switch assetName {
        case courseHeader:
            (1200 / 280, 0.182, 0.5)
        case "header_fundamentos", "header_tipos", "header_avanzado",
            "header_profundo", "header_ui", "header_swiftui_pro",
            "header_arquitecturas", "header_arq_pro", "header_librerias",
            "header_calidad", "header_proyecto":
            (1200 / 480, 0.35, 0.339)
        default:
            (1, 0.5, 0.5)
        }
    }

    /// Borde inferior del dibujo, de 0 a 1. El resto del PNG es transparente.
    static func contentBottom(for assetName: String) -> CGFloat {
        switch assetName {
        case courseHeader:
            252.0 / 280
        case "header_fundamentos", "header_tipos", "header_avanzado",
            "header_profundo", "header_ui", "header_swiftui_pro",
            "header_arquitecturas", "header_arq_pro", "header_librerias",
            "header_calidad", "header_proyecto":
            308.0 / 480
        default:
            1
        }
    }

    /// Icono del nodo en el mapa. El guion del id pasa a guion bajo: `p-plan` → `leccion_p_plan`.
    static func lessonAsset(id: String) -> String {
        var name = "leccion_"
        for character in id {
            name.append(character == "-" ? "_" : character)
        }
        return name
    }

    static func hasLessonArt(id: String) -> Bool {
        let name = lessonAsset(id: id)
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }

    static func headerAsset(worldID: String) -> String {
        switch worldID {
        case "tipos":
            "header_tipos"
        case "avanzado":
            "header_avanzado"
        case "profundo":
            "header_profundo"
        case "ui":
            "header_ui"
        case "swiftui-pro":
            "header_swiftui_pro"
        case "arquitecturas":
            "header_arquitecturas"
        case "arq-pro":
            "header_arq_pro"
        case "librerias":
            "header_librerias"
        case "calidad":
            "header_calidad"
        case "proyecto":
            "header_proyecto"
        default:
            "header_fundamentos"
        }
    }
}

struct RankBadge: View {
    let level: Int
    var size: CGFloat = 44

    var body: some View {
        Image(SceneArt.rankAsset(level: level))
            .resizable()
            .scaledToFill()
            .frame(width: size * 1.25, height: size * 1.25)
            .frame(width: size, height: size)
            .background(AppTheme.chrome, in: Circle())
            .clipShape(Circle())
    }
}

struct SceneHeader: View {
    let assetName: String
    var height: CGFloat = 148

    var body: some View {
        let metrics = SceneArt.listMetrics(for: assetName)
        let renderedWidth = height * metrics.aspect
        AppTheme.chrome
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .overlay {
                Image(assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: renderedWidth, height: height, alignment: .center)
                    .offset(
                        x: renderedWidth * (0.5 - metrics.anchorX),
                        y: height * (1 - SceneArt.contentBottom(for: assetName))
                    )
            }
            .clipped()
    }
}

struct LevelBar: View {
    let level: Int
    let rankTitle: String
    let xp: Int
    let fraction: Double
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            RankBadge(level: level)
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text("Nv \(level)")
                        .font(AppTheme.captionBoldFont)
                        .foregroundStyle(AppTheme.courseAccent)
                    Text(rankTitle)
                        .font(AppTheme.captionFont)
                    Spacer(minLength: 8)
                    Text("\(xp) XP")
                        .font(AppTheme.captionBoldFont)
                        .foregroundStyle(AppTheme.reward)
                }
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(AppTheme.courseAccent.opacity(0.18))
                        Capsule()
                            .fill(AppTheme.courseAccent)
                            .frame(width: proxy.size.width * min(max(fraction, 0), 1))
                    }
                }
                .frame(height: 4)
            }
        }
        .padding(.horizontal, AppTheme.pagePadding)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(colorScheme == .dark ? AppTheme.chrome : AppTheme.paper)
    }
}

struct SuccessText: View {
    let text: String
    @Environment(\.appPalette) private var palette

    var body: some View {
        Text(text)
            .font(AppTheme.headlineFont)
            .foregroundStyle(palette.correct)
    }
}

struct TintedPanel<Content: View>: View {
    var role: ColorRole = .challenge
    var spacing: CGFloat = AppTheme.calloutSpacing
    @ViewBuilder var content: () -> Content
    @Environment(\.appPalette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.pagePadding)
        .background(
            palette.color(for: role).opacity(0.16),
            in: RoundedRectangle(cornerRadius: AppTheme.panelRadius, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: AppTheme.panelRadius, style: .continuous)
                .strokeBorder(palette.color(for: role).opacity(0.55), lineWidth: 1.5)
        }
    }
}

struct TextCallout: View {
    let title: String
    let message: String
    let role: ColorRole

    var body: some View {
        TintedPanel(role: role) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.18), in: Circle())
                VStack(alignment: .leading, spacing: AppTheme.calloutSpacing) {
                    CaptionLabel(text: title, role: role, bold: true)
                    BodyText(text: message)
                }
            }
        }
    }

    private var symbol: String {
        switch role {
        case .tip:
            "lightbulb.fill"
        case .warning:
            "exclamationmark.triangle.fill"
        case .challenge:
            "flag.fill"
        case .correct:
            "checkmark.circle.fill"
        case .incorrect:
            "xmark.circle.fill"
        case .secondary:
            "circle.fill"
        }
    }

    @Environment(\.appPalette) private var palette

    private var color: Color {
        palette.color(for: role)
    }
}

struct CodePanel<Content: View>: View {
    var title: String?
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.quizSpacing) {
            HStack(spacing: 6) {
                Circle().fill(AppTheme.danger).frame(width: 10, height: 10)
                Circle().fill(AppTheme.emphasis).frame(width: 10, height: 10)
                Circle().fill(AppTheme.success).frame(width: 10, height: 10)
                Spacer(minLength: 8)
                if let title {
                    Text(title)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.inkMuted)
                }
            }
            ScrollView(.horizontal) {
                content()
                    .fixedSize(horizontal: true, vertical: false)
                    .environment(\.colorScheme, .dark)
            }
        }
        .padding(AppTheme.pagePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.canvas, in: RoundedRectangle(cornerRadius: AppTheme.panelRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AppTheme.panelRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        }
    }
}

struct ChoiceLabel: View {
    let text: String
    let tone: AnswerTone
    var isSelected: Bool = false
    var isCode: Bool = false
    @Environment(\.appPalette) private var palette

    var body: some View {
        Group {
            if isCode {
                ScrollView(.horizontal) {
                    SwiftCodeText(source: text)
                        .fixedSize(horizontal: true, vertical: false)
                }
            } else {
                Text(text)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.choicePadding)
        .background(palette.choiceFill(tone), in: RoundedRectangle(cornerRadius: AppTheme.choiceRadius))
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: AppTheme.choiceRadius)
                    .strokeBorder(palette.color(for: .challenge), lineWidth: 2)
            }
        }
    }
}

struct WordChipLabel: View {
    let text: String
    let isUsed: Bool

    var body: some View {
        Text(text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.chipVerticalPadding)
            .background(AppTheme.chipFill(isUsed: isUsed), in: RoundedRectangle(cornerRadius: AppTheme.chipRadius))
    }
}

struct BlankLabel: View {
    let text: String
    let tone: AnswerTone
    @Environment(\.appPalette) private var palette

    var body: some View {
        Text(text)
            .padding(.horizontal, AppTheme.blankHorizontalPadding)
            .padding(.vertical, AppTheme.blankVerticalPadding)
            .background(palette.blankFill(tone), in: RoundedRectangle(cornerRadius: AppTheme.blankRadius))
    }
}

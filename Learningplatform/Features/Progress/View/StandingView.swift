import SwiftUI

struct StandingView: View {
    let modelView: StandingModelView
    var onSelect: (String) -> Void = { _ in }
    var onChooseAvatar: () -> Void = {}

    var body: some View {
        ScreenColumn {
            VStack(spacing: 8) {
                AvatarPortrait(
                    assetName: modelView.avatar.assetName,
                    size: 200,
                    plate: AvatarInk.plate(for: modelView.avatar.species)
                )
                HeadlineText(text: "\(modelView.avatar.species) \(modelView.avatar.name)")
                Button("Elegir avatar", action: onChooseAvatar)
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.courseAccent)
            }
            .frame(maxWidth: .infinity)

            LevelBar(
                level: modelView.level,
                rankTitle: modelView.rankTitle,
                xp: modelView.xp,
                fraction: modelView.levelFraction
            )
            SupportingText(text: modelView.readyLabel)

            SectionTitle(text: "Cursos")

            ForEach(modelView.rows) { course in
                Button {
                    onSelect(course.id)
                } label: {
                    QuietRow(
                        title: course.name,
                        detail: course.detail,
                        art: SceneArt.courseHeader,
                        plate: AppTheme.courseAccent,
                        isSelected: course.isSelected
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

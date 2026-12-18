import SwiftUI

struct CourseView: View {
    let modelView: CourseModelView
    var onSelect: (String) -> Void = { _ in }

    var body: some View {
        ScreenColumn {
            SceneHeader(assetName: SceneArt.courseHeader, height: 116)
                .padding(.horizontal, -AppTheme.pagePadding)
                .padding(.top, -AppTheme.pagePadding)
            HeaderStack {
                TitleText(text: modelView.name)
                SubtitleText(text: modelView.summary)
            }

            SectionTitle(text: "Mapa de mundos")

            ForEach(modelView.worlds) { world in
                Button {
                    onSelect(world.id)
                } label: {
                    QuietRow(
                        title: world.title,
                        detail: "\(world.level) · \(world.lessonsLabel)",
                        art: SceneArt.headerAsset(worldID: world.id),
                        plate: Color(hex: world.accentHex)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

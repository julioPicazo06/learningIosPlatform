import SwiftUI

struct WorldView: View {
    let modelView: WorldModelView
    var onSelect: (String) -> Void = { _ in }

    var body: some View {
        let accent = Color(hex: modelView.accentHex)
        let currentID = modelView.pathLessons.first { !$0.isReady }?.id
        let stops = modelView.pathLessons.enumerated().map { index, lesson in
            LessonPathStop(
                id: lesson.id,
                number: index + 1,
                title: lesson.title,
                detail: lesson.statusLabel,
                isReady: lesson.isReady,
                isCurrent: lesson.id == currentID
            )
        }
        ScreenColumn {
            SceneHeader(assetName: SceneArt.headerAsset(worldID: modelView.id))
                .padding(.horizontal, -AppTheme.pagePadding)
                .padding(.top, -AppTheme.pagePadding)
            HeaderStack {
                TitleText(text: modelView.title)
                SubtitleText(text: "\(modelView.level) · \(modelView.summary)")
            }
            LessonPathMap(stops: stops, accent: accent, onSelect: onSelect)
        }
    }
}

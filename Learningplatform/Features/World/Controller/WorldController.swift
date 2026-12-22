import SwiftUI

struct WorldController: View {
    private let progress: LearningProgress
    private let development: DevelopmentSettings
    @State private var modelView: WorldModelView
    @State private var selectedLessonID: String?
    @State private var lessonBackID: UUID?
    @Environment(\.pushBack) private var pushBack
    @Environment(\.popBack) private var popBack

    init(
        world: World,
        progress: LearningProgress,
        development: DevelopmentSettings = DevelopmentSettings()
    ) {
        self.progress = progress
        self.development = development
        _modelView = State(initialValue: WorldModelView(world: world, progress: progress))
    }

    var body: some View {
        Group {
            if let lessonID = selectedLessonID, let lesson = modelView.lesson(id: lessonID) {
                LessonController(
                    lesson: lesson,
                    progress: progress,
                    accentHex: modelView.accentHex,
                    presenterAsset: SceneArt.presenterAsset(worldID: modelView.id),
                    development: development,
                    onContinue: { continueFrom(lessonID) }
                )
                .id(lessonID)
            } else {
                WorldView(modelView: modelView, onSelect: open)
            }
        }
        .onChange(of: selectedLessonID) { _, lessonID in
            if lessonID != nil {
                guard lessonBackID == nil else { return }
                lessonBackID = pushBack { selectedLessonID = nil }
            } else {
                releaseLessonBack()
            }
        }
        .onDisappear {
            releaseLessonBack()
        }
    }

    private func releaseLessonBack() {
        guard let lessonBackID else { return }
        popBack(lessonBackID)
        self.lessonBackID = nil
    }

    private func open(lessonID: String) {
        guard modelView.pathLessons.contains(where: { $0.id == lessonID }) else { return }
        selectedLessonID = lessonID
    }

    private func continueFrom(_ lessonID: String) {
        if let next = modelView.nextLesson(after: lessonID) {
            selectedLessonID = next.id
        } else {
            selectedLessonID = nil
        }
    }
}

#Preview {
    NavigationStack {
        WorldController(world: Catalog.fundamentos, progress: LearningProgress())
    }
}

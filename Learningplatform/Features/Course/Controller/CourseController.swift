import SwiftUI

struct CourseController: View {
    private let progress: LearningProgress
    private let development: DevelopmentSettings
    @State private var modelView: CourseModelView
    @State private var selectedWorldID: String?
    @State private var worldBackID: UUID?
    @Environment(\.pushBack) private var pushBack
    @Environment(\.popBack) private var popBack

    init(
        course: Course,
        progress: LearningProgress,
        development: DevelopmentSettings = DevelopmentSettings()
    ) {
        self.progress = progress
        self.development = development
        _modelView = State(initialValue: CourseModelView(course: course, progress: progress))
    }

    var body: some View {
        Group {
            if let worldID = selectedWorldID, let world = modelView.world(id: worldID) {
                WorldController(world: world, progress: progress, development: development)
            } else {
                CourseView(modelView: modelView, onSelect: open)
            }
        }
        .hiddenNavigationBar()
        .onChange(of: selectedWorldID) { _, worldID in
            if worldID == nil {
                releaseWorldBack()
            }
        }
        .onDisappear {
            releaseWorldBack()
        }
    }

    private func open(worldID: String) {
        guard modelView.canOpen(id: worldID) else { return }
        selectedWorldID = worldID
        guard worldBackID == nil else { return }
        worldBackID = pushBack { selectedWorldID = nil }
    }

    private func releaseWorldBack() {
        guard let worldBackID else { return }
        popBack(worldBackID)
        self.worldBackID = nil
    }
}

#Preview {
    NavigationStack {
        CourseController(course: Catalog.swift, progress: LearningProgress())
    }
}

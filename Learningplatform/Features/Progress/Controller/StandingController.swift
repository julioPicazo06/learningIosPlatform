import SwiftUI

struct StandingController: View {
    @State private var modelView: StandingModelView
    private let onSelect: (String) -> Void
    private let onChooseAvatar: () -> Void

    init(
        progress: LearningProgress,
        selectedCourseID: String,
        onSelect: @escaping (String) -> Void,
        onChooseAvatar: @escaping () -> Void = {}
    ) {
        _modelView = State(initialValue: StandingModelView(
            progress: progress,
            selectedCourseID: selectedCourseID
        ))
        self.onSelect = onSelect
        self.onChooseAvatar = onChooseAvatar
    }

    var body: some View {
        StandingView(modelView: modelView, onSelect: choose, onChooseAvatar: onChooseAvatar)
            .navigationTitle("Tu progreso")
    }

    private func choose(id: String) {
        modelView.select(id: id)
        onSelect(id)
    }
}

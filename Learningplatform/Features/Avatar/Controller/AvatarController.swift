import SwiftUI

struct AvatarController: View {
    @State private var modelView: AvatarModelView

    init(progress: LearningProgress) {
        _modelView = State(initialValue: AvatarModelView(progress: progress))
    }

    var body: some View {
        AvatarView(modelView: modelView, onSelect: modelView.select)
            .navigationTitle("Elige tu avatar")
    }
}

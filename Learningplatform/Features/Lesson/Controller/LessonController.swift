import SwiftUI

struct LessonController: View {
    @State private var modelView: LessonModelView
    private let onContinue: () -> Void

    init(
        lesson: Lesson,
        progress: LearningProgress,
        accentHex: String = "#A3D53E",
        onContinue: @escaping () -> Void = {}
    ) {
        _modelView = State(initialValue: LessonModelView(
            lesson: lesson,
            progress: progress,
            accentHex: accentHex
        ))
        self.onContinue = onContinue
    }

    var body: some View {
        LessonView(
            modelView: modelView,
            onChoose: choose,
            onPlace: place,
            onClear: clear,
            onTake: take,
            onReturn: returnLine,
            onSelectTerm: selectTerm,
            onPairMeaning: pairMeaning,
            onCheck: check,
            onAdvance: advance,
            onRetreat: retreat
        )
        .hiddenNavigationBar()
    }

    private func advance() {
        if modelView.isLastStep {
            onContinue()
        } else {
            modelView.advanceStep()
        }
    }

    private func retreat() {
        modelView.retreatStep()
    }

    private func choose(blockID: Int, optionIndex: Int) {
        modelView.choose(blockID: blockID, optionIndex: optionIndex)
    }

    private func place(blockID: Int, word: String) {
        modelView.place(blockID: blockID, word: word)
    }

    private func clear(blockID: Int, blankIndex: Int) {
        modelView.clear(blockID: blockID, blankIndex: blankIndex)
    }

    private func take(blockID: Int, lineID: Int) {
        modelView.take(blockID: blockID, lineID: lineID)
    }

    private func returnLine(blockID: Int, lineID: Int) {
        modelView.returnLine(blockID: blockID, lineID: lineID)
    }

    private func selectTerm(blockID: Int, pairID: Int) {
        modelView.selectTerm(blockID: blockID, pairID: pairID)
    }

    private func pairMeaning(blockID: Int, pairID: Int) {
        modelView.pairMeaning(blockID: blockID, pairID: pairID)
    }

    private func check(blockID: Int) {
        modelView.check(blockID: blockID)
    }
}

#Preview {
    NavigationStack {
        LessonController(lesson: Catalog.letVersusVar, progress: LearningProgress())
    }
}

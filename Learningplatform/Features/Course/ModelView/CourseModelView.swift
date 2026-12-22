import Observation

nonisolated struct CourseWorldItem: Identifiable, Equatable, Sendable {
    let id: String
    let emoji: String
    let title: String
    let summary: String
    let level: String
    let accentHex: String
    let lessonCount: Int
    let isOpen: Bool

    var lessonsLabel: String {
        lessonCount == 1 ? "1 lección" : "\(lessonCount) lecciones"
    }
}

@Observable
final class CourseModelView {
    private let course: Course
    private let progress: LearningProgress

    init(course: Course, progress: LearningProgress) {
        self.course = course
        self.progress = progress
    }

    var id: String { course.id }
    var emoji: String { course.emoji }
    var name: String { course.name }
    var summary: String { course.summary }

    var worlds: [CourseWorldItem] {
        let source = course.worlds
        return source.enumerated().map { index, world in
            let previousDone = index == 0 || isComplete(source[index - 1])
            return CourseWorldItem(
                id: world.id,
                emoji: world.emoji,
                title: world.title,
                summary: world.summary,
                level: world.level,
                accentHex: world.accentHex,
                lessonCount: world.lessons.count,
                isOpen: previousDone
            )
        }
    }

    func canOpen(id: String) -> Bool {
        worlds.first { $0.id == id }?.isOpen == true
    }

    private func isComplete(_ world: World) -> Bool {
        !world.lessons.isEmpty && world.lessons.allSatisfy { progress.isReady(lessonID: $0.id) }
    }

    func world(id: String) -> World? {
        course.worlds.first { $0.id == id }
    }
}

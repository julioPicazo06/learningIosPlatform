import Observation

nonisolated struct CourseWorldItem: Identifiable, Equatable, Sendable {
    let id: String
    let emoji: String
    let title: String
    let summary: String
    let level: String
    let accentHex: String
    let lessonCount: Int

    var lessonsLabel: String {
        lessonCount == 1 ? "1 lección" : "\(lessonCount) lecciones"
    }
}

@Observable
final class CourseModelView {
    private let course: Course

    init(course: Course) {
        self.course = course
    }

    var id: String { course.id }
    var emoji: String { course.emoji }
    var name: String { course.name }
    var summary: String { course.summary }

    var worlds: [CourseWorldItem] {
        course.worlds.map { world in
            CourseWorldItem(
                id: world.id,
                emoji: world.emoji,
                title: world.title,
                summary: world.summary,
                level: world.level,
                accentHex: world.accentHex,
                lessonCount: world.lessons.count
            )
        }
    }

    func world(id: String) -> World? {
        course.worlds.first { $0.id == id }
    }
}

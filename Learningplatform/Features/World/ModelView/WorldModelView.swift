import Observation

nonisolated struct WorldLessonItem: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let challengeCount: Int
    let isReady: Bool

    var challengesLabel: String {
        challengeCount == 1 ? "1 reto" : "\(challengeCount) retos"
    }

    var statusLabel: String {
        isReady ? "" : challengesLabel
    }
}

@Observable
final class WorldModelView {
    private let world: World
    private let progress: LearningProgress

    init(world: World, progress: LearningProgress) {
        self.world = world
        self.progress = progress
    }

    var id: String { world.id }
    var emoji: String { world.emoji }
    var title: String { world.title }
    var summary: String { world.summary }
    var level: String { world.level }
    var accentHex: String { world.accentHex }

    var lessons: [WorldLessonItem] {
        world.lessons.map { lesson in
            WorldLessonItem(
                id: lesson.id,
                title: lesson.title,
                challengeCount: lesson.requiredBlockIndexes.count,
                isReady: progress.isReady(lessonID: lesson.id)
            )
        }
    }

    /// Completadas y la que toca. La siguiente no aparece hasta terminar la actual.
    var pathLessons: [WorldLessonItem] {
        let items = lessons
        guard let current = items.firstIndex(where: { !$0.isReady }) else {
            return items
        }
        return Array(items.prefix(through: current))
    }

    func lesson(id: String) -> Lesson? {
        world.lessons.first { $0.id == id }
    }

    func nextLesson(after id: String) -> Lesson? {
        guard let index = world.lessons.firstIndex(where: { $0.id == id }) else { return nil }
        let next = world.lessons.index(after: index)
        guard world.lessons.indices.contains(next) else { return nil }
        return world.lessons[next]
    }
}

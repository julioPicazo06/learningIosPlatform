import Observation

nonisolated struct StandingCourse: Identifiable, Equatable, Sendable {
    let id: String
    let emoji: String
    let name: String
    let detail: String
    let isSelected: Bool
}

@Observable
final class StandingModelView {
    private let courses: [Course]
    private let progress: LearningProgress
    private(set) var selectedCourseID: String

    init(
        courses: [Course] = Catalog.courses,
        progress: LearningProgress,
        selectedCourseID: String
    ) {
        self.courses = courses
        self.progress = progress
        self.selectedCourseID = selectedCourseID
    }

    var level: Int { progress.level }
    var rankTitle: String { progress.levelTitle }
    var xp: Int { progress.xp }
    var levelFraction: Double { progress.levelFraction }

    var avatar: AvatarOption { AvatarCatalog.stage(id: progress.avatarID, xp: progress.xp) }

    var readyLabel: String {
        let lessons = courses.flatMap(\.worlds).flatMap(\.lessons)
        let ready = lessons.filter { progress.isReady(lessonID: $0.id) }.count
        return "\(ready) de \(lessons.count) lecciones listas"
    }

    var rows: [StandingCourse] {
        courses.map { course in
            let lessons = course.worlds.flatMap(\.lessons)
            let ready = lessons.filter { progress.isReady(lessonID: $0.id) }.count
            return StandingCourse(
                id: course.id,
                emoji: course.emoji,
                name: course.name,
                detail: "\(ready) de \(lessons.count) lecciones",
                isSelected: course.id == selectedCourseID
            )
        }
    }

    func select(id: String) {
        guard courses.contains(where: { $0.id == id }) else { return }
        selectedCourseID = id
    }
}

import Observation

nonisolated struct HomeCourse: Identifiable, Equatable, Sendable {
    let id: String
    let emoji: String
    let name: String
    let tagline: String
    let worldCount: Int

    var worldsLabel: String {
        worldCount == 1 ? "1 mundo" : "\(worldCount) mundos"
    }
}

@Observable
final class HomeModelView {
    private var courses: [Course]
    private let progress: LearningProgress

    init(courses: [Course] = [], progress: LearningProgress = LearningProgress()) {
        self.courses = courses
        self.progress = progress
    }

    func use(_ courses: [Course]) {
        self.courses = courses
    }

    var level: Int { progress.level }
    var rankTitle: String { progress.levelTitle }
    var xp: Int { progress.xp }
    var levelFraction: Double { progress.levelFraction }
    var avatarAssetName: String { avatar.assetName }
    var avatarSpecies: String { avatar.species }

    private var avatar: AvatarOption {
        AvatarCatalog.stage(id: progress.avatarID, xp: progress.xp)
    }

    var rows: [HomeCourse] {
        courses.map { course in
            HomeCourse(
                id: course.id,
                emoji: course.emoji,
                name: course.name,
                tagline: course.tagline,
                worldCount: course.worlds.count
            )
        }
    }

    func course(id: String) -> Course? {
        courses.first { $0.id == id }
    }
}

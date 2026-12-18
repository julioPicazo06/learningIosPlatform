import Observation

nonisolated enum PaletteChoice: String, Codable, Equatable, Sendable, CaseIterable {
    case bosque
    case tinta
}

nonisolated struct StoredChallenge: Codable, Equatable, Sendable {
    let lessonID: String
    let blockID: Int
    let count: Int
}

nonisolated struct ProgressSnapshot: Codable, Equatable, Sendable {
    var xp: Int
    var readyLessonIDs: [String]
    var failures: [StoredChallenge]
    var awarded: [StoredChallenge]
    var palette: PaletteChoice
    var avatarID: String

    static let empty = ProgressSnapshot(
        xp: 0,
        readyLessonIDs: [],
        failures: [],
        awarded: [],
        palette: .bosque,
        avatarID: AvatarCatalog.fallbackID
    )

    init(
        xp: Int,
        readyLessonIDs: [String],
        failures: [StoredChallenge],
        awarded: [StoredChallenge],
        palette: PaletteChoice,
        avatarID: String
    ) {
        self.xp = xp
        self.readyLessonIDs = readyLessonIDs
        self.failures = failures
        self.awarded = awarded
        self.palette = palette
        self.avatarID = avatarID
    }

    private enum CodingKeys: String, CodingKey {
        case xp
        case readyLessonIDs
        case failures
        case awarded
        case palette
        case avatarID
    }

    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        xp = try container.decode(Int.self, forKey: .xp)
        readyLessonIDs = try container.decode([String].self, forKey: .readyLessonIDs)
        failures = try container.decode([StoredChallenge].self, forKey: .failures)
        awarded = try container.decode([StoredChallenge].self, forKey: .awarded)
        palette = try container.decodeIfPresent(PaletteChoice.self, forKey: .palette) ?? .bosque
        avatarID = try container.decodeIfPresent(String.self, forKey: .avatarID) ?? AvatarCatalog.fallbackID
    }

    nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(xp, forKey: .xp)
        try container.encode(readyLessonIDs, forKey: .readyLessonIDs)
        try container.encode(failures, forKey: .failures)
        try container.encode(awarded, forKey: .awarded)
        try container.encode(palette, forKey: .palette)
        try container.encode(avatarID, forKey: .avatarID)
    }
}

nonisolated private struct ChallengeKey: Hashable, Sendable {
    let lessonID: String
    let blockID: Int
}

@Observable
final class LearningProgress {
    private enum Reward {
        static let firstTry = 10
        static let retry = 5
        static let lesson = 25
    }

    private enum Rank {
        static let step = 150
        static let titles = [
            "Aprendiz", "Explorador", "Programador", "Dev",
            "Arquitecto", "Senior", "Maestro"
        ]
    }

    private var readyLessonIDs: Set<String>
    private var failures: [ChallengeKey: Int]
    private var awarded: [ChallengeKey: Int]
    private(set) var xp: Int
    private(set) var palette: PaletteChoice
    private(set) var avatarID: String
    var onChange: ((ProgressSnapshot) -> Void)?

    init(snapshot: ProgressSnapshot = .empty) {
        xp = snapshot.xp
        readyLessonIDs = Set(snapshot.readyLessonIDs)
        failures = Self.counts(in: snapshot.failures)
        awarded = Self.counts(in: snapshot.awarded)
        palette = snapshot.palette
        avatarID = snapshot.avatarID
    }

    var level: Int { xp / Rank.step + 1 }

    /// Cuánto del nivel actual está lleno, de 0 a 1. Al subir de nivel vuelve a 0.
    var levelFraction: Double {
        Double(xp % Rank.step) / Double(Rank.step)
    }

    var levelTitle: String {
        let index = min(level - 1, Rank.titles.count - 1)
        return Rank.titles[index]
    }

    func snapshot() -> ProgressSnapshot {
        ProgressSnapshot(
            xp: xp,
            readyLessonIDs: readyLessonIDs.sorted(),
            failures: stored(failures),
            awarded: stored(awarded),
            palette: palette,
            avatarID: avatarID
        )
    }

    func selectAvatar(id: String) {
        guard let option = AvatarCatalog.option(id: id), option.requiredXP == 0 else { return }
        guard avatarID != option.id else { return }
        avatarID = option.id
        touch()
    }

    /// Deja la experiencia en cero y conserva el avatar elegido.
    func resetExperience() {
        xp = 0
        readyLessonIDs = []
        failures = [:]
        awarded = [:]
        touch()
    }

    func replace(with snapshot: ProgressSnapshot) {
        xp = snapshot.xp
        readyLessonIDs = Set(snapshot.readyLessonIDs)
        failures = Self.counts(in: snapshot.failures)
        awarded = Self.counts(in: snapshot.awarded)
        palette = snapshot.palette
        avatarID = snapshot.avatarID
        touch()
    }

    func selectPalette(_ choice: PaletteChoice) {
        guard palette != choice else { return }
        palette = choice
        touch()
    }

    func isReady(lessonID: String) -> Bool {
        readyLessonIDs.contains(lessonID)
    }

    func recordFailure(lessonID: String, blockID: Int) {
        let key = ChallengeKey(lessonID: lessonID, blockID: blockID)
        guard awarded[key] == nil else { return }
        failures[key, default: 0] += 1
        touch()
    }

    func award(lessonID: String, blockID: Int) -> Int {
        let key = ChallengeKey(lessonID: lessonID, blockID: blockID)
        if awarded[key] != nil { return 0 }
        let gained = (failures[key] ?? 0) == 0 ? Reward.firstTry : Reward.retry
        awarded[key] = gained
        xp += gained
        touch()
        return gained
    }

    func markReady(lessonID: String) -> Int {
        guard readyLessonIDs.insert(lessonID).inserted else { return 0 }
        xp += Reward.lesson
        touch()
        return Reward.lesson
    }

    private func touch() {
        onChange?(snapshot())
    }

    private static func counts(in rows: [StoredChallenge]) -> [ChallengeKey: Int] {
        var result: [ChallengeKey: Int] = [:]
        for row in rows {
            result[ChallengeKey(lessonID: row.lessonID, blockID: row.blockID)] = row.count
        }
        return result
    }

    private func stored(_ values: [ChallengeKey: Int]) -> [StoredChallenge] {
        values
            .map { StoredChallenge(lessonID: $0.key.lessonID, blockID: $0.key.blockID, count: $0.value) }
            .sorted { lhs, rhs in
                if lhs.lessonID != rhs.lessonID { return lhs.lessonID < rhs.lessonID }
                return lhs.blockID < rhs.blockID
            }
    }
}

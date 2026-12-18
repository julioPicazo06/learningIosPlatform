import Foundation

enum ProgressArchive {
    private static let key = "Learningplatform.progress"
    private static let stashKey = "Learningplatform.progress.stash"

    static func load() -> ProgressSnapshot {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return .empty
        }
        return (try? JSONDecoder().decode(ProgressSnapshot.self, from: data)) ?? .empty
    }

    static func save(_ snapshot: ProgressSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func loadStash() -> ProgressSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: stashKey) else { return nil }
        return try? JSONDecoder().decode(ProgressSnapshot.self, from: data)
    }

    static func saveStash(_ snapshot: ProgressSnapshot?) {
        guard let snapshot else {
            UserDefaults.standard.removeObject(forKey: stashKey)
            return
        }
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: stashKey)
    }
}

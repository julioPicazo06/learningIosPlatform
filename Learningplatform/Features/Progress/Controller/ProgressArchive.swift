import Foundation

enum ProgressArchive {
    private static let key = "Learningplatform.progress"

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
}

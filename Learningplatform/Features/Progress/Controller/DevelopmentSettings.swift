import Foundation
import Observation

/// Mientras está activo, Continuar avanza la lección sin resolver los retos.
@Observable
final class DevelopmentSettings {
    private static let key = "Learningplatform.development.gesture"

    var skipsChallenges: Bool {
        didSet { UserDefaults.standard.set(skipsChallenges, forKey: Self.key) }
    }

    init() {
        skipsChallenges = UserDefaults.standard.bool(forKey: Self.key)
    }
}

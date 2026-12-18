import Observation

nonisolated struct AvatarChoice: Identifiable, Equatable, Sendable {
    let id: String
    let species: String
    let assetName: String
    let isSelected: Bool
}

@Observable
final class AvatarModelView {
    private let progress: LearningProgress

    init(progress: LearningProgress) {
        self.progress = progress
    }

    var current: AvatarOption {
        AvatarCatalog.stage(id: progress.avatarID, xp: progress.xp)
    }

    var evolutionNote: String {
        let next = AvatarCatalog.all
            .filter { $0.species == current.species && $0.requiredXP > progress.xp }
            .min { $0.requiredXP < $1.requiredXP }
        if let next {
            return "La siguiente forma, \(next.name), llega a \(next.requiredXP) XP."
        }
        return "Esta es su forma más avanzada."
    }

    var choices: [AvatarChoice] {
        let chosen = AvatarCatalog.species(of: progress.avatarID)
        return AvatarCatalog.basics.map { option in
            AvatarChoice(
                id: option.id,
                species: option.species,
                assetName: option.assetName,
                isSelected: option.species == chosen
            )
        }
    }

    func select(id: String) {
        progress.selectAvatar(id: id)
    }
}

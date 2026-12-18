nonisolated struct AvatarOption: Identifiable, Equatable, Sendable {
    let id: String
    let species: String
    let name: String
    let assetName: String
    let requiredXP: Int

    var requiredLevel: Int { requiredXP / 150 + 1 }
}

nonisolated enum AvatarCatalog {
    static let fallbackID = "lobo-cachorro"

    static let all: [AvatarOption] = [
        AvatarOption(id: "lobo-cachorro", species: "Lobo", name: "Cachorro", assetName: "lobo_01_cachorro", requiredXP: 0),
        AvatarOption(id: "lobo-joven", species: "Lobo", name: "Joven", assetName: "lobo_02_joven", requiredXP: 150),
        AvatarOption(id: "lobo-explorador", species: "Lobo", name: "Explorador", assetName: "lobo_03_explorador", requiredXP: 300),
        AvatarOption(id: "lobo-guardian", species: "Lobo", name: "Guardián", assetName: "lobo_04_guardian", requiredXP: 600),
        AvatarOption(id: "gato-gatito", species: "Gato", name: "Gatito", assetName: "gato_01_gatito", requiredXP: 0),
        AvatarOption(id: "gato-travieso", species: "Gato", name: "Travieso", assetName: "gato_02_travieso", requiredXP: 150),
        AvatarOption(id: "gato-aventurero", species: "Gato", name: "Aventurero", assetName: "gato_03_aventurero", requiredXP: 300),
        AvatarOption(id: "gato-sabio", species: "Gato", name: "Sabio", assetName: "gato_04_sabio", requiredXP: 600),
    ]

    static var basics: [AvatarOption] {
        all.filter { $0.requiredXP == 0 }
    }

    static func option(id: String) -> AvatarOption? {
        all.first { $0.id == id }
    }

    static func resolved(id: String) -> AvatarOption {
        option(id: id) ?? all[0]
    }

    static func species(of id: String) -> String {
        resolved(id: id).species
    }

    /// La forma visible de la especie elegida. Sube sola con el XP; no se elige a mano.
    static func stage(id: String, xp: Int) -> AvatarOption {
        let species = species(of: id)
        return all
            .filter { $0.species == species && $0.requiredXP <= xp }
            .max { $0.requiredXP < $1.requiredXP }
            ?? resolved(id: fallbackID)
    }
}

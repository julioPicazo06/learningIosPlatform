nonisolated enum Catalog {
    static let courses: [Course] = CatalogArchive.load()

    static var swift: Course {
        courses.first { $0.id == "swift" } ?? Course(
            id: "swift",
            name: "Swift & iOS",
            emoji: "🐦",
            tagline: "",
            summary: "",
            worlds: []
        )
    }

    static var fundamentos: World {
        swift.worlds.first { $0.id == "fundamentos" } ?? World(
            id: "fundamentos",
            emoji: "🏝️",
            title: "Isla Fundamentos",
            summary: "",
            level: "Básico",
            accentHex: "#A3D53E",
            lessons: []
        )
    }

    static var letVersusVar: Lesson {
        fundamentos.lessons.first { $0.id == "vars" } ?? Lesson(
            id: "vars",
            title: "Variables y constantes: let vs var",
            blocks: []
        )
    }
}

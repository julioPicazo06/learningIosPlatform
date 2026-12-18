import Foundation

nonisolated struct CourseFile: Codable, Equatable, Sendable {
    var courses: [Course]
}

nonisolated enum CatalogArchive {
    static func load() -> [Course] {
        guard let url = Bundle.main.url(forResource: "courses", withExtension: "json") else {
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let file = try JSONDecoder().decode(CourseFile.self, from: data)
            return file.courses
        } catch {
            print("No se pudo leer courses.json: \(error)")
            return []
        }
    }
}

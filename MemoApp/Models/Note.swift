import Foundation

struct Note: Codable, Identifiable, Equatable {
    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date

    static func new() -> Note {
        let now = Date()
        return Note(id: UUID(), title: "", body: "", createdAt: now, updatedAt: now)
    }
}

struct Settings: Codable, Equatable {
    var fontSize: Double
    var fontPostScriptName: String?

    static let `default` = Settings(fontSize: 17, fontPostScriptName: nil)
}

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
    var titleFontPostScriptName: String?
    var codeFontPostScriptName: String?
    var lineHeight: Double
    var lineWidthEm: Double
    var paragraphSpacingEm: Double
    var paragraphIndentEm: Double

    static let `default` = Settings(
        fontSize: 16,
        fontPostScriptName: nil,
        titleFontPostScriptName: nil,
        codeFontPostScriptName: nil,
        lineHeight: 1.5,
        lineWidthEm: 48,
        paragraphSpacingEm: 0,
        paragraphIndentEm: 3
    )
}

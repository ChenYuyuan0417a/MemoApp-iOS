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

    enum CodingKeys: CodingKey {
        case fontSize, fontPostScriptName, titleFontPostScriptName, codeFontPostScriptName
        case lineHeight, lineWidthEm, paragraphSpacingEm, paragraphIndentEm
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        fontSize = try c.decodeIfPresent(Double.self, .fontSize) ?? 16
        fontPostScriptName = try c.decodeIfPresent(String.self, .fontPostScriptName)
        titleFontPostScriptName = try c.decodeIfPresent(String.self, .titleFontPostScriptName)
        codeFontPostScriptName = try c.decodeIfPresent(String.self, .codeFontPostScriptName)
        lineHeight = try c.decodeIfPresent(Double.self, .lineHeight) ?? 1.5
        lineWidthEm = try c.decodeIfPresent(Double.self, .lineWidthEm) ?? 48
        paragraphSpacingEm = try c.decodeIfPresent(Double.self, .paragraphSpacingEm) ?? 0
        paragraphIndentEm = try c.decodeIfPresent(Double.self, .paragraphIndentEm) ?? 3
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(fontSize, forKey: .fontSize)
        try c.encodeIfPresent(fontPostScriptName, forKey: .fontPostScriptName)
        try c.encodeIfPresent(titleFontPostScriptName, forKey: .titleFontPostScriptName)
        try c.encodeIfPresent(codeFontPostScriptName, forKey: .codeFontPostScriptName)
        try c.encode(lineHeight, forKey: .lineHeight)
        try c.encode(lineWidthEm, forKey: .lineWidthEm)
        try c.encode(paragraphSpacingEm, forKey: .paragraphSpacingEm)
        try c.encode(paragraphIndentEm, forKey: .paragraphIndentEm)
    }

    init(fontSize: Double, fontPostScriptName: String?, titleFontPostScriptName: String?, codeFontPostScriptName: String?, lineHeight: Double, lineWidthEm: Double, paragraphSpacingEm: Double, paragraphIndentEm: Double) {
        self.fontSize = fontSize
        self.fontPostScriptName = fontPostScriptName
        self.titleFontPostScriptName = titleFontPostScriptName
        self.codeFontPostScriptName = codeFontPostScriptName
        self.lineHeight = lineHeight
        self.lineWidthEm = lineWidthEm
        self.paragraphSpacingEm = paragraphSpacingEm
        self.paragraphIndentEm = paragraphIndentEm
    }
}

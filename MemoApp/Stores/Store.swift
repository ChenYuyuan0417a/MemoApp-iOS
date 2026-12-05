import Foundation
import UIKit
import Combine

final class Store: ObservableObject {
    @Published var notes: [Note]
    @Published var settings: Settings
    @Published var installedFonts: [FontManager.InstalledFont]
    @Published var errorMessage: String?

    private let fm = FileManager.default
    private let docs: URL
    private let notesURL: URL
    private let settingsURL: URL
    private var saveWorkItem: DispatchWorkItem?

    init() {
        docs = fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
        notesURL = docs.appendingPathComponent("notes.json")
        settingsURL = docs.appendingPathComponent("settings.json")

        notes = Self.load(notesURL, default: [])
        settings = Self.load(settingsURL, default: .default)
        installedFonts = FontManager.shared.installed
        notes.sort { $0.updatedAt > $1.updatedAt }
    }

    // MARK: - Notes

    @discardableResult
    func addNote() -> Note {
        let note = Note.new()
        notes.insert(note, at: 0)
        saveNotes()
        return note
    }

    func deleteNote(_ id: UUID) {
        notes.removeAll { $0.id == id }
        saveNotes()
    }

    func setTitle(_ id: UUID, _ title: String) {
        guard let i = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[i].title = title
        notes[i].updatedAt = Date()
        persistLater()
    }

    func setBody(_ id: UUID, _ body: String) {
        guard let i = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[i].body = body
        notes[i].title = Self.derivedTitle(from: body)
        notes[i].updatedAt = Date()
        persistLater()
    }

    func note(id: UUID) -> Note? {
        notes.first { $0.id == id }
    }

    // MARK: - Fonts & Metrics

    var fontSize: CGFloat { CGFloat(settings.fontSize) }

    var editorFont: UIFont {
        FontManager.shared.font(size: fontSize, postScriptName: settings.fontPostScriptName)
    }

    var titleFont: UIFont {
        FontManager.shared.font(size: 28, postScriptName: settings.titleFontPostScriptName ?? settings.fontPostScriptName)
    }

    var codeFont: UIFont {
        FontManager.shared.font(size: fontSize, postScriptName: settings.codeFontPostScriptName ?? settings.fontPostScriptName)
    }

    func selectBodyFont(_ ps: String?) { settings.fontPostScriptName = ps; saveSettings() }
    func selectTitleFont(_ ps: String?) { settings.titleFontPostScriptName = ps; saveSettings() }
    func selectCodeFont(_ ps: String?) { settings.codeFontPostScriptName = ps; saveSettings() }

    func setFontSize(_ size: Double) {
        settings.fontSize = min(34, max(12, size))
        saveSettings()
    }

    func setLineHeight(_ value: Double) { settings.lineHeight = min(2.5, max(1.0, value)); saveSettings() }
    func setLineWidthEm(_ value: Double) { settings.lineWidthEm = min(80, max(20, value)); saveSettings() }
    func setParagraphSpacingEm(_ value: Double) { settings.paragraphSpacingEm = min(2, max(0, value)); saveSettings() }
    func setParagraphIndentEm(_ value: Double) { settings.paragraphIndentEm = min(5, max(0, value)); saveSettings() }

    func resetSettings() {
        settings = .default
        saveSettings()
    }

    // MARK: - Fonts storage

    func importFont(from url: URL) {
        do {
            _ = try FontManager.shared.importFont(from: url)
            installedFonts = FontManager.shared.installed
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func removeFont(_ font: FontManager.InstalledFont) {
        FontManager.shared.removeFont(font)
        installedFonts = FontManager.shared.installed
        if settings.fontPostScriptName == font.postScriptName { settings.fontPostScriptName = nil }
        if settings.titleFontPostScriptName == font.postScriptName { settings.titleFontPostScriptName = nil }
        if settings.codeFontPostScriptName == font.postScriptName { settings.codeFontPostScriptName = nil }
        saveSettings()
    }

    // MARK: - Persistence

    private func persistLater() {
        saveWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.saveNotes() }
        saveWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
    }

    private func saveNotes() {
        notes.sort { $0.updatedAt > $1.updatedAt }
        Self.write(notes, notesURL)
    }

    private func saveSettings() {
        Self.write(settings, settingsURL)
    }

    private static func derivedTitle(from body: String) -> String {
        let first = body.components(separatedBy: .newlines).first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return String(first.prefix(30))
    }

    private static func load<T: Codable>(_ url: URL, default fallback: T) -> T {
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONDecoder().decode(T.self, from: data) else { return fallback }
        return obj
    }

    private static func write<T: Encodable>(_ value: T, _ url: URL) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        try? data.write(to: url)
    }
}

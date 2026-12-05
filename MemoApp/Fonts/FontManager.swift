import Foundation
import CoreText
import UIKit

/// 本地字体管理：字体文件保存在 App 沙盒 Documents/AppFonts 下，
/// 每次启动重新注册到当前进程，选中的字体名由 Store 持久化。
final class FontManager {
    static let shared = FontManager()

    struct InstalledFont: Codable, Identifiable, Equatable {
        var fileName: String
        var displayName: String
        var postScriptName: String
        var id: String { postScriptName }
    }

    let fontsDir: URL
    private(set) var installed: [InstalledFont] = []

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fontsDir = docs.appendingPathComponent("AppFonts", isDirectory: true)
        try? FileManager.default.createDirectory(at: fontsDir, withIntermediateDirectories: true)
        registerAll()
    }

    /// 扫描字体目录并注册全部字体（每次启动调用一次）
    func registerAll() {
        installed.removeAll()
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(at: fontsDir, includingPropertiesForKeys: nil) else { return }
        for url in urls where ["ttf", "otf", "ttc"].contains(url.pathExtension.lowercased()) {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            if let info = fontInfo(of: url) {
                installed.append(info)
            }
        }
    }

    /// 导入一个字体文件，复制进沙盒目录并注册
    @discardableResult
    func importFont(from url: URL) throws -> InstalledFont {
        let secure = url.startAccessingSecurityScopedResource()
        defer { if secure { url.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: url)
        let ext = url.pathExtension.lowercased().isEmpty ? "ttf" : url.pathExtension.lowercased()
        let dest = fontsDir.appendingPathComponent("\(UUID().uuidString).\(ext)")
        try data.write(to: dest)

        CTFontManagerRegisterFontsForURL(dest as CFURL, .process, nil)
        guard let info = fontInfo(of: dest) else {
            try? FileManager.default.removeItem(at: dest)
            throw FontError.invalidFont
        }
        installed.removeAll { $0.postScriptName == info.postScriptName }
        installed.append(info)
        return info
    }

    func removeFont(_ font: InstalledFont) {
        let url = fontsDir.appendingPathComponent(font.fileName)
        try? FileManager.default.removeItem(at: url)
        installed.removeAll { $0.postScriptName == font.postScriptName }
    }

    func font(size: CGFloat, postScriptName: String?) -> UIFont {
        guard let ps = postScriptName,
              let font = UIFont(name: ps, size: size) else {
            return UIFont.systemFont(ofSize: size)
        }
        return font
    }

    private func fontInfo(of url: URL) -> InstalledFont? {
        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as NSArray?,
              let first = descriptors.firstObject as? CTFontDescriptor else { return nil }
        let ps = CTFontDescriptorCopyAttribute(first, kCTFontNameAttribute) as? String
        let family = CTFontDescriptorCopyAttribute(first, kCTFontFamilyNameAttribute) as? String
        guard let postScriptName = ps else { return nil }
        return InstalledFont(
            fileName: url.lastPathComponent,
            displayName: family ?? postScriptName,
            postScriptName: postScriptName
        )
    }
}

enum FontError: Error, LocalizedError {
    case invalidFont
    var errorDescription: String? { "无法识别的字体文件，请选择 TTF / OTF / TTC 字体" }
}

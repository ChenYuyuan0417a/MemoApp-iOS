import SwiftUI

struct FontsSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var showPicker = false
    @State private var activeKey: FontKey?

    enum FontKey: String, Identifiable {
        case body, title, code
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("字体") {
                    fontRow(label: "文本字体", key: .body)
                    fontRow(label: "标题字体", key: .title)
                    fontRow(label: "代码字体", key: .code)
                }

                Section("字体大小") {
                    HStack {
                        Slider(value: fontSize, in: 12...34, step: 1)
                            .tint(.red)
                        Text("\(Int(store.settings.fontSize)) pt")
                            .foregroundColor(.secondary)
                            .frame(width: 64, alignment: .trailing)
                    }
                }

                Section {
                    MetricRow(label: "行高", value: store.settings.lineHeight, unit: "em", step: 0.1, range: 1.0...2.5, onSet: store.setLineHeight)
                    MetricRow(label: "行宽", value: store.settings.lineWidthEm, unit: "em", step: 2, range: 20...80, onSet: store.setLineWidthEm)
                    MetricRow(label: "段落间距", value: store.settings.paragraphSpacingEm, unit: "em", step: 0.1, range: 0...2, onSet: store.setParagraphSpacingEm)
                    MetricRow(label: "段落缩进", value: store.settings.paragraphIndentEm, unit: "em", step: 0.5, range: 0...5, onSet: store.setParagraphIndentEm)
                } footer: {
                    Text("行高、段落间距和段落缩进都基于字体大小。")
                }

                Section {
                    Button {
                        store.resetSettings()
                    } label: {
                        HStack {
                            Spacer()
                            Text("恢复默认值")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }

                Section {
                    Button {
                        showPicker = true
                    } label: {
                        Label("导入本地字体（TTF / OTF / TTC）", systemImage: "plus")
                    }
                } footer: {
                    Text("字体文件保存在本应用沙盒内，退出或重启 App 后仍然生效；当前选中的字体也会被记住。")
                }

                Section("预览") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("北极熊")
                            .font(Font(store.titleFont))
                        Text("北极熊，又称白熊或冰熊，是位于北极地区的一种大型肉食性哺乳动物，是现存陆地体型最大的食肉动物之一。")
                            .font(Font(store.editorFont))
                            .foregroundColor(.ink)
                    }
                    .padding(.vertical, 6)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("格式")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.gray)
                    }
                }
            }
            .sheet(item: $activeKey) { key in
                FontPicker(key: key)
                    .environmentObject(store)
            }
            .sheet(isPresented: $showPicker) {
                FontDocumentPicker { url in
                    store.importFont(from: url)
                }
            }
        }
    }

    private var fontSize: Binding<Double> {
        Binding(get: { store.settings.fontSize }, set: { store.setFontSize($0) })
    }

    private func fontRow(label: String, key: FontKey) -> some View {
        Button {
            activeKey = key
        } label: {
            HStack {
                Text(label)
                Spacer()
                Text(fontName(selectedPS(key)))
                    .foregroundColor(.secondary)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private func selectedPS(_ key: FontKey) -> String? {
        switch key {
        case .body: store.settings.fontPostScriptName
        case .title: store.settings.titleFontPostScriptName
        case .code: store.settings.codeFontPostScriptName
        }
    }

    private func fontName(_ ps: String?) -> String {
        guard let ps else { return "系统默认" }
        return store.installedFonts.first { $0.postScriptName == ps }?.displayName ?? ps
    }
}

private struct MetricRow: View {
    let label: String
    let value: Double
    let unit: String
    let step: Double
    let range: ClosedRange<Double>
    let onSet: (Double) -> Void

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text("\(Self.fmt(value)) \(unit)")
                .foregroundColor(.secondary)
            HStack(spacing: 10) {
                stepperButton(-1)
                Divider().frame(height: 20)
                stepperButton(1)
            }
            .padding(6)
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(10)
        }
    }

    private func stepperButton(_ dir: Int) -> some View {
        Image(systemName: dir > 0 ? "plus" : "minus")
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.primary)
            .padding(10)
            .contentShape(Rectangle())
            .onTapGesture {
                let next = min(range.upperBound, max(range.lowerBound, value + step * Double(dir)))
                onSet(next)
            }
    }

    private static func fmt(_ v: Double) -> String {
        String(format: "%.1f", v).replacingOccurrences(of: ".0", with: "")
    }
}

private struct FontPicker: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let key: FontsSheet.FontKey

    var body: some View {
        NavigationStack {
            List {
                Button {
                    pick(nil)
                } label: {
                    HStack {
                        Text("系统默认")
                        Spacer()
                        if selected == nil { checkmark }
                    }
                }
                ForEach(store.installedFonts) { font in
                    Button {
                        pick(font.postScriptName)
                    } label: {
                        HStack {
                            Text(font.displayName)
                            Spacer()
                            if selected == font.postScriptName { checkmark }
                        }
                    }
                }
            }
            .navigationTitle("选择字体")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private var selected: String? {
        switch key {
        case .body: store.settings.fontPostScriptName
        case .title: store.settings.titleFontPostScriptName
        case .code: store.settings.codeFontPostScriptName
        }
    }

    private var checkmark: some View {
        Image(systemName: "checkmark")
            .foregroundColor(.red)
            .font(.system(size: 14, weight: .medium))
    }

    private func pick(_ ps: String?) {
        switch key {
        case .body: store.selectBodyFont(ps)
        case .title: store.selectTitleFont(ps)
        case .code: store.selectCodeFont(ps)
        }
        dismiss()
    }
}

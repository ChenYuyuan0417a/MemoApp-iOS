import SwiftUI

struct FontsSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var showPicker = false

    var body: some View {
        NavigationStack {
            List {
                Section("字号") {
                    HStack {
                        Button { store.changeFontSize(delta: -1) } label: {
                            Image(systemName: "textformat.size.smaller")
                        }
                        Text("\(Int(store.settings.fontSize)) pt")
                            .frame(width: 64)
                            .foregroundColor(.secondary)
                        Button { store.changeFontSize(delta: 1) } label: {
                            Image(systemName: "textformat.size.larger")
                        }
                        Slider(value: fontSize, in: 12...34, step: 1)
                    }
                }

                Section("选择字体") {
                    fontRow(name: "系统默认", selected: store.settings.fontPostScriptName == nil) {
                        store.selectFont(nil)
                    }
                    ForEach(store.installedFonts) { font in
                        fontRow(name: font.displayName, selected: store.settings.fontPostScriptName == font.postScriptName) {
                            store.selectFont(font.postScriptName)
                        }
                    }
                }

                if !store.installedFonts.isEmpty {
                    Section("已导入字体") {
                        ForEach(store.installedFonts) { font in
                            HStack {
                                Text(font.displayName)
                                Spacer()
                                Button(role: .destructive) {
                                    store.removeFont(font)
                                } label: {
                                    Image(systemName: "trash")
                                }
                            }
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
            }
            .navigationTitle("格式")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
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

    private func fontRow(name: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(name).foregroundColor(.primary)
                Spacer()
                if selected {
                    Image(systemName: "checkmark").foregroundColor(.accentColor)
                }
            }
        }
    }
}

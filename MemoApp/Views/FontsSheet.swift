import SwiftUI

struct FontsSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var showPicker = false

    var body: some View {
        NavigationStack {
            List {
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
            .navigationTitle("字体设置")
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

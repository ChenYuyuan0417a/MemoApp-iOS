import SwiftUI

struct NoteEditorView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let noteID: UUID
    @State private var showFonts = false
    @State private var showInfo = false
    @State private var showShare = false
    @State private var showExport = false

    private var note: Note? { store.note(id: noteID) }

    var body: some View {
        ZStack {
            Color.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 20) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Button {
                        showInfo = true
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Menu {
                        Button { showFonts = true } label: { Label("格式", systemImage: "textformat") }
                        Button { showShare = true } label: { Label("复制全文", systemImage: "doc.on.doc") }
                        Button { showExport = true } label: { Label("导出…", systemImage: "square.and.arrow.up") }
                        Divider()
                        Button(role: .destructive) {
                            store.deleteNote(noteID)
                            dismiss()
                        } label: {
                            Label("移到废纸篓", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        TextField("标题", text: titleBinding)
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(.ink)
                            .padding(.horizontal, 16)
                            .padding(.top, 18)
                            .padding(.bottom, 8)

                        EditorTextView(
                            text: bodyBinding,
                            font: store.editorFont,
                            onEditingChanged: {}
                        )
                        .padding(.horizontal, 16)
                        .frame(minHeight: 320)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showFonts) {
            FontsSheet().environmentObject(store)
        }
        .sheet(isPresented: $showInfo) {
            InfoSheet(note: note)
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [shareText])
        }
        .sheet(isPresented: $showExport) {
            ShareSheet(items: exportItems)
        }
    }

    private var titleBinding: Binding<String> {
        Binding(get: { note?.title ?? "" }, set: { store.setTitle(noteID, $0) })
    }

    private var bodyBinding: Binding<String> {
        Binding(get: { note?.body ?? "" }, set: { store.setBody(noteID, $0) })
    }

    private var shareText: String {
        guard let note else { return "" }
        return note.title + "\n\n" + note.body
    }

    private var exportItems: [Any] {
        guard let note else { return [] }
        let fileName = note.title.isEmpty ? "笔记" : note.title
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("\(fileName).txt")
        try? shareText.data(using: .utf8)?.write(to: tmp)
        return [tmp as Any]
    }
}

private struct InfoSheet: View {
    let note: Note?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                LabeledContent("字数", value: "\(note?.body.count ?? 0)")
                LabeledContent("标题字数", value: "\(note?.title.count ?? 0)")
                LabeledContent("创建时间", value: note?.createdAt.formatted() ?? "")
                LabeledContent("更新时间", value: note?.updatedAt.formatted() ?? "")
            }
            .navigationTitle("笔记信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

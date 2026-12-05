import SwiftUI
import UIKit

struct NoteEditorView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let noteID: UUID
    @State private var showFonts = false
    @State private var showInfo = false
    @State private var showShare = false
    @State private var showExport = false
    @State private var showCopyAs = false
    @State private var showMenu = false

    private var note: Note? { store.note(id: noteID) }

    var body: some View {
        ZStack {
            Color.paper.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                topBar

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        TextField("标题", text: titleBinding)
                            .font(Font(store.titleFont))
                            .foregroundColor(.ink)
                            .padding(.horizontal, 28)
                            .padding(.top, 20)
                            .padding(.bottom, 12)

                        EditorTextView(
                            text: bodyBinding,
                            font: store.editorFont,
                            onEditingChanged: {}
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 28)
                    }
                }
            }

            if showMenu {
                Color.black.opacity(0.01)
                    .ignoresSafeArea()
                    .onTapGesture { showMenu = false }

                VStack {
                    HStack {
                        Spacer()
                        menuCard
                            .padding(.trailing, 18)
                            .padding(.top, 64)
                    }
                    Spacer()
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
        .sheet(isPresented: $showCopyAs) {
            copyAsSheet
        }
    }

    private var topBar: some View {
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
            Button {
                showMenu.toggle()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
    }

    private var menuCard: some View {
        VStack(spacing: 0) {
            row(label: "格式", systemImage: "textformat") {
                showFonts = true
                showMenu = false
            }
            hairline
            row(label: "共享", systemImage: "square.and.arrow.up") {
                showShare = true
                showMenu = false
            }
            hairline
            row(label: "导出…", systemImage: "doc") {
                showExport = true
                showMenu = false
            }
            hairline
            row(label: "复制为…", systemImage: "doc.on.doc") {
                showCopyAs = true
                showMenu = false
            }
            hairline
            row(label: "复制链接", systemImage: "link") {
                copyNoteLink()
                showMenu = false
            }
            hairline
            row(label: "更多…", systemImage: "ellipsis") {
                showInfo = true
                showMenu = false
            }
            hairline
            row(label: "移到废纸篓", systemImage: "trash", destructive: true) {
                store.deleteNote(noteID)
                dismiss()
            }
        }
        .background(Color.card)
        .cornerRadius(22)
        .shadow(color: Color.black.opacity(0.14), radius: 20, x: 0, y: 6)
        .frame(width: 276)
        .padding(.vertical, 6)
    }

    private var hairline: some View {
        Rectangle()
            .fill(Color.hairline)
            .frame(height: 0.5)
            .padding(.leading, 20)
    }

    private func row(label: String, systemImage: String, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.system(size: 17))
                    .foregroundColor(destructive ? Color.red : Color.primary)
                Spacer()
                Image(systemName: systemImage)
                    .font(.system(size: 18))
                    .foregroundColor(destructive ? Color.red : Color.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
        }
        .buttonStyle(.plain)
    }

    private var copyAsSheet: some View {
        NavigationStack {
            List {
                Button {
                    UIPasteboard.general.string = shareText
                    showCopyAs = false
                } label: {
                    Label("复制为纯文本", systemImage: "text.alignleft")
                }
                Button {
                    UIPasteboard.general.string = markdownText
                    showCopyAs = false
                } label: {
                    Label("复制为 Markdown", systemImage: "text.alignleft")
                }
            }
            .navigationTitle("复制为…")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { showCopyAs = false }
                }
            }
        }
    }

    private func copyNoteLink() {
        UIPasteboard.general.string = "memoapp://note/\(noteID.uuidString)"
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

    private var markdownText: String {
        guard let note else { return "" }
        let heading = note.title.isEmpty ? "" : "# \(note.title)\n\n"
        return heading + note.body
    }

    private var exportItems: [Any] {
        let title = note?.title ?? ""
        let fileName = title.isEmpty ? "笔记" : title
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

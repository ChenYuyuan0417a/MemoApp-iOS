import SwiftUI

struct NoteEditorView: View {
    @EnvironmentObject var store: Store
    let noteID: UUID
    @State private var showFonts = false

    private var note: Note? { store.note(id: noteID) }

    var body: some View {
        Group {
            if let note {
                VStack(alignment: .leading, spacing: 0) {
                    TextField("标题", text: Binding(
                        get: { note.title },
                        set: { store.setTitle(noteID, $0) }
                    ))
                    .font(.title2.weight(.bold))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    EditorTextView(
                        text: Binding(get: { note.body }, set: { store.setBody(noteID, $0) }),
                        font: store.editorFont,
                        onEditingChanged: {}
                    )
                    .padding(.horizontal, 16)

                    HStack {
                        Text("\(note.body.count) 字")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("两端对齐")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                }
            } else {
                Text("笔记已被删除")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("编辑")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                Button { store.changeFontSize(delta: -1) } label: {
                    Image(systemName: "textformat.size.smaller")
                }
                Button { store.changeFontSize(delta: 1) } label: {
                    Image(systemName: "textformat.size.larger")
                }
                Spacer()
                Button { showFonts = true } label: {
                    Label("字体", systemImage: "textformat")
                }
            }
        }
        .sheet(isPresented: $showFonts) {
            FontsSheet()
                .environmentObject(store)
        }
    }
}

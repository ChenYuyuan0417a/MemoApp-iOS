import SwiftUI

struct NoteListView: View {
    @EnvironmentObject var store: Store
    @State private var keyword = ""

    private var filtered: [Note] {
        guard !keyword.trimmingCharacters(in: .whitespaces).isEmpty else { return store.notes }
        return store.notes.filter {
            $0.title.localizedCaseInsensitiveContains(keyword) ||
            $0.body.localizedCaseInsensitiveContains(keyword)
        }
    }

    var body: some View {
        List {
            ForEach(filtered) { note in
                NavigationLink(value: note.id) {
                    NoteRow(note: note)
                }
            }
            .onDelete { offsets in
                offsets.forEach { store.deleteNote(filtered[$0].id) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.paper)
        .searchable(text: $keyword, prompt: "搜索笔记")
        .navigationTitle("墨记")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.addNote()
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                .accessibilityLabel("新建笔记")
            }
        }
        .navigationDestination(for: UUID.self) { id in
            NoteEditorView(noteID: id)
        }
        .overlay {
            if store.notes.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "note.text")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("还没有笔记\n点击右上角新建一篇")
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
    }
}

private struct NoteRow: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(note.title.isEmpty ? "无标题" : note.title)
                .font(.headline)
                .foregroundColor(.ink)
                .lineLimit(1)
            if !note.body.isEmpty {
                Text(note.body)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            Text(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
    }
}

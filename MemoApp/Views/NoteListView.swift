import SwiftUI

struct NoteListView: View {
    @EnvironmentObject var store: Store
    @Binding var path: [UUID]
    @State private var keyword = ""
    @State private var showSearch = false
    @State private var showFormat = false

    private var filtered: [Note] {
        guard !keyword.trimmingCharacters(in: .whitespaces).isEmpty else { return store.notes }
        return store.notes.filter {
            $0.title.localizedCaseInsensitiveContains(keyword) ||
            $0.body.localizedCaseInsensitiveContains(keyword)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            if showSearch {
                TextField("搜索笔记", text: $keyword)
                    .padding(10)
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 10)
            }

            List {
                ForEach(filtered) { note in
                    NavigationLink(value: note.id) {
                        NoteRow(note: note)
                    }
                    .listRowSeparator(.visible)
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                }
                .onDelete { offsets in
                    offsets.forEach { store.deleteNote(filtered[$0].id) }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationDestination(for: UUID.self) { id in
                NoteEditorView(noteID: id)
            }
            .overlay(alignment: .bottomTrailing) {
                Button {
                    let note = store.addNote()
                    path.append(note.id)
                } label: {
                    Image(systemName: "pencil")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.red)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)
                }
                .padding(24)
            }
            .overlay {
                if store.notes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "note.text")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("还没有笔记\n点击右下角新建一篇")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showFormat) {
            FontsSheet().environmentObject(store)
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                showFormat = true
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.title2)
                    .foregroundColor(.gray)
            }

            Spacer()

            Button {
            } label: {
                HStack(spacing: 4) {
                    Text("笔记")
                        .font(.title3)
                        .foregroundColor(.primary)
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            Button {
                showSearch.toggle()
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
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

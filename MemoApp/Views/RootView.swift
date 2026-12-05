import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: Store
    @State private var path: [UUID] = []

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )
    }

    var body: some View {
        NavigationStack(path: $path) {
            NoteListView(path: $path)
        }
        .alert("提示", isPresented: errorBinding) {
            Button("好", role: .cancel) {}
        } message: {
            Text(store.errorMessage ?? "")
        }
    }
}

import SwiftUI

@main
struct MemoAppApp: App {
    @StateObject private var store = Store()

    init() {
        // 启动时先把沙盒里已保存的字体重新注册进当前进程
        _ = FontManager.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}

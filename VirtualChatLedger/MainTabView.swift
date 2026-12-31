import SwiftUI
import SwiftData

struct MainTabView: View {
    var body: some View {
        TabView {
            ConversationsView().tabItem { Label("聊天", systemImage: "message.fill") }
            FriendsView().tabItem { Label("好友", systemImage: "person.2.fill") }
            RequestsView().tabItem { Label("验证消息", systemImage: "person.badge.plus") }
            BillsView().tabItem { Label("账单", systemImage: "chart.bar.xaxis") }
            SettingsView().tabItem { Label("管理", systemImage: "slider.horizontal.3") }
        }.tint(Color(red: 0.12, green: 0.68, blue: 0.34))
    }
}

struct DemoNotice: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "theatermasks.fill")
            Text("娱乐模拟数据 · 非真实账号、聊天或交易")
        }.font(.caption2.weight(.semibold)).foregroundStyle(.orange)
            .padding(.vertical, 5).padding(.horizontal, 9)
            .background(.orange.opacity(0.10), in: Capsule())
    }
}

enum DemoStyle {
    static let green = Color(red: 0.16, green: 0.72, blue: 0.34)
    static let canvas = Color(uiColor: .systemGroupedBackground)
}

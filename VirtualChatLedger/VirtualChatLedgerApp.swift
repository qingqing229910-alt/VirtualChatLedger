import SwiftUI
import SwiftData

@main
struct VirtualChatLedgerApp: App {
    var body: some Scene {
        WindowGroup { MainTabView() }
            .modelContainer(for: [DemoContact.self, DemoMessage.self, FriendRequest.self, DemoBill.self])
    }
}

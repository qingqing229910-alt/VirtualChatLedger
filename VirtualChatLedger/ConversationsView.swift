import SwiftUI
import SwiftData

struct ConversationsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DemoMessage.sentAt, order: .reverse) private var allMessages: [DemoMessage]
    @Query(sort: \DemoContact.createdAt, order: .reverse) private var contacts: [DemoContact]
    @State private var platform = "微信"
    @State private var showNew = false
    @State private var search = ""

    private var visibleContacts: [DemoContact] {
        contacts.filter { $0.platform == platform && (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)) }
    }
    var body: some View {
        NavigationStack {
            VStack(spacing: 7) {
                DemoNotice().padding(.top, 5)
                Picker("平台", selection: $platform) {
                    Text("微信风格").tag("微信"); Text("支付宝风格").tag("支付宝")
                }.pickerStyle(.segmented).padding(.horizontal)
                List {
                    ForEach(visibleContacts) { contact in
                        NavigationLink {
                            ChatRoomView(contact: contact)
                        } label: {
                            HStack(spacing: 12) {
                                AvatarView(symbol: contact.avatar, size: 48)
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text(contact.title).font(.headline)
                                        Spacer()
                                        if let last = allMessages.filter({ $0.contactID == contact.persistentModelID.hashValueAsUUID }).max(by: {$0.sentAt < $1.sentAt}) {
                                            Text(last.sentAt, format: .dateTime.hour().minute()).font(.caption2).foregroundStyle(.secondary)
                                        }
                                    }
                                    let last = allMessages.filter { $0.contactName == contact.displayName && $0.platform == platform }.max(by: {$0.sentAt < $1.sentAt})
                                    Text(last?.bodyText ?? "开始一段模拟聊天").font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                                }
                            }.padding(.vertical, 3)
                        }
                        .swipeActions {
                            Button(role: .destructive) { context.delete(contact) } label: { Label("删除", systemImage: "trash") }
                        }
                    }
                }.listStyle(.plain).searchable(text: $search, prompt: "搜索联系人")
            }
            .background(DemoStyle.canvas)
            .navigationTitle(platform == "微信" ? "微信风格聊天" : "支付宝风格聊天")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNew = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showNew) { NewContactView(platform: platform) }
        }
    }
}

struct AvatarView: View {
    let symbol: String
    var size: CGFloat = 42
    var body: some View {
        Image(systemName: symbol).resizable().scaledToFit()
            .foregroundStyle(.white).padding(size * 0.19)
            .frame(width: size, height: size)
            .background(LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: size * 0.2))
    }
}

struct NewContactView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let platform: String
    @State private var name = ""
    @State private var remark = ""
    @State private var avatar = "person.crop.circle.fill"
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                TextField("好友昵称", text: $name)
                TextField("备注名称（可选）", text: $remark)
                Picker("头像样式", selection: $avatar) {
                    ForEach(["person.crop.circle.fill","person.fill","face.smiling.fill","cat.fill","dog.fill","gamecontroller.fill","leaf.fill","star.fill"], id: \.self) {
                        Label($0.replacingOccurrences(of: ".fill", with: ""), systemImage: $0).tag($0)
                    }
                }
            }.navigationTitle("添加模拟好友")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("保存") {
                            context.insert(DemoContact(displayName: name, remark: remark, avatar: avatar, platform: platform))
                            dismiss()
                        }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
        }
    }
}

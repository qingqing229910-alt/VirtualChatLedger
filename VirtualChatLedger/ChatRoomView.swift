import SwiftUI
import SwiftData

struct ChatRoomView: View {
    @Environment(\.modelContext) private var context
    @Bindable var contact: DemoContact
    @Query(sort: \DemoMessage.sentAt) private var allMessages: [DemoMessage]
    @State private var draft = ""
    @State private var showEditContact = false
    @State private var showSpecial = false

    private var messages: [DemoMessage] {
        allMessages.filter { $0.contactName == contact.displayName && $0.platform == contact.platform }
    }
    var body: some View {
        VStack(spacing: 0) {
            DemoNotice().padding(.vertical, 5)
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 13) {
                        ForEach(messages) { message in
                            ChatBubble(message: message)
                                .id(message.persistentModelID)
                                .contextMenu {
                                    Button("编辑消息", systemImage: "pencil") { editingMessage = message }
                                    Button("删除消息", systemImage: "trash", role: .destructive) { context.delete(message) }
                                }
                        }
                    }.padding(.horizontal, 12).padding(.vertical, 15)
                }
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .onChange(of: messages.count) { _, _ in
                    if let last = messages.last { proxy.scrollTo(last.persistentModelID, anchor: .bottom) }
                }
            }
            HStack(spacing: 9) {
                Button { showSpecial = true } label: { Image(systemName: "plus.circle").font(.title2) }
                TextField("输入模拟消息…", text: $draft, axis: .vertical).lineLimit(1...4)
                    .padding(9).background(.white, in: RoundedRectangle(cornerRadius: 8))
                Button("发送") { send() }.fontWeight(.semibold).disabled(draft.isEmpty)
            }.padding(10).background(Color(uiColor: .systemGroupedBackground))
        }
        .navigationTitle(contact.title).navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showEditContact = true } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $showEditContact) { EditContactView(contact: contact) }
        .sheet(isPresented: $showSpecial) { SpecialMessageView(contact: contact) }
        .sheet(item: $editingMessage) { MessageEditSheet(message: $0) }
    }
    @State private var editingMessage: DemoMessage?
    private func send() {
        context.insert(DemoMessage(contactID: UUID(), contactName: contact.displayName, platform: contact.platform, bodyText: draft, fromMe: true))
        draft = ""
    }
}

struct ChatBubble: View {
    let message: DemoMessage
    var body: some View {
        VStack(spacing: 4) {
            Text(message.sentAt, format: .dateTime.year().month().day().hour().minute())
                .font(.caption2).foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 8) {
                if message.fromMe { Spacer(minLength: 45) }
                if !message.fromMe { AvatarView(symbol: "person.crop.circle.fill", size: 34) }
                VStack(alignment: .leading, spacing: 4) {
                    if message.kind != "文字" {
                        Text(message.kind.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                    }
                    Text(message.bodyText).font(.body).foregroundStyle(.primary)
                }
                .padding(11)
                .background(message.fromMe ? DemoStyle.green.opacity(0.22) : .white,
                            in: RoundedRectangle(cornerRadius: 10))
                if message.fromMe { AvatarView(symbol: "person.fill", size: 34) }
                if !message.fromMe { Spacer(minLength: 45) }
            }
        }
    }
}

struct EditContactView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var contact: DemoContact
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                TextField("昵称", text: $contact.displayName)
                TextField("好友备注", text: $contact.remark)
                Picker("头像", selection: $contact.avatar) {
                    ForEach(["person.crop.circle.fill","person.fill","face.smiling.fill","cat.fill","dog.fill","gamecontroller.fill","leaf.fill","star.fill"], id: \.self) {
                        Image(systemName: $0).tag($0)
                    }
                }
                Toggle("置顶联系人", isOn: $contact.isPinned)
            }.navigationTitle("好友资料").toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } }
            }
        }
    }
}

struct MessageEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var message: DemoMessage
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                TextField("消息内容", text: $message.bodyText, axis: .vertical)
                Picker("类型", selection: $message.kind) {
                    ForEach(["文字","图片描述","虚拟转账演示","虚拟收款演示"], id: \.self) { Text($0) }
                }
                DatePicker("显示时间", selection: $message.sentAt)
                Toggle("显示为自己发送", isOn: $message.fromMe)
            }.navigationTitle("编辑消息").toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("保存") { dismiss() } }
            }
        }
    }
}

struct SpecialMessageView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let contact: DemoContact
    @State private var amount = "88.00"
    @State private var kind = "虚拟转账演示"
    @State private var note = "娱乐演示"
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                Picker("卡片类型", selection: $kind) {
                    Text("虚拟转账演示").tag("虚拟转账演示")
                    Text("虚拟收款演示").tag("虚拟收款演示")
                }
                TextField("虚拟金额", text: $amount).keyboardType(.decimalPad)
                TextField("备注", text: $note)
                Text("仅生成普通聊天中的模拟卡片文字，不创建真实付款凭证。")
                    .font(.footnote).foregroundStyle(.secondary)
            }.navigationTitle("添加模拟卡片").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("添加") {
                        let value = Double(amount) ?? 0
                        let text = "\(note) · NT$ \(value.formatted(.number.precision(.fractionLength(2)))) · 模拟状态"
                        context.insert(DemoMessage(contactID: UUID(), contactName: contact.displayName,
                                                   platform: contact.platform, bodyText: text, fromMe: true, kind: kind))
                        dismiss()
                    }
                }
            }
        }
    }
}

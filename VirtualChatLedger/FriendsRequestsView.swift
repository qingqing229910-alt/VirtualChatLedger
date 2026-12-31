import SwiftUI
import SwiftData

struct FriendsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DemoContact.createdAt, order: .reverse) private var contacts: [DemoContact]
    @State private var platform = "微信"
    @State private var showAdd = false
    var body: some View {
        NavigationStack {
            VStack {
                DemoNotice().padding(.top, 5)
                Picker("平台", selection: $platform) {
                    Text("微信风格").tag("微信"); Text("支付宝风格").tag("支付宝")
                }.pickerStyle(.segmented).padding(.horizontal)
                List {
                    ForEach(contacts.filter { $0.platform == platform }) { c in
                        NavigationLink {
                            EditContactView(contact: c)
                        } label: {
                            HStack {
                                AvatarView(symbol: c.avatar)
                                VStack(alignment: .leading) {
                                    Text(c.title).font(.headline)
                                    Text("昵称：\(c.displayName)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if c.isPinned { Image(systemName: "pin.fill").foregroundStyle(.orange) }
                            }
                        }
                    }.onDelete { offsets in
                        let list = contacts.filter { $0.platform == platform }
                        offsets.forEach { context.delete(list[$0]) }
                    }
                }.listStyle(.plain)
            }.navigationTitle("好友管理")
                .toolbar { ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }}
                .sheet(isPresented: $showAdd) { NewContactView(platform: platform) }
        }
    }
}

struct RequestsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \FriendRequest.createdAt, order: .reverse) private var requests: [FriendRequest]
    @State private var platform = "微信"
    @State private var showAdd = false
    var body: some View {
        NavigationStack {
            VStack {
                DemoNotice().padding(.top, 5)
                Picker("平台", selection: $platform) {
                    Text("微信风格").tag("微信"); Text("支付宝风格").tag("支付宝")
                }.pickerStyle(.segmented).padding(.horizontal)
                List {
                    ForEach(requests.filter { $0.platform == platform }) { request in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                AvatarView(symbol: "person.crop.circle.badge.questionmark", size: 43)
                                VStack(alignment: .leading) {
                                    Text(request.requesterName).font(.headline)
                                    Text(request.note).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(request.isExpired ? "已过期" : request.status)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(request.isExpired ? .red : .orange)
                            }
                            HStack {
                                Text("申请：\(request.createdAt.formatted(date: .numeric, time: .shortened))")
                                Spacer()
                                Text("截止：\(request.expiresAt.formatted(date: .numeric, time: .omitted))")
                            }.font(.caption2).foregroundStyle(.secondary)
                            if request.status == "待处理" && !request.isExpired {
                                HStack {
                                    Button("通过") {
                                        request.status = "已通过"
                                        context.insert(DemoContact(displayName: request.requesterName, platform: request.platform))
                                    }.buttonStyle(.borderedProminent).tint(.green)
                                    Button("拒绝", role: .destructive) { request.status = "已拒绝" }.buttonStyle(.bordered)
                                }
                            }
                        }.padding(.vertical, 5)
                    }.onDelete { offsets in
                        let list = requests.filter { $0.platform == platform }
                        offsets.forEach { context.delete(list[$0]) }
                    }
                }.listStyle(.plain)
            }.navigationTitle("好友验证消息")
                .toolbar { ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }}
                .sheet(isPresented: $showAdd) { AddRequestView(platform: platform) }
        }
    }
}

struct AddRequestView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let platform: String
    @State private var name = ""
    @State private var note = "我是…"
    @State private var created = Date.now
    @State private var expiryDays = 7
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                TextField("申请人昵称", text: $name)
                TextField("验证消息", text: $note)
                DatePicker("申请时间", selection: $created)
                Picker("有效期", selection: $expiryDays) {
                    Text("1 天").tag(1); Text("3 天").tag(3); Text("7 天").tag(7)
                    Text("30 天").tag(30); Text("立即过期").tag(0)
                }
            }.navigationTitle("新增好友申请").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let expiry = Calendar.current.date(byAdding: .day, value: expiryDays, to: created) ?? created
                        context.insert(FriendRequest(requesterName: name, platform: platform, note: note,
                                                     createdAt: created, expiresAt: expiry))
                        dismiss()
                    }.disabled(name.isEmpty)
                }
            }
        }
    }
}

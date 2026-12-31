import SwiftUI
import SwiftData

struct BillsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DemoBill.happenedAt, order: .reverse) private var bills: [DemoBill]
    @State private var year = Calendar.current.component(.year, from: .now)
    @State private var month = Calendar.current.component(.month, from: .now)
    @State private var showAdd = false
    private var filtered: [DemoBill] {
        bills.filter { Calendar.current.component(.year, from: $0.happenedAt) == year &&
            Calendar.current.component(.month, from: $0.happenedAt) == month }
    }
    private var income: Double { filtered.filter{$0.direction == "收入"}.reduce(0){$0+$1.amount} }
    private var expense: Double { filtered.filter{$0.direction == "支出"}.reduce(0){$0+$1.amount} }
    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                DemoNotice().padding(.top, 5)
                HStack {
                    Picker("年", selection: $year) { ForEach((year-5)...(year+1), id: \.self) { Text("\($0)年").tag($0) } }
                    Picker("月", selection: $month) { ForEach(1...12, id: \.self) { Text("\($0)月").tag($0) } }
                }.pickerStyle(.menu)
                HStack {
                    metric("收入", income, .green); metric("支出", expense, .red); metric("结余", income-expense, .blue)
                }.padding(.horizontal)
                List {
                    ForEach(filtered) { bill in
                        NavigationLink {
                            EditBillView(bill: bill)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(bill.title).font(.headline)
                                    Text("\(bill.platform) · \(bill.category) · \(bill.happenedAt.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption).foregroundStyle(.secondary)
                                    Text("虚构账单").font(.caption2).foregroundStyle(.orange)
                                }
                                Spacer()
                                Text("\(bill.direction == "收入" ? "+" : "−")\(bill.amount, format: .number.precision(.fractionLength(2)))")
                                    .foregroundStyle(bill.direction == "收入" ? .green : .red).fontWeight(.semibold)
                            }
                        }
                    }.onDelete { offsets in offsets.forEach { context.delete(filtered[$0]) } }
                }.listStyle(.plain)
            }.navigationTitle("账单统计")
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showAdd = true } label: { Image(systemName: "plus") } } }
                .sheet(isPresented: $showAdd) { AddBillView() }
        }
    }
    private func metric(_ title: String, _ value: Double, _ color: Color) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value, format: .number.precision(.fractionLength(2))).font(.headline).foregroundStyle(color).minimumScaleFactor(0.6)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(10).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}

struct AddBillView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var title = ""
    @State private var amount = "120"
    @State private var direction = "支出"
    @State private var platform = "支付宝"
    @State private var category = "日常"
    @State private var date = Date.now
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                TextField("项目名称", text: $title)
                TextField("金额", text: $amount).keyboardType(.decimalPad)
                Picker("收支", selection: $direction) { Text("收入").tag("收入"); Text("支出").tag("支出") }
                Picker("来源", selection: $platform) { Text("微信").tag("微信"); Text("支付宝").tag("支付宝") }
                Picker("分类", selection: $category) { ForEach(["餐饮","交通","购物","工资","转账","其他"], id: \.self) { Text($0) } }
                DatePicker("日期时间", selection: $date)
            }.navigationTitle("新增虚构账单").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let n = Double(amount), n >= 0 {
                            context.insert(DemoBill(title: title, amount: n, direction: direction, platform: platform, happenedAt: date, category: category))
                            dismiss()
                        }
                    }.disabled(title.isEmpty || Double(amount) == nil)
                }
            }
        }
    }
}
struct EditBillView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var bill: DemoBill
    var body: some View {
        Form {
            DemoNotice()
            TextField("项目", text: $bill.title)
            TextField("金额", value: $bill.amount, format: .number).keyboardType(.decimalPad)
            Picker("收支", selection: $bill.direction) { Text("收入").tag("收入"); Text("支出").tag("支出") }
            Picker("来源", selection: $bill.platform) { Text("微信").tag("微信"); Text("支付宝").tag("支付宝") }
            Picker("分类", selection: $bill.category) { ForEach(["餐饮","交通","购物","工资","转账","其他"], id: \.self) { Text($0) } }
            DatePicker("日期", selection: $bill.happenedAt)
        }.navigationTitle("编辑账单")
    }
}

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var contacts: [DemoContact]
    @Query private var messages: [DemoMessage]
    @Query private var requests: [FriendRequest]
    @Query private var bills: [DemoBill]
    @State private var confirmClear = false
    @State private var info = false
    var body: some View {
        NavigationStack {
            Form {
                DemoNotice()
                Section("数据统计") {
                    LabeledContent("好友", value: "\(contacts.count)")
                    LabeledContent("聊天消息", value: "\(messages.count)")
                    LabeledContent("好友申请", value: "\(requests.count)")
                    LabeledContent("账单", value: "\(bills.count)")
                }
                Section("快速生成") {
                    Button("生成一组好友、验证消息和聊天") { generateSample() }
                    Button("随机生成 30 条虚构账单") { generateBills() }
                }
                Section("数据管理") {
                    Button("清空全部数据", role: .destructive) { confirmClear = true }
                }
                Section("关于") {
                    Text("独立娱乐模拟工具。所有联系人、聊天、好友申请及账单均为本地虚构数据，不连接微信、支付宝或金融机构。不得将模拟内容作为真实聊天、付款或交易证明。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }.navigationTitle("管理与设置")
                .confirmationDialog("确定清空全部数据？", isPresented: $confirmClear) {
                    Button("清空", role: .destructive) {
                        contacts.forEach { context.delete($0) }; messages.forEach { context.delete($0) }
                        requests.forEach { context.delete($0) }; bills.forEach { context.delete($0) }
                    }
                }
        }
    }
    private func generateSample() {
        let names = ["林小雨","陈宇","周可可","阿杰","Mia","小林"]
        for i in 0..<6 {
            let p = i % 2 == 0 ? "微信" : "支付宝"
            let c = DemoContact(displayName: names[i], remark: i == 1 ? "同事小陈" : "", platform: p)
            context.insert(c)
            context.insert(DemoMessage(contactID: UUID(), contactName: names[i], platform: p, bodyText: ["你好呀！","周末有空吗？","收到，谢谢。","哈哈哈 😂"].randomElement()!, fromMe: false))
            context.insert(DemoMessage(contactID: UUID(), contactName: names[i], platform: p, bodyText: ["好的。","明白了！","晚点联系。"].randomElement()!, fromMe: true))
            context.insert(FriendRequest(requesterName: names[i] + "（演示）", platform: p, note: "你好，我是新朋友", createdAt: Calendar.current.date(byAdding: .day, value: -i, to: .now)!, expiresAt: Calendar.current.date(byAdding: .day, value: 7-i, to: .now)!))
        }
    }
    private func generateBills() {
        let labels = ["餐饮模拟","交通模拟","日用品模拟","薪资演示","购物模拟","退款演示"]
        for i in 0..<30 {
            let d = i % 4 == 0 ? "收入" : "支出"
            let date = Calendar.current.date(byAdding: .day, value: -Int.random(in: 0...360), to: .now) ?? .now
            context.insert(DemoBill(title: labels.randomElement()!, amount: Double(Int.random(in: 20...5000)),
                                    direction: d, platform: i % 2 == 0 ? "微信" : "支付宝", happenedAt: date))
        }
    }
}

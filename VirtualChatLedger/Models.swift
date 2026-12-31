import Foundation
import SwiftData

@Model final class DemoContact {
    var displayName: String
    var remark: String
    var avatar: String
    var platform: String
    var createdAt: Date
    var isPinned: Bool
    init(displayName: String, remark: String = "", avatar: String = "person.crop.circle.fill",
         platform: String = "微信", createdAt: Date = .now, isPinned: Bool = false) {
        self.displayName = displayName; self.remark = remark; self.avatar = avatar
        self.platform = platform; self.createdAt = createdAt; self.isPinned = isPinned
    }
    var title: String { remark.isEmpty ? displayName : remark }
}

@Model final class DemoMessage {
    var contactID: UUID
    var contactName: String
    var platform: String
    var bodyText: String
    var sentAt: Date
    var fromMe: Bool
    var kind: String
    init(contactID: UUID, contactName: String, platform: String, bodyText: String,
         sentAt: Date = .now, fromMe: Bool = false, kind: String = "文字") {
        self.contactID = contactID; self.contactName = contactName; self.platform = platform
        self.bodyText = bodyText; self.sentAt = sentAt; self.fromMe = fromMe; self.kind = kind
    }
}

@Model final class FriendRequest {
    var requesterName: String
    var platform: String
    var note: String
    var createdAt: Date
    var expiresAt: Date
    var status: String
    init(requesterName: String, platform: String, note: String = "我是…",
         createdAt: Date = .now, expiresAt: Date? = nil, status: String = "待处理") {
        self.requesterName = requesterName; self.platform = platform; self.note = note
        self.createdAt = createdAt
        self.expiresAt = expiresAt ?? Calendar.current.date(byAdding: .day, value: 7, to: createdAt)!
        self.status = status
    }
    var isExpired: Bool { status == "待处理" && Date.now > expiresAt }
}

@Model final class DemoBill {
    var title: String
    var amount: Double
    var direction: String
    var platform: String
    var happenedAt: Date
    var category: String
    init(title: String, amount: Double, direction: String, platform: String,
         happenedAt: Date = .now, category: String = "其他") {
        self.title = title; self.amount = amount; self.direction = direction
        self.platform = platform; self.happenedAt = happenedAt; self.category = category
    }
}

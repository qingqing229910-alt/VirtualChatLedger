# 编译说明

原 Swift 源码一字未改。Mac 上用 Xcode 15+ 打开 VirtualChatLedger.xcodeproj，选择自己的 Team 签名后 Build / Archive 导出 IPA。部署目标 iOS 17.0，Bundle ID: com.zhangwei.virtualchatledger，显示名：虚拟聊天账本。

GitHub Actions 自动编译未签名 IPA 并发布到 Release。

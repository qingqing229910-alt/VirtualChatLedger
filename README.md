# VirtualChatLedger Full — iOS SwiftUI 源码

此为功能扩展版源码起始工程，面向 iOS 17+，使用 SwiftUI 与 SwiftData。

## 已包含
- 微信风格 / 支付宝风格双模式
- 好友新增、昵称、备注、头像符号、置顶、删除
- 好友验证消息新增、申请时间、有效期、过期状态、通过、拒绝
- 聊天页面、左右气泡、发送消息、编辑/删除消息、修改时间、消息类型
- 虚拟转账/收款演示消息卡片（以普通文字形式呈现，明确标记模拟）
- 虚构账单新增、编辑、删除、年月筛选、收入支出结余
- 随机生成好友/验证消息/聊天/账单
- SwiftData 本地持久化

## 重要边界
为了避免模拟内容被误认为真实微信/支付宝聊天、好友验证或交易凭证，应用保留“娱乐模拟 / 非真实账号、聊天或交易”的提示；不制作无标识的官方原版界面或可冒充真实支付成功凭证。头像目前为内置符号选择，尚未接入照片库上传。

## Xcode 编译
1. Mac 上使用 Xcode 15 或更新版本，新建 iOS App（SwiftUI / Swift）。
2. 将本目录所有 Swift 文件加入 target，勾选 Copy items if needed。
3. Deployment Target 设为 iOS 17.0 或更高。
4. 在 Signing & Capabilities 选择自己的 Team，设置唯一 Bundle Identifier。
5. 连接 iPhone，选择设备后 Build。

本 ZIP 是源码，不是已经签名的 IPA。需要 macOS + Xcode 编译。

# Codex Mobile 原生 iOS 客户端

本地工程，产品页面由用户设计。当前 SwiftUI 入口仅用于工程启动验证。
使用 XWinCode 打开工程目录。正式打包在符合 Apple SDK 许可的 macOS
运行 bash scripts/build.sh，产物位于 build，使用 SideStore 在本人设备签名安装。

现有页面清单中的登录、首页、新会话、聊天、审阅、工作区、设置和文件传输为
迁移核对范围。先完成认证、设备列表和会话读写闭环，再逐页接业务。

Relay 已有浏览器端通行密钥登录、HttpOnly 会话、CSRF 和一次性 WebSocket
票据。原生通行密钥需核对免费签名后的 Associated Domains 能力。
另一个待验证路径是在系统浏览器完成现有域名的通行密钥登录，再通过一次性短时
授权码与 PKCE 换取 App 自己的会话。这条路径需要 Relay 提供明确的授权和换票
入口。既有浏览器 Cookie 由系统浏览器持有，App 不应读取或复制。
Relay 继续负责鉴权和中转，App Server 保持执行入口。

客户端功能验收以真实 iPhone 和真实 Relay 为准。随后用稳定 Bundle ID
覆盖安装，并复验 SideStore 定时续签。GitHub Actions 使用公开仓库的标准 macOS runner，上传 IPA 和对应的调试符号。下载后在 SideStore 中签名安装。构建产物保留 7 天。

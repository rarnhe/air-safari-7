# AirWeb7 验证记录

2027-01-01，Node 24，Linux x86_64，Theos，iPhoneOS 11.4 SDK，arm64，最低目标 iOS 7.0。

| 项目 | 结果及范围 |
| --- | --- |
| npm run typecheck、npm test | 本地通过。验证地址边界、配置、聊天页面模拟发送及上下文裁剪、清空 |
| npm run build:ios7 | 本地通过，编译 mbedTLS 3.6.8、应用、插件及 airweb7d，生成 IPA 和 DEB |
| bash tests/packages.sh | 本地通过。核对两个包中的应用、插件、守护进程、图标和聊天页，以及 DEB 配置、证书、安装脚本语法、禁用符号和框架 |
| CI | Ubuntu、Windows 和 macOS 跑 TS 检查。非 Windows 运行 C 地址测试。macOS 使用 socketpair 执行 Objective-C 网关和模拟上游测试，Linux 独立构建并解包。结果以 PR 的 Actions 为准 |

## 真机待验收

- 首次安装默认关闭。打开后检查 8080 首页，关闭后确认端口释放。8080 已被占用时不能显示已启用。
- 在 Safari 输入 https://example.com/ 检查自动导航，另测本地首页的直接阅读入口。核对实际 TLS 握手与证书失败行为。查看相对链接、图片和重定向。
- 直接访问本机 18080、局域网 HTTP 服务，检查原 URL 和交互不变。验证重启 Safari、连续开关和与 AirVoice7 同时运行。
- 仅在配置自己的密钥并接受费用后验证 DeepSeek 多轮聊天、超时和清空。检查密钥未出现在页面中。

没有连接真机，未向真实 DeepSeek 服务发送对话，模拟上游不能代替设备网络握手或 Safari 兼容性验证。

## USB 安装脚本

本地 Node 24 类型检查、npm test、bash tests/install.sh 通过。模拟命令验证 ipa、deb、both 的顺序和传输内容，以及多设备、IPA 未确认、SSH 失败、缺包时停止。未连接真实 iPad，尚未验证实际签名与同一 Bundle ID 的双包安装行为。

## 桌面显示名回归

本地通过 npm run typecheck 和 npm test。检查 CFBundleDisplayName 为 Air Web，可执行文件仍为 AirWeb7，Bundle ID、守护进程名和运行目录保持原值。CI 解包比对 IPA、DEB 中的 Info.plist，结果见本提交 Actions。未连接真机验证图标缓存。

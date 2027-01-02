# AirWeb7 验证记录

2027-01-01，Node 24，Linux x86_64，Theos，iPhoneOS 11.4 SDK，arm64，最低目标 iOS 7.0。

| 项目 | 结果及范围 |
| --- | --- |
| npm run typecheck、npm test、bash tests/install.sh | 本地通过。检查聊天交互、TLS 移除和模拟安装 |
| npm run build:ios7、bash tests/packages.sh | 本地构建及解包通过，核对 IPA、DEB 均未包含 cacert.pem |
| macOS Actions | 使用真实的导航转换函数模拟开关、HTTP 升级、局域网绕过、Cookie 和 POST 保留。结果见本提交 Actions |

真机待验收。配套升级两个 DEB，检查开关、自动转换、原生 Safari 入口实际命中及本机聊天。关闭开关后应停止改写，8080 仍归 Air Voice 所有。未连接真机或调用付费服务。

## USB 安装脚本

本地 Node 24 类型检查、npm test、bash tests/install.sh 通过。模拟命令验证 ipa、deb、both 的顺序和传输内容，以及多设备、IPA 未确认、SSH 失败、缺包时停止。未连接真实 iPad，尚未验证实际签名与同一 Bundle ID 的双包安装行为。

## 桌面显示名回归

本地通过 npm run typecheck 和 npm test。检查 CFBundleDisplayName 为 Air Web，可执行文件仍为 AirWeb7，Bundle ID、守护进程名和运行目录保持原值。CI 解包比对 IPA、DEB 中的 Info.plist，结果见本提交 Actions。未连接真机验证图标缓存。

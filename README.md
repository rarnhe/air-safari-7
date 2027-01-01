# AirWeb7

给越狱 iOS 7 的 Safari 提供只读 HTTPS 阅读模式。适用于 arm64 设备，例如第一代 iPad Air。服务、开关和 Safari 插件独立于 AirVoice7。

## 安装与使用

1. 安装 DEB，确认设备已有 MobileSubstrate，完全退出并重新打开 Safari。IPA 打包了应用与配套文件，单独安装 IPA 不会注册 LaunchDaemon 或安装插件。
2. 打开 AirWeb7，点击「开启 Safari 阅读模式」。显示关闭按钮后，点击「在 Safari 中打开首页」。角标 1 表示应用最近一次确认服务已开启。
3. 在首页选择站点，或直接访问 <http://127.0.0.1:8080/https/example.com/>。关闭阅读模式后不再接受新连接。已有请求可能继续到结束。守护进程重启后默认为关闭。
4. 若开关一直没有生效，检查 /Library/LaunchDaemons/com.airweb7.daemon.plist 和 /var/mobile/Library/AirWeb7/daemon.log，并确认没有其他程序使用 8080。

## Safari 与网页兼容范围

仅加载到 com.apple.mobilesafari，按运行时签名尝试接入 TabDocument 或 UIWebView 的 loadRequest:。可用性取决于具体系统版本。查看设备日志中的 [AirWeb7] loadRequest hooks；注册成功不表示所有导航都经过该方法。自动转换未命中时请使用首页。无需修改 Wi-Fi 代理或安装根证书。

- 默认站点有 example.com、www.iana.org、www.rfc-editor.org、www.w3.org、deepseek.com 和 www.deepseek.com。可在 src/daemon/AWURLRouter.m 的 Tail 中调整精确域名列表后重新构建。只添加自己信任的公开站点。
- 插件仅改写匹配的 HTTPS GET，跳过显式认证、Cookie、请求体和已标明的子资源。HTTP、localhost、IP 地址、局域网名称、其他域名和显式端口保持原路径。手动网关地址中的非允许目标会被拒绝。
- 服务仅在 127.0.0.1:8080 监听，不对局域网提供代理。每次跳转重新验证域名，最多四跳。上游仅走 IPv4，对实际连接地址过滤回环、私网等范围；不支持 IPv6-only 网络。使用 mbedTLS 3.6.8、证书验证、SNI、TLS 1.2/1.3 和 HTTP/1.1。保持设备日期准确。
- 阅读器重新生成页面，使用本地排版，支持 UTF-8 正文、链接、常用表格和列表、PNG/JPEG/GIF、gzip。最多四个并发连接，正文 HTML 输入上限 1 MiB，下载和解压上限 2 MiB。只保留允许站点内的链接和图片。
- 不转发网站登录信息，不执行上游 JavaScript，不保留外部 CSS、表单、视频、WebSocket、HTTP/2 或 Brotli。依赖前端脚本的网页可能只有标题。请勿通过此服务访问私密内容或带令牌的网址。地址和查询参数可出现在 Safari 历史中。

## 可选 DeepSeek 聊天

在设备上编辑 /var/mobile/Library/AirWeb7/config.json，保留 mobile 所有权和 0600 权限。填写自己的 API 密钥和可用的模型 ID。请勿提交密钥。默认留空，阅读公开网页不需要密钥。

```json
{"apiKey":"","model":""}
```

打开 <http://127.0.0.1:8080/chat>。聊天页面使用 ES5 和 XMLHttpRequest，按发送后，守护进程将最多 15 条消息提交至 https://api.deepseek.com/chat/completions。API 可能收费。结果以纯文本一次性返回，不同步官网账号和历史。服务重新开启后请刷新页面。页面通过 Origin 和每次启用更新的会话值防止普通跨站提交，本机其他进程仍可能访问回环服务。请只在可信设备上配置密钥。

## 构建

电脑使用 Node.js 24，Linux 或 Windows + WSL2 Ubuntu。构建端需 bash、make、gcc、curl、rsync、zip、python3、dpkg-deb、xz-utils、bzip2、perl 和常用 Unix 工具。

```sh
npm ci
npm run typecheck
npm test
npm run build:ios7
```

- dist/AirWeb7.ipa
- dist/com.local.airweb7_1.0.0_iphoneos-arm.deb

可选执行 npm run install:ios7，经已有 OpenSSH 连接上传并安装 DEB。默认使用 root@127.0.0.1 和已建立的 USB 转发端口 2222。可配置 IOS_HOST 和 IOS_SSH_PORT。请先核对设备主机指纹。此命令依赖支持 -O 的 scp。

## 工程

| 目录 | 内容 |
| --- | --- |
| Resources | 图标、独立聊天页 |
| src/main.m、src/Makefile | 原生开关页面和 Theos 构建入口 |
| src/tweak | Safari 导航和服务状态 |
| src/daemon | 回环服务、域名分流、资源读取和安全重排 |
| src/tls、vendor/mbedtls | 原生 HTTP 客户端、CA 文件、TLS 编译配置 |
| src/shared | 跨模块声明及地址检查 |
| scripts、tests | 构建安装和回归验证 |

交叉编译、客户端及证书包改编自 [AirVoice7](https://github.com/rarnhe/air-voice-7/tree/f6f398586d5f414713c36fbc34bc62f4ca11ee11)。证书来源见 src/tls/cacert.pem 文件头。mbedTLS 从上游发布包下载并校验 SHA-256。验证范围见 [test_report.md](test_report.md)。

## USB 双包安装

使用 Node 24。将 CI 产物解压到同一目录，保持脚本、IPA 和 DEB 并列。进入该目录运行以下命令之一。

```powershell
node .\install-ipa-deb.ts
node .\install-ipa-deb.ts ipa
node .\install-ipa-deb.ts deb
```

默认 both 先装 IPA，再装 DEB。仓库根目录也可执行 npm run install:usb 或 npm run install:usb -- deb。已有 SSH 隧道的 DEB 安装命令 npm run install:ios7 保持不变。

只连接一台已信任的设备。电脑需要 idevice_id、支持 -i 的 ideviceinstaller、iproxy 和 OpenSSH 客户端。脚本识别 %LOCALAPPDATA%\\Programs\\libimobiledevice.1.2.1-r1122-win-x64，也可设置 LIBIMOBILEDEVICE_DIR 或 PATH。IPA 需要设备允许安装该签名。DEB 需要设备运行 OpenSSH，脚本临时转发 49228 到设备 22，首次连接请核对主机指纹。安装后检查 dpkg 状态与 com.airweb7.daemon 注册情况。不会同步电脑上的 config.json。

两包使用同一 Bundle ID。若只需要完整的越狱版功能可直接选 deb，避免重复安装应用。单独 ipa 不会注册系统插件和后台服务。

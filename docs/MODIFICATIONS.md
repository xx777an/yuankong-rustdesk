# 修改登记

依据 AGPL-3.0 对修改版源码的要求，记录相对上游 RustDesk `1.5.5`（`c8fcee54`）的修改。

规则：
- 修改上游源文件时，在文件顶部加 `Modified by Yuankong fork (<日期>): <说明>` 注释。
- 每个涉及行为的提交在此登记，便于发布时生成对应源码说明。
- 新增文件不需给上游文件加头，但需在提交中说明。

| 日期 | 阶段/提交 | 范围 | 修改说明 |
|---|---|---|---|
| 2026-12-31 | P0-1 caef9146 | 新增文档 | 记录 fork 基线、上游 remote 和同步策略 |
| 2026-12-31 | P0-2 | 新增文档 | 增加许可证合规规范和修改登记制度 |
| 2027-01-01 | P1-1 | Android 品牌 | 去 RustDesk 品牌：应用名/无障碍服务/通知渠道/启动提示改为「远控」，默认 APP_NAME 改为「远控」，替换启动器与通知栏图标，隐藏移动端设置页「由 RustDesk 提供支持」页脚 |
| 2027-01-01 | P1-2 | 默认网络/外联 | 不回落 RustDesk 公共服务器（rs-ny.rustdesk.com）与官方公钥；`@public` 别名停用；默认 API 服务器 admin.rustdesk.com 改为空并拦截官方域名；移除移动端关于页 rustdesk.com/隐私政策/下载更新链接；确认官方更新与统计已由 custom client 关闭 |
| 2027-01-01 | P2-2 6ddae6a3 | Android 首页/导航 | 底部导航精简为首页、设置两项；首页保留本机服务卡、对端码连接、最近连接 |
| 2027-01-01 | P2-3 4ac23811 | Android 设置页 | 设置页极简，补回权限/服务入口；高级设置默认折叠 |
| 2027-01-01 | P2-3/4/5 | Android 服务器配置 | 服务器配置改为单入口「服务器地址/邀请码」解析（支持 config=、JSON、Host、URI）；新增测试连接（TCP 21116/21117 可达性与 Key 格式校验）与默认折叠的高级字段；扫码导入复用同一极简对话框 |
| 2027-01-01 | P2-6 客户端部分 | Android 服务器配置 | 新增「生成邀请码 / 二维码」：由当前服务器配置本地生成 config= 邀请码、展示二维码并支持一键复制，配合扫码/粘贴导入形成闭环 |
| 2027-01-01 | P2-7 | Windows 桌面首页/导航 | 桌面首页移除非必要的多标签入口（收藏、发现、地址簿、群组），仅保留最近连接；移除更多菜单（文件传输、摄像头、终端、TCP 隧道、请求批准），首页仅保留对端码输入与连接；Windows 客户端重新构建通过 |
| 2027-01-01 | P2-8 | 会话界面 | 会话状态 HUD（质量监控）新增「路径」行：P2P 直连/中继 + 协议(TCP/UDP/WebRTC) + 加密状态；原有标签走中文翻译；全屏/适应窗口/多屏切换/画质与帧率/剪贴板/文件传输沿用既有会话工具栏；Windows 客户端重新构建通过 |
| 2027-01-01 | P2-9 | 交互适配回归 | Windows Release 客户端实机启动验证：精简首页正常；窗口缩至 620x420 无溢出遮挡（严于 125%/150% 逻辑尺寸）；runner 清单为 PerMonitorV2 DPI 感知、WM_DPICHANGED 处理未改动；Flutter 中文 IME 输入通道与快捷键配置表未受前序改动影响；Windows/Android 构建均通过 |
| 2027-01-01 | P2-10 | Android 界面同步精简 | 与桌面同一套流程：首页仅本机设备码/临时密码/复制/对端码/连接/最近连接；设置页服务器配置为单入口并支持扫码/粘贴邀请码与生成二维码；触控手势沿用原版；最新 arm64 APK 构建通过并安装到 S8+ 验证 |
| 2027-01-01 | P3 服务端部署 | 新增部署工具与文档 | `yuankong-rustdesk-server/deploy/` 新增 Windows 一键安装（NSSM 双服务、自动下载 1.1.16 或使用本地二进制、Key/邀请码/二维码、防火墙、备份/升级/回滚/卸载管理脚本）与 Linux 一键安装（systemd 裸机/Docker Compose、固定 1.1.16、独立用户、DB 隔离到数据目录、ufw/firewalld、备份含 WAL、升级失败回滚、终端二维码）；`docs/DEPLOY.md` 记录三平台部署、端口、客户端导入与故障排查；Windows N305 与 Linux CB1（Debian12 arm64）实机验证安装/状态/备份/升级回滚/卸载；阿里云 ECS Windows Server（47.101.5.51）全新安装、安全组放行、公网端口连通、备份/恢复/升级/回滚实测通过，管理工具随安装复制到安装目录并验证脱离安装包可用；S8+ 实测邀请码解析、测试连接、服务启动并在 hbbs 注册成功；Windows 客户端经云端服务器连接 S8+ 成功，远程画面与 Home 输入控制实测生效 |
| 2027-01-01 | P4 发布打包 | Android 发布签名/Windows 安装包 | Android `build.gradle` 在存在 `key.properties` 时使用发布签名（RSA 4096，`apksigner verify` 通过）；新增 `packaging/windows/yuankong-client.iss` 与 `SOURCE-OFFER.txt`，用 Inno Setup 生成 `远控-1.5.5-Windows-x64-Setup.exe`（含 LICENCE/NOTICE/源码说明），静默安装/卸载实测通过；生成并验证 `远控-1.5.5-Android-arm64.apk`（S8+ 安装启动成功，应用名「远控」，邀请码解析与服务器连接测试通过）；发布物与校验值整理到 `dist/`，记录见 `docs/RELEASE-1.5.5.md` |
| 2027-01-01 | P4 合规与公开发布 | 品牌资源/依赖审计/公开源码 | 补充 `build.rs`、`home_page.dart`、`arm64-android.cmake` 修改标记；Windows 客户端替换远控图标（`res/icon.ico`、`app_icon.ico`、托盘/多尺寸 PNG）、exe 元数据（ProductName/FileDescription/CompanyName=远控）、`main.cpp` 标题回退与 `tabbar_widget.dart` 标题；新增/替换 Flutter UI 图标资产 `flutter/assets/icon.png`、`icon.svg`；替换 `res/logo.svg`、`logo-header.svg` 并删除未使用的 RustDesk 宣传 SVG；重写根 README 为远控 fork 说明；新增 `docs/THIRD_PARTY_LICENSES.md`（984 个 Rust 解析包 + 211 个 Dart 包许可证清单与兼容性结论）；服务端部署脚本增加源码获取输出与 `deploy/SOURCE-OFFER.txt`；创建公开仓库 `xx777an/yuankong-rustdesk-server` 并推送；修订 COMPLIANCE 检查项 |

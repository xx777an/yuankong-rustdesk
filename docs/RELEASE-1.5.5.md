# 远控 1.5.5 发布包

基于 RustDesk 1.5.5 的修改版（远控）。按 AGPL-3.0-only 发布，对应源码：
https://github.com/xx777an/yuankong-rustdesk

## 文件

| 文件 | 说明 |
|---|---|
| 远控-1.5.5-Windows-x64-Setup.exe | Windows x64 安装包，默认安装到 `C:\Program Files\远控`，含 LICENCE、NOTICE 和源码获取说明 |
| 远控-1.5.5-Android-arm64.apk | Android arm64 发布版 APK，应用名「远控」，versionName 1.5.5，versionCode 2073 |
| SHA256SUMS.txt | 文件校验值 |

## 校验值

```text
27094290fb382a7382c6fe2d4dedd1861651724ca061f048ac26d9f807cb7fb6  远控-1.5.5-Windows-x64-Setup.exe
78c6b6903499b238fc1609ea5920091061e3eb9bc41da4d02177992c07c1b9b4  远控-1.5.5-Android-arm64.apk
```

## 验证记录

- Windows 安装包：在本机静默安装到临时目录成功，安装后文件哈希与 Release 构建一致；静默卸载成功且目录清理干净。
- Android APK：使用发布签名证书（CN=Yuankong，RSA 4096，证书 SHA-256 `07b4ea93f30269e6a22c2265c326ae23c007aa9efac65bbe8f77b4bcd1a0a50a`），`apksigner verify` 通过（v1/v2）；安装到 S8+（192.168.6.148）成功。
- Android 实机启动正常，应用名显示「远控」；导入 47.101.5.51 邀请码解析出 ID/中继服务器并填入 Key，「测试连接」提示服务器可达、Key 格式有效，服务器配置已保存。
- 最终发布前已重建：Windows 安装包替换为远控图标、exe 元数据和窗口标题并重新静默安装/卸载验证（图标提取确认为远控图标，ProductName=远控，FileDescription=远控 Remote Desktop，CompanyName=Yuankong）；Android APK 使用含远控 UI 图标资产的最终源码重新构建并校验。

## 注意

- Windows 安装包和客户端未做代码签名，首次运行可能出现 SmartScreen 提示。
- 对外发布源码仓库为 https://github.com/xx777an/yuankong-rustdesk ，发布标签 `v1.5.5-yuankong.1`；合规检查见 `docs/COMPLIANCE.md`。

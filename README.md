<!-- Modified by Yuankong fork (2027-01-01): fork README; remove official RustDesk branding. -->
# 远控

远控是一个远程桌面客户端，fork 自 RustDesk 1.5.5（基线提交 `c8fcee54fa301850cbe22190e0c2dc38ba4f67bf`），按 GNU Affero General Public License v3（AGPL-3.0-only）发布。

本仓库是修改版，不是官方 RustDesk；RustDesk 名称、Logo 等商标归其各自权利人所有，不表示任何官方背书。

## 仓库

- 客户端源码：https://github.com/xx777an/yuankong-rustdesk
- 服务端部署脚本：https://github.com/xx777an/yuankong-rustdesk-server
- 许可证：`LICENCE`（AGPL-3.0）
- 修改记录：`docs/MODIFICATIONS.md`
- 合规说明：`docs/COMPLIANCE.md`
- 发布包与校验值：`docs/RELEASE-1.5.5.md`

## 构建

Windows（x64，需要 Rust、Flutter SDK、Visual Studio C++ 工具链）：

```bat
flutter build windows --release
```

Android（arm64，需要 Rust、Flutter SDK、Android SDK/NDK、JDK 17+）：

```bat
cd flutter
flutter build apk --release --split-per-abi --target-platform android-arm64
```

发布打包脚本见 `packaging/windows/yuankong-client.iss`。

## 说明

- 修改过的上游源文件已在文件头加修改说明，详见 `docs/MODIFICATIONS.md`。
- 本仓库不包含签名密钥、签名密码、部署凭证或本地配置。
- 使用本软件进行远程访问时，请遵守适用法律并取得被控设备授权。

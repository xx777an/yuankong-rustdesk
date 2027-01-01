# 远控 Fork 基线记录

## 仓库

- 本地仓库：`C:\hermes\projects\yuankong-rustdesk`
- 上游仓库：`https://github.com/rustdesk/rustdesk.git`
- 分支：`yuankong/main`
- 基线标签：`1.5.5`
- 基线提交：`c8fcee54fa301850cbe22190e0c2dc38ba4f67bf`
- 基线提交时间：2026-12-08 19:34:08 +0800
- 子模块：`libs/hbb_common` @ `4aa4ed26519b15ede45ca3fa5b955c687b4cd3ae`

## 上游同步

- `upstream` 指向官方 RustDesk 仓库，仅用于读取和同步修复。
- 记录基线时上游 `master` 为 `087d754bf1adcad81a590078eb35492b6ddc6c9d`（2026-12-31）。
- 产品开发基于 `1.5.5` 稳定标签；后续合入上游安全/缺陷修复时逐个 cherry-pick 或合并，不直接覆盖我们的改动。
- 许可证：AGPL-3.0-only；保留原版权声明和 `LICENCE`，修改文件需标记，发布时提供对应源码。

## 约定

- 我们自己的改动提交到 `yuankong/main`，提交信息带阶段编号（如 `P1-2:`）。
- 不提交构建产物、密钥、证书和本地配置。
- 不在本仓库直接使用 RustDesk 名称、Logo、图标、域名等品牌资产。

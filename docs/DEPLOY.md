# 远控服务端部署指南（hbbs / hbbr）

服务端源码位于独立仓库 `yuankong-rustdesk-server`，本目录 `deploy/` 提供开箱即用脚本。
默认固定版本 **1.1.16**，同时支持 Windows 服务、Linux systemd（裸机）和 Linux Docker Compose。

## 端口说明

| 端口 | 协议 | 用途 | 是否必需 |
|------|------|------|----------|
| 21115 | TCP | NAT 类型测试 | 是 |
| 21116 | TCP + UDP | ID 注册与打洞（UDP 为主） | 是 |
| 21117 | TCP | 中继转发（hbbr） | 是 |
| 21118 | TCP | WebSocket（hbbs） | 建议 |
| 21119 | TCP | WebSocket 中继（hbbr） | 建议 |

> 云服务器必须在**安全组**放行以上端口；脚本只能修改本机防火墙。
> 远控的 ID/中继协议是自定义 TCP/UDP，不走 HTTP，因此部署本身不依赖 HTTPS 证书。

## 一、Windows 一键部署（NSSM 服务）

需要：Windows Server 2012+/Windows 10+、管理员 PowerShell、可访问 GitHub（脚本会自动下载官方 1.1.16 的 `hbbs.exe`/`hbbr.exe`；也可把自有二进制放到脚本同目录）。

```powershell
cd deploy\windows
powershell -ExecutionPolicy Bypass -File install.ps1 -ServerAddress <公网IP或域名>
```

脚本行为：安装到 `C:\Program Files\Yuankong Server\bin`，数据在 `C:\ProgramData\YuankongServer\data`，日志在 `...\logs`，管理脚本与 nssm 会复制到 `C:\Program Files\Yuankong Server\tools`（之后不依赖安装包目录）；首次生成 `id_ed25519(.pub)`；以 `YuankongHBBR` / `YuankongHBBS` 两个自动启动服务运行（hbbs 依赖 hbbr）；放行 TCP 21115-21119、UDP 21116；输出 Key、邀请码并尝试生成二维码 `data\invite-qr.png`。

日常管理（管理员 PowerShell，脚本已随安装复制到安装目录）：

```powershell
$m = "$env:ProgramFiles\Yuankong Server\tools\yk-server.ps1"
powershell -File $m status      # 服务状态、端口、Key、邀请码、设备数
powershell -File $m invite      # 仅打印邀请码
powershell -File $m logs hbbs   # 查看日志（hbbr 同理）
powershell -File $m backup      # 备份（停 hbbs → 压缩 db/key → 启动）
powershell -File $m backups     # 列出备份
powershell -File $m restore -File <备份zip>
powershell -File $m upgrade -BinDir <新二进制目录>
powershell -File $m rollback    # 回滚到 bin.prev
powershell -File $m firewall    # 重建本机防火墙规则
powershell -File $m uninstall   # 移除服务、数据、防火墙规则
```

## 二、Linux 一键部署（systemd 裸机或 Docker Compose）

要求：root、systemd；联网（裸机默认从 GitHub 下载官方 arm64/amd64 压缩包，Docker 模式拉取镜像 `rustdesk/rustdesk-server:1.1.16`）。

```bash
sudo ./install.sh --address <公网IP或域名>
# 可选参数：
#   --mode auto|docker|bare   默认 auto（有可用 docker 用 docker，否则裸机）
#   --bin-dir <目录>          裸机模式使用自有 hbbs/hbbr
#   --skip-firewall           不改 ufw/firewalld（云安全组仍需自行放行）
#   --skip-qr                 不安装 qrencode、不显示二维码
```

部署目录 `/opt/yuankong-server`（脚本、配置、Docker Compose），数据 `/var/lib/yuankong-server/data`，邀请码 `/var/lib/yuankong-server/invite.txt`，二维码 `/var/lib/yuankong-server/invite-qr.png`。安装结束会打印 Key、邀请码与终端二维码，并创建命令 `yk-server`（等价 `/opt/yuankong-server/yk-server`）。

日常管理：

```bash
yk-server status            # 服务状态、监听端口、Key、邀请码、已注册设备数、备份数
yk-server invite            # 仅打印邀请码
yk-server qr                # 终端显示邀请码二维码
yk-server start|stop|restart
yk-server logs hbbs -n 50   # systemd 走 journalctl；docker 走 docker logs
yk-server devices           # 最近 50 台已注册设备（sqlite）
yk-server backup            # 停 hbbs → 备份 db（含 WAL）+ 密钥 → 启动，保留最近 7 份
yk-server backups           # 列出备份
yk-server restore <备份文件> # 停服 → 清旧 db → 解压恢复 → 启动
yk-server upgrade 1.1.17    # 裸机下载新版本二进制；Docker 拉新镜像；失败自动回滚
yk-server rollback          # 回滚到 bin.prev / 上一个镜像
yk-server firewall          # 重新放行 ufw/firewalld 端口
yk-server uninstall [--keep-data]
```

### Docker 模式补充

- Compose 文件：`/opt/yuankong-server/docker-compose.yml`；变量在 `/opt/yuankong-server/.env`（600 权限）。
- 容器：`yuankong-hbbr`、`yuankong-hbbs`，使用 `network_mode: host`（UDP 打洞需要），日志 `json-file` 单文件 10MB × 3 份轮转。
- 数据卷挂载到 `/var/lib/yuankong-server/data`；密钥由一次性 hbbs 容器生成。
- 镜像版本升级：`yk-server upgrade <版本号>`，会自动 pull、改 compose 并重建。

### 裸机模式补充

- 独立系统用户 `yuankong` 运行；systemd 单元 `yuankong-hbbr.service`、`yuankong-hbbs.service`；`Restart=always`、`LimitNOFILE=1048576`、`NoNewPrivileges`、`ProtectSystem=full`。
- 数据库位置通过 `DB_URL` 固定到数据目录，密钥文件在数据目录（工作目录），不污染系统目录。
- 日志走 journald（自动轮转）：`journalctl -u yuankong-hbbs -n 100 --no-pager`。

## 三、配置客户端

1. 客户端打开 **设置 → 服务器地址/邀请码**。
2. 粘贴安装输出里的 `config=...` 邀请码，或扫终端/PNG 二维码；也可手动填写服务器地址与 Key。
3. 保存后回到首页，本机设备码即由该服务器分配；另一台设备输入对端码即可连接。
4. 验证：服务端 `yk-server status` 应看到端口在听、`已注册设备` 数增加；`yk-server logs hbbs` 有对应设备注册日志。

邀请码内容为 `config=` + base64url(JSON: `{host, relay, api, key}`) 反转字符串，客户端 `parseServerInput` 统一解析。

## 四、常见问题

| 现象 | 排查 |
|------|------|
| 客户端一直“正在连接”/超时 | 云安全组是否放行 TCP 21115-21119 与 UDP 21116；`yk-server status` 看端口；服务器本机防火墙 `ufw status` / `firewall-cmd --list-all` |
| 能发现设备但中继失败 | 检查 21117（以及 21119），以及 `relay-servers` 是否为客户端可访问的地址（`yk-server logs hbbs` 中应有 `relay-servers=["<地址>"]`） |
| Key 不一致/鉴权失败 | 客户端填写的 Key 必须与 `yk-server key` 完全一致（含末尾 `=`）；重新复制邀请码 |
| Windows 服务起不来 | `yk-server.ps1 logs hbbs`；确认 21115-21119 没被其他进程占用；数据目录写权限（LocalSystem 默认可写） |
| 升级后异常 | `yk-server rollback`；数据备份在 `data/backups`，`restore` 可恢复 |
| 换 IP/域名 | 重新运行安装脚本并带 `-ServerAddress` / `--address`（保留原 Key 与数据），客户端重新导入新邀请码 |

## 五、已验证范围

- Windows N305：NSSM 安装、状态、备份、升级/回滚、卸载全流程通过（使用本地构建 1.1.17 二进制）。
- 阿里云 ECS `47.101.5.51`（Windows Server）：旧版清理后全新安装通过；安全组放行 TCP 21115-21119、UDP 21116 后公网端口全部可连；备份/恢复/升级/回滚实测通过，删除安装包目录后管理命令仍可用。
- 阿里云 ECS 客户端联调：S8+ 安装最新 Android 包，扫/粘贴邀请码解析出服务器地址与 Key，点击测试连接通过；启动服务后生成设备 ID，hbbs 日志出现 `update_pk` 注册记录，客户端显示就绪。
- 端到端远控实测：Windows 客户端配置 47.101.5.51 服务器后输入 S8+ ID 和一次性密码成功连接；Windows 端实时显示 S8+ 桌面，点击远控工具栏 Home 键后 S8+ 从应用页回到桌面，确认画面传输与输入控制均生效。
- Linux CB1（Debian 12 aarch64）：裸机 systemd 模式安装官方 1.1.16、状态、备份（含 WAL）、升级/回滚、卸载通过。
- Docker 模式：Compose 配置经 `docker compose config` 校验，镜像 `rustdesk/rustdesk-server:1.1.16` 存在；需在带 Docker 的 Linux 主机上做首次实机验证。

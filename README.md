# mcp-console 客户端发布包

适用于目标机部署/升级 `mcp-console`（兼容 MQ 与 Git 队列双模式，含一次性安装脚本）。

## 目录内容

| 文件 | 说明 |
|---|---|
| `bootstrap.sh` | 一次性安装/升级入口：下载发布包 → 解压 → 调用 `install.sh` |
| `mcp-console-latest.tar.gz` | 最新发布包（含 dist/web/node_modules/scripts/pysrc/start.sh/stop.sh/install.sh） |
| `mcp-console-20270101.tar.gz` | 本次发布版本存档 |
| `SHA256SUMS` | 校验和 |

## 目标机一键安装/升级

```sh
# 方式 A（推荐）：下载 release 分支归档并执行 bootstrap（无需 raw.githubusercontent.com）
curl -fsSL https://github.com/mengyinCode/test/archive/refs/heads/release.tar.gz -o /tmp/mc-release.tar.gz
mkdir -p /tmp/mc-release && tar xzf /tmp/mc-release.tar.gz -C /tmp/mc-release
sh /tmp/mc-release/test-release/bootstrap.sh

# 方式 B：直接解压发布包后运行包内 install.sh
mkdir -p /tmp/mc-rel && tar xzf /tmp/mc-release/test-release/mcp-console-latest.tar.gz -C /tmp/mc-rel
sh /tmp/mc-rel/mcp-console/install.sh
```

- 默认安装目录：当前用户 `~/mcp-console`；可用 `sh install.sh <目标目录>` 指定。
- **已有部署升级**：自动停止旧进程、备份原有 `config.json`/`console.log`、覆盖程序文件、保留原配置并补齐新增字段，最后重启。
- 首次全新安装：按本机默认路由 IP 生成 `config.json`（默认 MQ 模式），并启动服务。
- 目标机需 node v16+，以及 curl/tar（bootstrap）。安装脚本为 POSIX sh，兼容 CentOS 7。

## 先升级到 Git 队列（可选）

升级后如需切到 Git 队列模式，可编辑目标机 `config.json`：

```json
{
  "queueMode": "git",
  "gitQueue": {
    "repo": "https://github.com/mengyinCode/test.git",
    "branch": "main",
    "channelPrefix": "channels",
    "username": "x-access-token",
    "token": "<可选，私有仓库 token>",
    "pollIntervalSec": 1
  }
}
```
然后 `sh stop.sh && sh start.sh`。也可在控制台页面「设置 → Git 队列配置」切换（热生效）。

## 校验

```sh
sha256sum -c SHA256SUMS
```

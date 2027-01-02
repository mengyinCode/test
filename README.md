# mcp-console 客户端发布包（release 分支）

本分支存放目标机 `mcp-console` 部署/升级用的一次性发布包与脚本。
**只依赖 `git` + `tar`（不需要 curl/wget）**；目标机有 node v16+ 时装 Node 版控制台，只有 Python 时自动装纯 Python 客户端（Git 队列）。

## 文件

| 文件 | 说明 |
|---|---|
| `bootstrap.sh` | 一次性安装/升级入口（git 拉取或使用本地发布包 → 解压 → 调用 install.sh） |
| `mcp-console-latest.tar.gz` | 最新程序包（Node 版 dist/web/node_modules + 纯 Python pysrc/test5.py + install.sh） |
| `SHA256SUMS` | 校验和 |

## 目标机一键安装/升级（推荐，纯 git，无需 curl）

```sh
git clone --depth 1 --branch release --single-branch https://github.com/mengyinCode/test.git /tmp/mc-release
sh /tmp/mc-release/bootstrap.sh
```

- 默认安装到**当前目录**下的 `./mcp-console`（相对路径，不再写死 `$HOME/mcp-console`）；也可以指定目录：
  `sh bootstrap.sh /path/to/mcp-console` 或 `sh bootstrap.sh ./my-console`。
- 脚本自动选择模式：
  - 检测到 `node >= v16` → 安装 Node 版 mcp-console（Web 控制台 + MQ/Git 双模式）；
  - **没有 node（如 JupyterLab 镜像）** → 安装纯 Python 客户端 `pysrc/test5.py`（Git 队列模式），
    只需 `python3`/`git`/`tar`，自动生成 `.env`（`QUEUE_MODE=git`、`GIT_QUEUE_REPO`、`LOCAL_IP`）。
- 纯 Python 客户端启停：`sh start-py.sh` / `sh stop-py.sh`，日志 `py-console.log`；或重新执行 `install.sh` 升级（会保留 `.env`）。

## 纯 Python 客户端（无 Node 机器）说明

```sh
cd ./mcp-console
# 按需编辑 .env：GIT_QUEUE_REPO / GIT_QUEUE_TOKEN / LOCAL_IP / SCP_SERVER_PASSWORD
sh start-py.sh                 # 启动（读取 .env）
sh stop-py.sh                  # 停止
sh install.sh .                # 再次升级（保留 .env）
```

- 支持任务：`execute_shell` / `execute_shell_async` / `read_file` / `write_file` / `ping` 等内置能力；
  `mysql_exec` / `test_fixapi` / `doUpGraph` / `scp_*` 依赖 pymysql/paramiko/fixapi，没有这些库时返回明确错误（不会崩溃）。
- `.env` 关键项：`GIT_QUEUE_REPO`（仓库地址）、`GIT_QUEUE_TOKEN`（私有仓库 token，公开仓库可空）、
  `GIT_QUEUE_BRANCH`（默认 main）、`GIT_QUEUE_CHANNEL_PREFIX`（默认 channels）、`LOCAL_IP`（通道名）。

## 升级行为（install.sh）

1. 检测到目标目录已有部署 → 停旧进程（`run.pid` / `run-py.pid`）→ 备份 `config.json`/`.env`/日志到 `<目录>.bak.<时间戳>`；
2. 覆盖程序文件；保留已有 `config.json`（Node 版）/ `.env`（Python 版）；
3. 全新目录则生成默认配置（IP 取 `ip route` → `hostname -I` → `/proc/net/fib_trie` 兜底）；
4. 启动并自检。

## 备选（有 curl 时）

```sh
curl -fsSL -o /tmp/mc-release.tar.gz "https://github.com/mengyinCode/test/archive/refs/heads/release.tar.gz"
mkdir -p /tmp/mc-release && tar xzf /tmp/mc-release.tar.gz -C /tmp/mc-release
sh /tmp/mc-release/test-release/bootstrap.sh
```

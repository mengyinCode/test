# mcp-console 客户端发布包（release 分支）

本分支存放目标机 `mcp-console` 部署/升级用的一次性发布包与脚本。
**只依赖 `git` + `tar`（不需要 curl/wget），适用于 JupyterLab / CentOS 等精简环境。**

## 文件

| 文件 | 说明 |
|---|---|
| `bootstrap.sh` | 一次性安装/升级入口（git 拉取或使用本地发布包 → 解压 → 调用 install.sh） |
| `mcp-console-latest.tar.gz` | 最新程序包（dist/web/node_modules/scripts/pysrc/start.sh/stop.sh/install.sh） |
| `SHA256SUMS` | 校验和 |

## 方式一（推荐，纯 git，无需 curl）

```sh
# 1) git 拉取 release 分支（公开仓库免 token）
git clone --depth 1 --branch release --single-branch https://github.com/mengyinCode/test.git /tmp/mc-release

# 2) 执行安装/升级（默认装到 $HOME/mcp-console；已有部署自动停止旧进程并保留 config.json）
sh /tmp/mc-release/bootstrap.sh
```

也可以一步到位（bootstrap 自己 git clone）：
```sh
git clone --depth 1 --branch release --single-branch https://github.com/mengyinCode/test.git /tmp/mc-release
sh /tmp/mc-release/bootstrap.sh /自定义/目标目录
```

## 方式二（备选，有 curl 时）

```sh
curl -fsSL -o /tmp/mc-release.tar.gz "https://github.com/mengyinCode/test/archive/refs/heads/release.tar.gz"
mkdir -p /tmp/mc-release && tar xzf /tmp/mc-release.tar.gz -C /tmp/mc-release
sh /tmp/mc-release/test-release/bootstrap.sh
```

## 升级行为（install.sh）

1. 若目标目录已有 `dist/index.js` + `config.json` → 视为已部署：
   停旧进程（读 `run.pid`，最多等 10s）→ 备份 `config.json`/`console.log` 到 `<目录>.bak.<时间戳>`；
2. 覆盖程序文件：`dist web node_modules scripts pysrc start.sh stop.sh README.md package*.json install.sh`；
3. 保留原 `config.json`（补齐缺失字段由程序启动自动处理；`pyClientDir` 失效时自动指向新目录）；
4. 全新目录则生成默认 `config.json`（`localIp` 取默认路由源地址、`queueMode=mq`）；
5. `sh start.sh` 启动并自检 pid/日志。

## 说明

- 依赖：`node v16+`、`git`、`tar`（安装脚本为 POSIX sh，兼容 CentOS 7）。
- 环境变量：`TARGET`/`REPO_URL`/`RELEASE_BRANCH` 可覆盖默认值；`MC_SKIP_START=1` 只安装不启动。
- 切 Git 队列：编辑 `config.json` 的 `queueMode="git"` + `gitQueue`（见主仓库 README），或在控制台「设置→Git 队列配置」切换。
- 队列通道目录 `channels/` 在 `main` 分支，与本 `release` 分支互不影响。

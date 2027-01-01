# mcp-console 客户端发布包（release 分支）

本分支存放目标机 `mcp-console` 部署/升级用的一次性发布包与脚本。

## 文件

| 文件 | 说明 |
|---|---|
| `bootstrap.sh` | 一次性安装/升级入口（自动下载归档→解压→调用 install.sh） |
| `mcp-console-latest.tar.gz` | 最新程序包（dist/web/node_modules/scripts/pysrc/start.sh/stop.sh/install.sh） |
| `SHA256SUMS` | 校验和 |

## 目标机一键安装/升级

```sh
# 1) 取 release 分支归档
curl -fsSL -o /tmp/mc-release.tar.gz "https://codeload.github.com/mengyinCode/test/tar.gz/refs/heads/release?x=$(date +%s)"
mkdir -p /tmp/mc-release && tar xzf /tmp/mc-release.tar.gz -C /tmp/mc-release
# 2) 执行 bootstrap（默认装到 $HOME/mcp-console，已有部署则自动升级并保留 config.json）
sh /tmp/mc-release/test-release/bootstrap.sh
```

也可直接解包安装：
```sh
tar xzf /tmp/mc-release/test-release/mcp-console-latest.tar.gz -C /tmp
sh /tmp/mcp-console/install.sh /home/mengying/mcp-console
```

## 说明

- 目标机需 `node v16+`、`curl`、`tar`；`install.sh` 为 POSIX sh，兼容 CentOS 7。
- 升级会：停旧进程 → 备份旧 config/日志 → 覆盖程序文件 → 保留原 `config.json` → 重启并自检。
- 切到 Git 队列：编辑 `config.json` 的 `queueMode` + `gitQueue`（见主仓库 README），或在控制台「设置→Git 队列配置」里切换。
- 队列通道目录（`channels/`）在 main 分支，与本 release 分支互不影响。

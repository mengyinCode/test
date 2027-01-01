#!/bin/sh
# mcp-console 一次性安装/升级入口脚本（从 Git 拉取发布包并安装到本机）。
#
# 用法示例（在目标机执行一条命令即可）：
#   curl -fsSL https://raw.githubusercontent.com/mengyinCode/test/main/release/bootstrap.sh | sh
# 或把本脚本下载后：
#   sh bootstrap.sh [目标目录] [发布包URL]
#
# 默认行为：
#   - 发布包 URL 默认为仓库 main 分支 release/mcp-console-latest.tar.gz（可用环境变量 RELEASE_URL 覆盖）
#   - 目标目录默认 $HOME/mcp-console（已有部署则自动升级，保留原 config.json）
#   - 解压到临时目录后执行包内 install.sh 完成安装/升级与重启
set -e

TARGET="${1:-$HOME/mcp-console}"
REPO_RAW="${RELEASE_BASE_URL:-https://raw.githubusercontent.com/mengyinCode/test/main/release}"
RELEASE_URL="${2:-${RELEASE_URL:-$REPO_RAW/mcp-console-latest.tar.gz}}"
TMP="/tmp/mcp-console-release.$$"

echo "[bootstrap] 目标目录: $TARGET"
echo "[bootstrap] 发布包:   $RELEASE_URL"

command -v curl >/dev/null 2>&1 || { echo "[bootstrap] 需要 curl" >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "[bootstrap] 需要 tar" >&2; exit 1; }

rm -rf "$TMP" && mkdir -p "$TMP"
echo "[bootstrap] 下载发布包 ..."
if ! curl -fsSL --retry 2 --connect-timeout 15 -o "$TMP/release.tar.gz" "$RELEASE_URL"; then
  # 回退：用 GitHub API 取默认分支最新提交的 release 包（raw 不可达时）
  echo "[bootstrap] 直连下载失败，尝试 GitHub API ..." >&2
  API="${GITHUB_API:-https://api.github.com}/repos/mengyinCode/test/contents/release/mcp-console-latest.tar.gz?ref=main"
  curl -fsSL "$API" | node -e "let s='';process.stdin.on('data',d=>s+=d).on('end',()=>{const j=JSON.parse(s);process.stdout.write(j.content||'')})" | base64 -d > "$TMP/release.tar.gz" || {
    echo "[bootstrap] 下载失败，请检查网络或指定 RELEASE_URL" >&2; rm -rf "$TMP"; exit 1; }
fi
echo "[bootstrap] 解压 ..."
tar xzf "$TMP/release.tar.gz" -C "$TMP"
UNPACKED=$(ls -d "$TMP"/mcp-console* 2>/dev/null | head -1)
[ -d "$UNPACKED" ] || { echo "[bootstrap] 发布包结构异常" >&2; rm -rf "$TMP"; exit 1; }

echo "[bootstrap] 执行安装/升级 ..."
sh "$UNPACKED/install.sh" "$TARGET"
RC=$?
rm -rf "$TMP"
exit $RC

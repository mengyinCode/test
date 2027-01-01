#!/bin/sh
# mcp-console 一次性安装/升级入口脚本（从 Git 拉取发布包并安装到本机）。
#
# 用法（在目标机执行一条命令）：
#   curl -fsSL https://github.com/mengyinCode/test/archive/refs/heads/release.tar.gz | tar xz -C /tmp
#   sh /tmp/test-release/bootstrap.sh
# 或下载 bootstrap 后：
#   sh bootstrap.sh [目标目录] [仓库归档URL]
#
# 说明：
#   - 默认从 GitHub 的 release 分支归档包下载（codeload 可用，无需 raw.githubusercontent.com）
#   - 目标目录默认 $HOME/mcp-console；已有部署会自动升级并保留原 config.json
#   - 兼容 Linux/CentOS7、无 python3（只用 sh + tar + curl）
set -e

TARGET="${1:-$HOME/mcp-console}"
ARCHIVE_URL="${2:-${ARCHIVE_URL:-https://github.com/mengyinCode/test/archive/refs/heads/release.tar.gz}}"
TMP="/tmp/mcp-console-release.$$"

echo "[bootstrap] 目标目录: $TARGET"
echo "[bootstrap] 归档包:   $ARCHIVE_URL"

command -v curl >/dev/null 2>&1 || { echo "[bootstrap] 需要 curl" >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "[bootstrap] 需要 tar" >&2; exit 1; }

rm -rf "$TMP" && mkdir -p "$TMP"
echo "[bootstrap] 下载 release 分支归档 ..."
if ! curl -fsSL --retry 3 --connect-timeout 15 -o "$TMP/release.tar.gz" "$ARCHIVE_URL"; then
  echo "[bootstrap] 下载失败，请检查网络或指定 ARCHIVE_URL" >&2
  rm -rf "$TMP"; exit 1
fi

echo "[bootstrap] 解压 ..."
tar xzf "$TMP/release.tar.gz" -C "$TMP"
# 归档顶层目录名形如 test-release；发布包在其中的 mcp-console-latest.tar.gz
PKG_TGZ=$(find "$TMP" -maxdepth 2 -name "mcp-console-latest.tar.gz" | head -1)
[ -n "$PKG_TGZ" ] || { echo "[bootstrap] 归档中未找到 mcp-console-latest.tar.gz" >&2; rm -rf "$TMP"; exit 1; }

mkdir -p "$TMP/pkgextract"
tar xzf "$PKG_TGZ" -C "$TMP/pkgextract"
PKG_DIR=$(find "$TMP/pkgextract" -maxdepth 1 -type d -name "mcp-console" | head -1)
[ -d "$PKG_DIR" ] || { echo "[bootstrap] 发布包结构异常" >&2; rm -rf "$TMP"; exit 1; }

echo "[bootstrap] 执行安装/升级 ..."
sh "$PKG_DIR/install.sh" "$TARGET"
RC=$?
rm -rf "$TMP"
exit $RC

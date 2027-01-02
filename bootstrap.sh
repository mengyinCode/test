#!/bin/sh
# mcp-console 一次性安装/升级入口脚本（从 Git 拉取发布包并安装到本机）。
#
# 推荐用法（无需 curl，只用 git + tar；适用于 JupyterLab 等精简环境）：
#   git clone --depth 1 --branch release --single-branch https://github.com/mengyinCode/test.git /tmp/mc-release
#   sh /tmp/mc-release/bootstrap.sh
#
# 也可在能联网的单文件环境下直接执行（脚本会自行用 git 拉取 release 分支）：
#   sh bootstrap.sh [目标目录] [仓库地址]
#
# 环境变量：
#   TARGET          安装目标目录（默认 $HOME/mcp-console；已有部署则自动升级并保留 config.json）
#   REPO_URL        仓库地址（默认 https://github.com/mengyinCode/test.git）
#   RELEASE_BRANCH  发布分支（默认 release）
#   MC_SKIP_START   设为 1 时只安装不启动（调试用）
#
# 说明：
#   - 优先使用脚本同目录下已有的 mcp-console-latest.tar.gz（即已 git clone 过仓库）；
#   - 否则用 git clone --depth 1 --branch release 拉取发布包（不依赖 curl/wget）；
#   - 兼容 Linux/CentOS7、JupyterLab 精简镜像（只用 sh + git + tar）。
set -e

PKG_DIR_SELF=$(cd "$(dirname "$0")" && pwd)
TARGET="${1:-${TARGET:-./mcp-console}}"
# 相对路径按调用方当前目录解析（避免脚本内 cd 后漂移）
case "$TARGET" in
  /*) ;;
  *) TARGET="$(pwd)/$TARGET" ;;
esac
REPO_URL="${2:-${REPO_URL:-https://github.com/mengyinCode/test.git}}"
RELEASE_BRANCH="${RELEASE_BRANCH:-release}"
TMP="/tmp/mcp-console-release.$$"

echo "[bootstrap] 目标目录: $TARGET"

PKG_TGZ=""
# 1) 脚本同目录下已有发布包（git clone 仓库后直接运行）
if [ -f "$PKG_DIR_SELF/mcp-console-latest.tar.gz" ]; then
  PKG_TGZ="$PKG_DIR_SELF/mcp-console-latest.tar.gz"
  echo "[bootstrap] 使用本地发布包: $PKG_TGZ"
else
  # 2) 用 git 拉取 release 分支（不依赖 curl）
  command -v git >/dev/null 2>&1 || { echo "[bootstrap] 需要 git（或先手动把发布包放到脚本同目录）" >&2; exit 1; }
  command -v tar >/dev/null 2>&1 || { echo "[bootstrap] 需要 tar" >&2; exit 1; }
  echo "[bootstrap] 使用 git 拉取 release 分支: $REPO_URL (branch=$RELEASE_BRANCH)"
  rm -rf "$TMP" && mkdir -p "$TMP"
  if ! git clone --depth 1 --branch "$RELEASE_BRANCH" --single-branch "$REPO_URL" "$TMP/repo" 2>&1 | tail -5; then
    echo "[bootstrap] git clone 失败（请确认 git 可用且能访问 $REPO_URL）" >&2
    rm -rf "$TMP"; exit 1
  fi
  PKG_TGZ="$TMP/repo/mcp-console-latest.tar.gz"
  [ -f "$PKG_TGZ" ] || { echo "[bootstrap] 仓库中未找到 mcp-console-latest.tar.gz" >&2; rm -rf "$TMP"; exit 1; }
fi

echo "[bootstrap] 解压发布包 ..."
mkdir -p "$TMP/pkgextract"
tar xzf "$PKG_TGZ" -C "$TMP/pkgextract"
PKG_DIR=$(find "$TMP/pkgextract" -maxdepth 1 -type d -name "mcp-console" | head -1)
[ -d "$PKG_DIR" ] || { echo "[bootstrap] 发布包结构异常" >&2; rm -rf "$TMP"; exit 1; }

echo "[bootstrap] 执行安装/升级 ..."
sh "$PKG_DIR/install.sh" "$TARGET"
RC=$?
rm -rf "$TMP"
exit $RC

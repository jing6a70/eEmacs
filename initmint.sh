#!/usr/bin/env bash
# ~/.emacs.d/initmint.sh --- 新机器上的字体初始化
#
# 配置里 early-init.el 指定了:
#   混排等宽: Maple Mono NF CN(圆角编程字体; CJK 严格 2:1 拉丁宽, org 表格/终端
#             中英混排对齐; NF = 内置 Nerd Font 图标)
# 本脚本负责把它装上并刷新字体缓存; 装完重启 Emacs 即可.
#
# 安装渠道(按序尝试):
#   1. Arch 系:  paru -S maplemono-nf-cn-unhinted   (AUR, 需要交互输 sudo 密码)
#   2. 直接下载:  GitHub release zip, 解出基础字重装入 ~/.local/share/fonts
#      (默认走 gh-proxy.com 镜像; 直连没问题就 MIRROR_PREFIX= ./initmint.sh)
#
# 用法:  ./initmint.sh
#        ./initmint.sh --check    # 只检查, 不安装

set -euo pipefail

FONT_FAMILY="Maple Mono NF CN"
VERSION="7.9"
MIRROR_PREFIX="${MIRROR_PREFIX:-https://gh-proxy.com/}"
ZIP_URL="${MIRROR_PREFIX}https://github.com/subframe7536/maple-font/releases/download/v${VERSION}/MapleMono-NF-CN-unhinted.zip"

have_font() {
  fc-match "$FONT_FAMILY" 2>/dev/null | grep -qi "maple"
}

check_all() {
  if have_font; then
    echo "[ok]   $FONT_FAMILY -> $(fc-match "$FONT_FAMILY")"
    return 0
  fi
  echo "[miss] $FONT_FAMILY"
  return 1
}

install_via_aur() {
  command -v paru >/dev/null 2>&1 || return 1
  echo "==> paru -S --needed maplemono-nf-cn-unhinted"
  paru -S --needed maplemono-nf-cn-unhinted
}

install_via_download() {
  local dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"
  local tmp
  tmp="$(mktemp -d)"
  echo "==> 下载 Maple Mono NF CN v$VERSION 到 $dir"
  command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1 || { echo "需要 curl 或 wget" >&2; return 1; }
  command -v unzip >/dev/null 2>&1 || { echo "需要 unzip" >&2; return 1; }
  mkdir -p "$dir"
  if command -v curl >/dev/null 2>&1; then
    curl -fL "$ZIP_URL" -o "$tmp/maple.zip"
  else
    wget -O "$tmp/maple.zip" "$ZIP_URL"
  fi
  unzip -q "$tmp/maple.zip" -d "$tmp/x"
  # 只装基础字重(Regular/Bold/Italic/BoldItalic 及 Light), Normal* 是另一种风格, 不装
  find "$tmp/x" -name '*NF-CN*.ttf' ! -iname '*normal*' -exec cp -f {} "$dir/" \;
  rm -rf "$tmp"
}

case "${1:-}" in
  --check|-c)
    check_all
    exit $?
    ;;
  -h|--help)
    sed -n '2,17p' "$0"
    exit 0
    ;;
esac

if have_font; then
  echo "==> $FONT_FAMILY 已安装: $(fc-match "$FONT_FAMILY")"
else
  echo "==> 未检测到 $FONT_FAMILY, 开始安装"
  if ! install_via_aur; then
    install_via_download
  fi
  fc-cache -f >/dev/null 2>&1 || true
fi

echo
check_all || {
  echo
  echo "字体仍未生效: 确认 $FONT_FAMILY 已安装, 然后重启 Emacs."
  exit 1
}

echo
echo "完成. 重启 Emacs 让 early-init.el 里的字体设置生效."

#!/usr/bin/env bash
set -euo pipefail

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/xdg-runtime}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"

mkdir -p "$XDG_RUNTIME_DIR"
chmod 0700 "$XDG_RUNTIME_DIR"

# D-Bus が必要な場合に備えて起動（すでに動いている場合はスキップ）
if command -v dbus-daemon >/dev/null 2>&1 && ! pgrep -x dbus-daemon >/dev/null 2>&1; then
  mkdir -p /run/dbus
  dbus-daemon --system --fork || true
fi

# 仮想Waylandコンポジタ（Weston）をヘッドレス/RDPバックエンドで起動
weston --backend=rdp-backend.so --socket="$WAYLAND_DISPLAY" --no-config >/tmp/weston.log 2>&1 &
WESTON_PID=$!

# Waylandソケットが作成されるのを待機
for _ in $(seq 1 30); do
  if [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then
    break
  fi
  sleep 0.5
done

if [ ! -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then
  echo "ERROR: Wayland socket ($XDG_RUNTIME_DIR/$WAYLAND_DISPLAY) was not created."
  cat /tmp/weston.log || true
  exit 1
fi

# Waydroidコンテナサービス起動
service waydroid-container start || /usr/sbin/waydroid-container >/tmp/waydroid-container.log 2>&1 &
sleep 3

# セッション開始とフルUI起動
WAYLAND_DISPLAY="$WAYLAND_DISPLAY" XDG_RUNTIME_DIR="$XDG_RUNTIME_DIR" waydroid session start
WAYLAND_DISPLAY="$WAYLAND_DISPLAY" XDG_RUNTIME_DIR="$XDG_RUNTIME_DIR" waydroid show-full-ui >/tmp/waydroid-ui.log 2>&1 &

# ログをフォアグラウンドで追従
tail -n +1 -F /tmp/weston.log /tmp/waydroid-ui.log

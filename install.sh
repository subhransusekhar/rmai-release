#!/bin/sh
# Install rmai on a reMarkable 2 or Paper Pro (Move) over SSH (no build tools needed).
# Usage: ./install.sh [host] [config.env]
#   host        default root@10.11.99.1 (USB cable)
#   config.env  your settings (provider, key, model); copied to the tablet, never printed
set -e
HOST=${1:-root@10.11.99.1}
CFG=${2:-}
cd "$(dirname "$0")"
URL=https://github.com/subhransusekhar/rmai-release/releases/latest/download

ARCH=$(ssh "$HOST" uname -m)
case "$ARCH" in
  armv7l)  BIN=rmai ;;        # reMarkable 2
  aarch64) BIN=rmai-arm64 ;;  # Paper Pro, Paper Pro Move
  *) echo "unsupported tablet ($ARCH)"; exit 1 ;;
esac
if [ ! -f "$BIN" ]; then
  echo "downloading $BIN..."
  curl -fsSL -o "$BIN" "$URL/$BIN"
fi

ssh "$HOST" 'mkdir -p /home/root/rmai; systemctl stop rmai 2>/dev/null || true'
scp -q "$BIN" "$HOST":/home/root/rmai/rmai
if [ -n "$CFG" ]; then
  scp -q "$CFG" "$HOST":/home/root/rmai/config.env
elif ! ssh "$HOST" test -f /home/root/rmai/config.env; then
  scp -q deploy/config.env.example "$HOST":/home/root/rmai/config.env
  echo "NOTE: edit /home/root/rmai/config.env on the tablet with your provider, key and model"
fi
ssh "$HOST" 'chmod 755 /home/root/rmai/rmai; chmod 600 /home/root/rmai/config.env'

if [ "$ARCH" = armv7l ]; then
  scp -q deploy/rmai.service deploy/rmai-persist.service deploy/rmai-persist-check.service deploy/rmai-persist.timer "$HOST":/etc/systemd/system/
  scp -q deploy/persist.sh "$HOST":/home/root/rmai/persist.sh
  ssh "$HOST" 'chmod 755 /home/root/rmai/persist.sh; systemctl daemon-reload; systemctl enable --now rmai rmai-persist.service rmai-persist.timer'
else
  # Paper Pro: / is read-only and /etc is a RAM overlay, so the service is also written to the real root.
  scp -q deploy/rmai.service "$HOST":/home/root/rmai/rmai.service
  ssh "$HOST" 'set -e
    cp /home/root/rmai/rmai.service /etc/systemd/system/rmai.service
    mount -o remount,rw /
    mkdir -p /tmp/rmai-root; mount --bind / /tmp/rmai-root
    d=/tmp/rmai-root/etc/systemd/system
    cp /home/root/rmai/rmai.service $d/rmai.service
    mkdir -p $d/multi-user.target.wants; ln -sf ../rmai.service $d/multi-user.target.wants/rmai.service
    sync; umount /tmp/rmai-root; mount -o remount,ro /
    systemctl daemon-reload; systemctl enable --now rmai 2>/dev/null || systemctl start rmai'
fi
sleep 2
ssh "$HOST" 'systemctl is-active rmai; /home/root/rmai/rmai config | grep hardware'
echo "done: write a question on a page and tap the bottom-right corner"

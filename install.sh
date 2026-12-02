#!/bin/sh
# Install rmai on a reMarkable 2 over SSH (no build tools needed).
# Usage: ./install.sh [host] [config.env]
#   host        default root@10.11.99.1 (USB cable)
#   config.env  your settings (provider, key, model); copied to the tablet, never printed
set -e
HOST=${1:-root@10.11.99.1}
CFG=${2:-}
cd "$(dirname "$0")"
if [ ! -f rmai ]; then
  echo "downloading rmai binary..."
  curl -fsSL -o rmai https://github.com/subhransusekhar/rmai-release/releases/latest/download/rmai
fi
ssh "$HOST" 'mkdir -p /home/root/rmai; systemctl stop rmai 2>/dev/null || true'
scp -q rmai "$HOST":/home/root/rmai/rmai
scp -q deploy/rmai.service deploy/rmai-persist.service deploy/rmai-persist-check.service deploy/rmai-persist.timer "$HOST":/etc/systemd/system/
scp -q deploy/persist.sh "$HOST":/home/root/rmai/persist.sh
if [ -n "$CFG" ]; then
  scp -q "$CFG" "$HOST":/home/root/rmai/config.env
elif ! ssh "$HOST" test -f /home/root/rmai/config.env; then
  scp -q deploy/config.env.example "$HOST":/home/root/rmai/config.env
  echo "NOTE: edit /home/root/rmai/config.env on the tablet with your provider, key and model"
fi
ssh "$HOST" 'chmod 755 /home/root/rmai/rmai /home/root/rmai/persist.sh; chmod 600 /home/root/rmai/config.env; systemctl daemon-reload; systemctl enable --now rmai rmai-persist.service rmai-persist.timer; sleep 1; systemctl is-active rmai'
echo "done: write a question on a page and tap the top-right corner"

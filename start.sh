#!/data/data/com.termux/files/usr/bin/bash
# Usage: bash start.sh PHONE_USB_IP [SIZE_IN_GB]
# Shares a disk image on this phone with a PC over USB tethering (iSCSI). No root.
set -eu
IP="${1:-}"
GB="${2:-64}"
if ! [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ && "$GB" =~ ^[1-9][0-9]*$ ]]; then
  echo "Usage: bash start.sh PHONE_USB_IP [SIZE_IN_GB]"
  echo "PHONE_USB_IP = 'Default Gateway' of the USB adapter in ipconfig on the PC"
  exit 1
fi
APP="$(cd "$(dirname "$0")" && pwd)"
DATA="$HOME/phonedisk-data"
IMG="$DATA/disk.img"
mkdir -p "$DATA/.gotgt"

if [ -f "$IMG" ]; then
  echo "Using existing disk (size is not changed): $IMG"
else
  FREE=$(df -Pk "$DATA" | awk 'NR==2 {print int($4/1048576)}')
  if [ "$GB" -gt $((FREE - 5)) ]; then
    echo "Only ${FREE} GB free. Choose a size at least 5 GB smaller than that."
    exit 1
  fi
  truncate -s "${GB}G" "$IMG"
  echo "Created ${GB} GB disk: $IMG"
fi

cat > "$DATA/.gotgt/config.json" <<CFG
{"storages":[{"deviceID":1000,"path":"file:$IMG","online":true,"thinProvisioning":false,"blockShift":9}],
"iscsiportals":[{"id":0,"portal":"$IP:3260"}],
"iscsitargets":{"iqn.2026-12.local.phonedisk:disk0":{"tpgts":{"1":[0]},"luns":{"0":1000}}}}
CFG

chmod +x "$APP/gotgt"
if command -v termux-wake-lock >/dev/null; then termux-wake-lock; fi
echo "Running. On the PC, Quick Connect to $IP. Press Ctrl+C here only after disconnecting on the PC."
HOME="$DATA" GOTGT_LISTEN="$IP" exec "$APP/gotgt" daemon --log warn

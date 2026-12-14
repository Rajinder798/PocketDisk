#!/data/data/com.termux/files/usr/bin/bash
# Usage: bash auto.sh [SIZE_IN_GB]   Finds the USB tethering address and starts the server.
IP=$(ifconfig 2>/dev/null | grep -A1 -E '^(rndis|ncm|usb)' | awk '/inet /{print $2; exit}')
[ -n "$IP" ] || { echo "Turn on USB tethering first (needs: pkg install net-tools)"; exit 1; }
echo "Phone IP: $IP"
exec bash "$(dirname "$0")/start.sh" "$IP" "${1:-64}"

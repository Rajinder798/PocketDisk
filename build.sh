#!/usr/bin/env bash
# Builds the Android (arm64) server. Needs git and Go 1.24+.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf _build
git clone -q https://github.com/gostor/gotgt _build
git -C _build checkout -q 7f708d0cf94501c169846651ecf14812356eb96f
patch -d _build -p1 < changes.patch
(cd _build && CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -ldflags='-s -w' -o ../gotgt .)
rm -f pocketdisk.zip
mkdir -p _build/out/pocketdisk
cp gotgt start.sh auto.sh LICENSE NOTICE changes.patch _build/out/pocketdisk/
(cd _build/out && zip -qr ../../pocketdisk.zip pocketdisk)
echo "Built pocketdisk.zip"

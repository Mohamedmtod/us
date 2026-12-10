#!/usr/bin/env bash
# Captures a named screenshot from an ADB-connected device and prints its SHA-256 hash.
# Usage: ./tool/capture_round.sh <device_serial> <output_name_without_ext>
set -euo pipefail

SERIAL="${1:?device serial required}"
NAME="${2:?screenshot name required}"
OUT_DIR="build/.tmp/shots"
mkdir -p "$OUT_DIR"

adb -s "$SERIAL" shell screencap -p "/sdcard/shot_${NAME}.png"
adb -s "$SERIAL" pull "/sdcard/shot_${NAME}.png" "${OUT_DIR}/${NAME}.png" >/dev/null
adb -s "$SERIAL" shell rm -f "/sdcard/shot_${NAME}.png"

HASH="$(sha256sum "${OUT_DIR}/${NAME}.png" | awk '{print $1}')"
echo "${NAME}.png sha256: ${HASH}"

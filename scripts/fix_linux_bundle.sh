#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE_DIR="${1:-$ROOT_DIR/build/linux/x64/release/bundle}"
LIB_DIR="$BUNDLE_DIR/lib"
FFMPEGKIT_LIB="$LIB_DIR/libffmpegkit.so"
VDPAU_DST="$LIB_DIR/libvdpau.so.1"

if [[ ! -f "$FFMPEGKIT_LIB" ]]; then
  echo "Missing $FFMPEGKIT_LIB" >&2
  exit 1
fi

if ! command -v patchelf >/dev/null 2>&1; then
  echo "patchelf is required. Install it first." >&2
  exit 1
fi

VDPAU_SRC="$(readlink -f /usr/lib/x86_64-linux-gnu/libvdpau.so.1 2>/dev/null || true)"
if [[ -n "$VDPAU_SRC" && -f "$VDPAU_SRC" ]]; then
  cp -f "$VDPAU_SRC" "$VDPAU_DST"
fi

patchelf --set-rpath '$ORIGIN' "$FFMPEGKIT_LIB"

echo "Patched bundle:"
echo "  $FFMPEGKIT_LIB"
if [[ -f "$VDPAU_DST" ]]; then
  echo "  $VDPAU_DST"
fi

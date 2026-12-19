#!/usr/bin/env bash
# Fast standalone unit tests for high-risk non-UI core logic; never launches the app or touches kkPaw defaults.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHECK_DIR="$(mktemp -d)"
trap 'rm -rf "$CHECK_DIR"' EXIT

HOST_ARCH="$(uname -m)"
case "$HOST_ARCH" in
    arm64|aarch64) TARGET_ARCH="arm64" ;;
    x86_64)        TARGET_ARCH="x86_64" ;;
    *)
        echo "[ERROR] Unsupported host architecture: $HOST_ARCH" >&2
        exit 1
        ;;
esac

SWIFT_SOURCES=(
    "$ROOT/Sources/KeyMap.swift"
    "$ROOT/Sources/L10n.swift"
    "$ROOT/Sources/MusicDetector.swift"
    "$ROOT/Sources/InputEngine.swift"
    "$ROOT/Sources/KeySound.swift"
    "$ROOT/Sources/CatPhysics.swift"
    "$ROOT/Sources/DuoEngine.swift"
    "$ROOT/Sources/ChristmasFestival.swift"
    "$ROOT/Sources/NightCompanion.swift"
    "$ROOT/Sources/CoatPatterns.swift"
    "$ROOT/Sources/CustomCoatPatterns.swift"
    "$ROOT/Sources/UpdateManager.swift"
    "$ROOT/Sources/HotkeyManager.swift"
    "$ROOT/tests/core-logic/main.swift"
)

swiftc \
    -swift-version 5 \
    -target "${TARGET_ARCH}-apple-macos11.0" \
    -module-cache-path "$CHECK_DIR/cache" \
    "${SWIFT_SOURCES[@]}" \
    -o "$CHECK_DIR/check-core-logic" \
    -framework AppKit \
    -framework AVFoundation \
    -framework Carbon \
    -framework CoreAudio \
    -framework CoreGraphics \
    -framework QuartzCore \
    -framework IOKit \
    -framework ApplicationServices \
    -framework Security

"$CHECK_DIR/check-core-logic"
"$CHECK_DIR/check-core-logic" --hotkey-negative
"$CHECK_DIR/check-core-logic" --hotkey-overflow

"$CHECK_DIR/check-core-logic" --existing-preferences

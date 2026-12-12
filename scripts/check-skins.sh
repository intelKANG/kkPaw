#!/usr/bin/env bash
# Native renderer regression and companion action sheets; never launches the app or changes kkPaw settings.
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

python3 "$ROOT/scripts/generate-coat-patterns.py" --check

python3 - "$ROOT" "$CHECK_DIR" <<'PY'
from pathlib import Path
import subprocess, sys

root, out = map(Path, sys.argv[1:])

# Allow tests to configure physics pose values directly and keep UserDefaults isolated to an ephemeral suite.
physics = (root / 'Sources/CatPhysics.swift').read_text().replace('private(set) ', '')
(out / 'CatPhysics.swift').write_text(physics)

# Keep CatRenderer name intact so all extension CatRenderer files compile cleanly, and expose projectHead3D.
current = (root / 'Sources/CatRenderer.swift').read_text()
current = current.replace('private static func projectHead3D', 'static func projectHead3D')
current += '\ntypealias CurrentRenderer = CatRenderer\n'
(out / 'CatRenderer.swift').write_text(current)

baseline = 'e30e0c15209939d1aee4f2692c8e9e422050fb1b'
patterns = subprocess.check_output(
    ['git', '-C', str(root), 'show', baseline + ':Sources/CoatPatterns.swift'],
    text=True,
)
(out / 'BaselinePatterns.swift').write_text(
    patterns.replace('CoatPatterns', 'BaselinePatterns').replace('CoatMark', 'BaselineMark')
)
PY

swiftc \
    -swift-version 5 \
    -target "${TARGET_ARCH}-apple-macos11.0" \
    -module-cache-path "$CHECK_DIR/cache" \
    "$CHECK_DIR/BaselinePatterns.swift" \
    "$ROOT/Sources/KeyMap.swift" \
    "$ROOT/Sources/L10n.swift" \
    "$ROOT/Sources/MusicDetector.swift" \
    "$ROOT/Sources/InputEngine.swift" \
    "$ROOT/Sources/KeySound.swift" \
    "$CHECK_DIR/CatPhysics.swift" \
    "$ROOT/Sources/DuoEngine.swift" \
    "$ROOT/Sources/ChristmasFestival.swift" \
    "$ROOT/Sources/NightCompanion.swift" \
    "$ROOT/Sources/CoatPatterns.swift" \
    "$ROOT/Sources/CustomCoatPatterns.swift" \
    "$CHECK_DIR/CatRenderer.swift" \
    "$ROOT/Sources/CatWardrobeRenderer.swift" \
    "$ROOT/Sources/DeskRenderer.swift" \
    "$ROOT/Sources/CatSpecialPoses.swift" \
    "$ROOT/Sources/CatStretchPose.swift" \
    "$ROOT/Sources/CatSleepPoses.swift" \
    "$ROOT/tests/skins/main.swift" \
    -o "$CHECK_DIR/check-skins" \
    -framework AppKit \
    -framework AVFoundation \
    -framework Carbon \
    -framework CoreAudio \
    -framework CoreGraphics \
    -framework QuartzCore \
    -framework IOKit \
    -framework ApplicationServices

"$CHECK_DIR/check-skins" "${1:-$CHECK_DIR}"

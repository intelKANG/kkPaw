#!/usr/bin/env bash
# macOS pixel regression for eyelid closure across all companions and eye themes; no app is launched.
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

python3 - "$ROOT" "$CHECK_DIR" <<'PY'
from pathlib import Path
import re, subprocess, sys

root, out = map(Path, sys.argv[1:])

physics = (root / 'Sources/CatPhysics.swift').read_text()
a = physics.index('        let petClose', physics.index('var effectiveEyeClosure'))
b = physics.index('\n    }', a)
(out / 'CatPhysics.swift').write_text(physics[:a] + '        return testEyeClosure' + physics[b:])

# Current renderer stays named CatRenderer so all extension CatRenderer files compile cleanly.
current = (root / 'Sources/CatRenderer.swift').read_text()
current = current.replace('private static func drawEye3D', 'static func drawEye3D')
current += '\ntypealias FixedRenderer = CatRenderer\n'
(out / 'CatRenderer.swift').write_text(current)

# Historical upstream renderer before the eyelid-closure fix (for defect reproduction).
original = subprocess.check_output(
    ['git', '-C', str(root), 'show', '073bc6d97c76a99db72a0eb103a2bd3245fe1ab1:Sources/CatRenderer.swift'],
    text=True,
)
original = (
    original
    .replace('enum CatRenderer {', 'enum OriginalRenderer {')
    .replace('private static func drawEye3D', 'static func drawEye3D')
    .replace('CatHitZone', 'OriginalCatHitZone')
)
# Add default branches to historical 3-case KeyboardTheme switches so OriginalRenderer compiles with modern KeyboardTheme.
original = re.sub(
    r'(case \.retroCream:\n(?:[^\n]*\n){1,5})(\s*\})',
    r'\1        default:\n            break\n\2',
    original,
)
# Ensure any switch returning values on KeyboardTheme also has a default if break wasn't valid.
# Replace broken `default:\n            break` inside functions that initialize let bindings by falling back to classicMilk.
lines = original.splitlines(keepends=True)
patched = []
i = 0
while i < len(lines):
    line = lines[i]
    if 'switch theme {' in line:
        # Collect switch block up to matching indent closing brace
        indent = line[:len(line) - len(line.lstrip())]
        block = [line]
        i += 1
        while i < len(lines):
            block.append(lines[i])
            if lines[i].startswith(indent + '}') and lines[i].strip() == '}':
                i += 1
                break
            i += 1
        text = ''.join(block)
        # Remove our earlier regex default: break if present and replace with case .classicMilk fallback or default
        text = text.replace('        default:\n            break\n', '')
        # Turn `case .classicMilk:` into `case .classicMilk, _: ` won't work in Swift; instead duplicate classicMilk body as default:
        m = re.search(r'([ \t]+)case \.classicMilk:\n((?:(?!\1case |\1\}).*\n)+)', text)
        if m and 'default:' not in text:
            c_indent, body = m.group(1), m.group(2)
            text = text[:-len(indent + '}\n')] + f'{c_indent}default:\n{body}' + indent + '}\n'
        patched.append(text)
    else:
        patched.append(line)
        i += 1

(out / 'OriginalRenderer.swift').write_text(''.join(patched))
PY

swiftc \
    -swift-version 5 \
    -target "${TARGET_ARCH}-apple-macos11.0" \
    -module-cache-path "$CHECK_DIR/cache" \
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
    "$CHECK_DIR/OriginalRenderer.swift" \
    "$ROOT/tests/eye-closure/main.swift" \
    -o "$CHECK_DIR/check" \
    -framework AppKit \
    -framework AVFoundation \
    -framework Carbon \
    -framework CoreAudio \
    -framework CoreGraphics \
    -framework QuartzCore \
    -framework IOKit \
    -framework ApplicationServices

"$CHECK_DIR/check"

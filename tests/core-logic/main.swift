import AppKit
import Carbon.HIToolbox
import CoreGraphics
import Foundation

private func check(_ condition: @autoclosure () -> Bool, _ message: String, file: StaticString = #file, line: UInt = #line) {
    if !condition() {
        fputs("FAIL [\(file):\(line)]: \(message)\n", stderr)
        exit(1)
    }
}

private let hotkeyEnabledKey = "toggleVisibilityHotkeyEnabled"
private let hotkeyKeyCodeKey = "toggleVisibilityHotkeyKeyCode"
private let hotkeyModifiersKey = "toggleVisibilityHotkeyModifiers"

private func cleanupHotkeyDefaults() {
    let d = UserDefaults.standard
    d.removeObject(forKey: hotkeyEnabledKey)
    d.removeObject(forKey: hotkeyKeyCodeKey)
    d.removeObject(forKey: hotkeyModifiersKey)
}

let args = CommandLine.arguments

if args.contains("--existing-preferences") {
    let d = UserDefaults.standard
    let values = ["kkPaw.AutoHideFullscreen", "kkPaw.ChristmasMode",
                  "kkPaw.MigratedAutoHideFullscreenDefaultV1", "kkPaw.MigratedChristmasModeToAutoV1"]
    for key in values { d.removeObject(forKey: key) }
    d.set(false, forKey: values[0])
    d.set("off", forKey: values[1])
    let settings = CatSettings.shared
    let saved = !settings.autoHideFullscreen && settings.christmasMode == .off
    for key in values { d.removeObject(forKey: key) }
    check(saved, "First launch after upgrade overwrote explicit choices")
    print("PASS: Explicit preferences survive migration")
    exit(0)
}

if args.contains("--hotkey-negative") {
    let d = UserDefaults.standard
    d.set(true, forKey: hotkeyEnabledKey)
    d.set(-42, forKey: hotkeyKeyCodeKey)
    d.set(NSEvent.ModifierFlags([.control, .option]).rawValue, forKey: hotkeyModifiersKey)
    let combo = HotkeyManager.shared.currentHotkey
    cleanupHotkeyDefaults()
    check(combo != nil, "HotkeyManager returned nil for negative keyCode instead of fallback")
    check(
        combo?.keyCode == HotkeyCombo.defaultToggleVisibility.keyCode,
        "Expected fallback keyCode \(HotkeyCombo.defaultToggleVisibility.keyCode), got \(String(describing: combo?.keyCode))"
    )
    print("PASS: HotkeyManager safely falls back on negative UserDefaults keyCode")
    exit(0)
}

if args.contains("--hotkey-overflow") {
    let d = UserDefaults.standard
    d.set(true, forKey: hotkeyEnabledKey)
    d.set(Int(UInt16.max) + 99, forKey: hotkeyKeyCodeKey)
    d.set(NSEvent.ModifierFlags([.control, .option]).rawValue, forKey: hotkeyModifiersKey)
    let combo = HotkeyManager.shared.currentHotkey
    cleanupHotkeyDefaults()
    check(combo != nil, "HotkeyManager returned nil for overflow keyCode instead of fallback")
    check(
        combo?.keyCode == HotkeyCombo.defaultToggleVisibility.keyCode,
        "Expected fallback keyCode \(HotkeyCombo.defaultToggleVisibility.keyCode), got \(String(describing: combo?.keyCode))"
    )
    print("PASS: HotkeyManager safely falls back on overflow UserDefaults keyCode")
    exit(0)
}

// 1. KeyMap: every PhysicalKey.allCases resolves to a valid visual keycap; CGKeyCode 65 -> .period.
do {
    for key in PhysicalKey.allCases {
        let visual = key.visualKey
        check(
            KeyboardLayout.lookup[visual] != nil,
            "PhysicalKey.\(key) mapped to visualKey .\(visual) which is missing from KeyboardLayout.lookup"
        )
    }
    check(PhysicalKey.fromCGKeyCode(65) == .period, "Expected fromCGKeyCode(65) == .period, got \(String(describing: PhysicalKey.fromCGKeyCode(65)))")
    print("PASS: KeyMap covers all \(PhysicalKey.allCases.count) physical keys and maps CGKeyCode 65 to .period")
}

// 2. HolidayCalendar: non-Gregorian calendars still resolve Dec 20-27 & Dec 24-25 in Gregorian.
do {
    var greg = Calendar(identifier: .gregorian)
    greg.timeZone = .autoupdatingCurrent

    let dec20 = greg.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 12))!
    let dec24 = greg.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 12))!
    let dec25 = greg.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12))!
    let dec27 = greg.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 12))!
    let dec28 = greg.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 12))!
    let jul10 = greg.date(from: DateComponents(year: 2026, month: 7, day: 10, hour: 12))!

    let nonGregorianCalendars = [
        Calendar(identifier: .japanese),
        Calendar(identifier: .islamicCivil),
        Calendar(identifier: .buddhist),
    ]
    for cal in nonGregorianCalendars {
        check(HolidayCalendar.isWithinChristmasWindow(dec20, calendar: cal), "Dec 20 should be inside window under \(cal.identifier)")
        check(HolidayCalendar.isWithinChristmasWindow(dec24, calendar: cal), "Dec 24 should be inside window under \(cal.identifier)")
        check(HolidayCalendar.isWithinChristmasWindow(dec27, calendar: cal), "Dec 27 should be inside window under \(cal.identifier)")
        check(!HolidayCalendar.isWithinChristmasWindow(dec28, calendar: cal), "Dec 28 should be outside window under \(cal.identifier)")
        check(!HolidayCalendar.isWithinChristmasWindow(jul10, calendar: cal), "Jul 10 should be outside window under \(cal.identifier)")
        check(HolidayCalendar.isChristmasEveOrDay(dec24, calendar: cal), "Dec 24 should be Eve/Day under \(cal.identifier)")
        check(HolidayCalendar.isChristmasEveOrDay(dec25, calendar: cal), "Dec 25 should be Eve/Day under \(cal.identifier)")
        check(!HolidayCalendar.isChristmasEveOrDay(dec20, calendar: cal), "Dec 20 should not be Eve/Day under \(cal.identifier)")
        check(HolidayCalendar.isChristmasActive(mode: .auto, now: dec24, calendar: cal), "Auto mode should activate on Dec 24 under \(cal.identifier)")
    }
    print("PASS: HolidayCalendar resolves Gregorian Dec 20-27 under Japanese, IslamicCivil, and Buddhist calendars")
}

// 3. CatSettings & CatPhysics: scale clamping, NaN/negative dt safety, sparkle cap, wakeGently(allowWakeStretch: false).
do {
    let settings = CatSettings.shared
    let originalScale = settings.scale
    defer {
        settings.setScale(originalScale, persist: false)
    }

    settings.scale = 0.05
    check(abs(settings.scale - 0.40) < 1e-6, "Expected lower clamp 0.40, got \(settings.scale)")

    settings.scale = 9.99
    check(abs(settings.scale - 2.50) < 1e-6, "Expected upper clamp 2.50, got \(settings.scale)")

    settings.scale = .nan
    check(settings.scale.isFinite && settings.scale >= 0.40 && settings.scale <= 2.50, "NaN scale poisoned CatSettings.scale: \(settings.scale)")

    settings.scale = .infinity
    check(settings.scale.isFinite && settings.scale >= 0.40 && settings.scale <= 2.50, "+Inf scale poisoned CatSettings.scale: \(settings.scale)")

    settings.scale = -.infinity
    check(settings.scale.isFinite && settings.scale >= 0.40 && settings.scale <= 2.50, "-Inf scale poisoned CatSettings.scale: \(settings.scale)")

    settings.setScale(1.25, persist: false)
    check(abs(settings.scale - 1.25) < 1e-6, "setScale(1.25, persist: false) failed: \(settings.scale)")
    settings.setScale(.nan, persist: false)
    check(settings.scale.isFinite && settings.scale >= 0.40 && settings.scale <= 2.50, "setScale(.nan, persist: false) failed: \(settings.scale)")

    // CatPhysics step(dt:) finite/non-negative guard
    let p = CatPhysics()
    let frame = CGRect(x: 0, y: 0, width: 360, height: 320)
    p.step(dt: 1.0 / 60.0, windowFrameInScreen: frame, pollGlobalMouse: false)
    p.step(dt: .nan, windowFrameInScreen: frame, pollGlobalMouse: false)
    p.step(dt: -0.5, windowFrameInScreen: frame, pollGlobalMouse: false)
    p.step(dt: .infinity, windowFrameInScreen: frame, pollGlobalMouse: false)
    p.step(dt: -.infinity, windowFrameInScreen: frame, pollGlobalMouse: false)
    check(p.headYaw.value.isFinite && p.headYaw.velocity.isFinite, "headYaw poisoned by invalid dt")
    check(p.headPitch.value.isFinite && p.headPitch.velocity.isFinite, "headPitch poisoned by invalid dt")
    check(p.bodySquash.value.isFinite && p.bodySquash.velocity.isFinite, "bodySquash poisoned by invalid dt")
    check(p.leftPaw.x.value.isFinite && p.leftPaw.y.value.isFinite, "leftPaw poisoned by invalid dt")
    check(p.rightPaw.x.value.isFinite && p.rightPaw.y.value.isFinite, "rightPaw poisoned by invalid dt")
    check(p.lieIntensity.value.isFinite, "lieIntensity poisoned by invalid dt")

    // Sparkles capped <= 24
    let sp = CatPhysics()
    var t: CFTimeInterval = 100.0
    for _ in 0..<40 {
        sp.triggerSoloPlayInteraction()
        sp.registerPetStroke(canvasPoint: CGPoint(x: 184, y: 120), delta: 24, isHead: true, at: t)
        t += 0.04
        check(sp.sparkles.count <= 24, "sparkles exceeded cap 24: \(sp.sparkles.count)")
    }
    check(!sp.sparkles.isEmpty && sp.sparkles.count <= 24, "Expected 1...24 sparkles, got \(sp.sparkles.count)")

    // wakeGently(allowWakeStretch: false) must not start wakeStretchTimer
    let wp = CatPhysics()
    wp.lieIntensity.value = 1.0
    wp.wakeGently(allowWakeStretch: false)
    check(wp.wakeStretchTimer == 0, "wakeGently(allowWakeStretch: false) started wakeStretchTimer=\(wp.wakeStretchTimer)")

    // wakeGently(allowWakeStretch: true) still starts wakeStretchTimer from deep nap
    let wp2 = CatPhysics()
    wp2.lieIntensity.value = 1.0
    wp2.wakeGently(allowWakeStretch: true)
    check(wp2.wakeStretchTimer > 0, "wakeGently(allowWakeStretch: true) did not start wakeStretchTimer from deep nap")

    print("PASS: CatSettings scale clamping, CatPhysics dt guard, sparkle cap (<=24), and wakeGently(allowWakeStretch:)")
}

// 4. UpdateManager: SemVer prerelease < stable & HTTPS/GitHub URL allowlist.
do {
    check(UpdateManager.isVersion("1.4.0", newerThan: "1.4.0-beta.1"), "1.4.0 should be newer than 1.4.0-beta.1")
    check(!UpdateManager.isVersion("1.4.0-beta.1", newerThan: "1.4.0"), "1.4.0-beta.1 must NOT be newer than 1.4.0")
    check(UpdateManager.isVersion("1.4.0-beta.2", newerThan: "1.4.0-beta.1"), "1.4.0-beta.2 should be newer than 1.4.0-beta.1")
    check(UpdateManager.isVersion("1.4.0-rc.1", newerThan: "1.4.0-beta.2"), "1.4.0-rc.1 should be newer than 1.4.0-beta.2")
    check(UpdateManager.isVersion("v1.8.3", newerThan: "1.8.2"), "v1.8.3 should be newer than 1.8.2")
    check(!UpdateManager.isVersion("1.8.2", newerThan: "1.8.2"), "1.8.2 must not be newer than 1.8.2")

    let allowed = [
        "https://github.com/intelKANG/kkPaw/releases/latest",
        "https://objects.githubusercontent.com/github-production-release-asset/kkPaw.dmg",
        "https://release-assets.githubusercontent.com/github-production-release-asset/kkPaw.dmg",
    ]
    for s in allowed {
        let u = URL(string: s)!
        check(UpdateManager.isAllowedGitHubURL(u), "Expected URL to be allowed: \(s)")
    }

    let rejected = [
        "http://github.com/intelKANG/kkPaw/releases/latest",
        "file:///Applications/kkPaw.app",
        "https://evil.example.com/kkPaw.dmg",
        "https://github.com.evil.com/intelKANG/kkPaw.dmg",
        "ftp://github.com/intelKANG/kkPaw.dmg",
    ]
    for s in rejected {
        let u = URL(string: s)!
        check(!UpdateManager.isAllowedGitHubURL(u), "Expected URL to be rejected: \(s)")
    }
    print("PASS: UpdateManager SemVer prerelease ordering and HTTPS/GitHub URL allowlist")
}

// 5. CoatPatterns: verify custom coats remain intact alongside generated coats.
do {
    let patternedCoats: [CatCoatTheme] = [
        .shorthair, .orangeWhite, .silverShaded, .silverWuhua, .tabbyMittens,
        .tabbyNaonao, .exoticMimi, .chinchillaYige, .munchkinDobby,
        .goldenDatou, .ragdollTagore, .blueWhiteGougou, .devonRex
    ]
    for coat in patternedCoats {
        check(!CoatPatterns.marks(for: coat).isEmpty, "CoatPatterns.marks(for: .\(coat)) is unexpectedly empty")
    }
    print("PASS: CoatPatterns.marks(for:) returns non-empty artwork for all \(patternedCoats.count) patterned companions")
}

print("ALL CORE-LOGIC CHECKS PASSED")

do {
    let app = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: app) }
    try FileManager.default.createDirectory(at: app.appendingPathComponent("Contents"), withIntermediateDirectories: true)
    let raw = try PropertyListSerialization.data(fromPropertyList: ["CFBundleShortVersionString":"2.1.0"], format: .xml, options: 0)
    try raw.write(to: app.appendingPathComponent("Contents/Info.plist"))
    check(UpdateManager.matchesRelease("kkPaw-v2.1.0", app: app), "Matching update rejected")
    check(!UpdateManager.matchesRelease("2.2.0", app: app), "Old app accepted for new release")
    check(UpdateManager.completionAction(silent: true, restart: false) == .deferUntilNextLaunch, "Unexpected restart")
    check(UpdateManager.completionAction(silent: true, restart: true) == .restart, "Restart skipped")
    check(UpdateManager.completionAction(silent: false, restart: false) == .ask, "Manual prompt skipped")
    print("PASS: Update payload and restart preferences")
}

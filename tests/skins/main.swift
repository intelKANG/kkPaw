import AppKit
import CoreGraphics

let output = URL(fileURLWithPath: CommandLine.arguments[1])
try! FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func configureDeterministicSettings(
    coat: CatCoatTheme,
    eye: EyeColorTheme,
    showKeyLegends: Bool = false,
    duoMode: Bool = false,
    hat: CatHat = .none,
    accessory: CatAccessory = .none
) {
    let s = CatSettings.shared
    s.duoMode = duoMode
    s.coatTheme = coat
    s.eyeTheme = eye
    s.hat = hat
    s.accessory = accessory
    s.keyboardTheme = .classicMilk
    s.showKeyLegends = showKeyLegends
    s.showKeyBadges = false
    s.keyboardMarquee = false
    s.flipHorizontal = false
    s.isEditMode = false
    s.christmasMode = .off
    s.pointerPadMode = .mouse
    s.setScale(1.0, persist: false)
}

func frame(
    _ coat: CatCoatTheme,
    _ eye: EyeColorTheme,
    _ state: Int,
    _ pose: Int = 0,
    showKeyLegends: Bool = false
) -> CGContext {
    let p = CatPhysics()
    p.applySettingsCoat(coat)
    switch state {
    case 1:
        p.headYaw.value = -1; p.headPitch.value = -0.65; p.headTilt.value = -0.13
    case 2:
        p.headYaw.value = 1; p.headPitch.value = 0.65; p.headTilt.value = 0.13
    case 11:
        p.headYaw.value = CGFloat(pose % 3 - 1)
        p.headPitch.value = CGFloat(pose / 3 - 1)
    case 10:
        p.headYaw.value = 1; p.headPitch.value = 1; p.headTilt.value = 0.07
        p.eyeGaze.x.value = 0.88; p.eyeGaze.y.value = 0.85
    case 3:
        p.leftPaw.x.value = 78; p.leftPaw.y.value = 252; p.leftPawOnMouse = true
        p.rightPaw.x.value = 240; p.rightPaw.y.value = 268; p.rightPawTyping = true
        p.hindFootActive.value = 1; p.hindFoot.x.value = 164; p.hindFoot.y.value = 270
        p.bodyTilt.value = 0.12; p.bodySquash.value = 0.90; p.tailPhase = 2
    case 8, 9:
        p.headYaw.value = -0.65; p.headPitch.value = 0.2; p.headTilt.value = -0.08
        if pose > 0 {
            p.headYaw.value = pose % 2 == 0 ? -1 : 1
            p.headPitch.value = pose % 4 < 2 ? -1 : 1
            p.headTilt.value = pose % 2 == 0 ? -0.18 : 0.18
            p.bodyTilt.value = pose % 2 == 0 ? -0.15 : 0.15
            p.bodySquash.value = pose % 4 < 2 ? 0.85 : 1.08
            p.headOffsetY.value = 14
        }
        if state == 8 {
            p.leftPaw.x.value = 78; p.leftPaw.y.value = 252; p.leftPawOnMouse = true
            if pose > 3 {
                p.rightPaw.x.value = 240; p.rightPaw.y.value = 262; p.rightPawTyping = true
            }
        }
    case 4:
        p.sleepiness = 1; p.earFold.value = 0.25
    case 5:
        p.petHeadIntensity = 0.8; p.earFold.value = 0.6
    case 6:
        p.petBodyIntensity = 0.8
    case 7:
        p.huntIntensity.value = 1; p.pupilScale.value = 1.12; p.eyeGaze.x.value = 0.7; p.eyeGaze.y.value = -0.4
    default:
        break
    }
    configureDeterministicSettings(coat: coat, eye: eye, showKeyLegends: showKeyLegends)
    let ctx = CGContext(
        data: nil,
        width: 720,
        height: 640,
        bitsPerComponent: 8,
        bytesPerRow: 720 * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.translateBy(x: 0, y: 640)
    ctx.scaleBy(x: 2, y: -2)
    CurrentRenderer.draw(in: ctx, physics: p, showPermissionPill: false)
    return ctx
}

func pixels(_ c: CGContext) -> [UInt8] {
    Array(UnsafeBufferPointer(start: c.data!.assumingMemoryBound(to: UInt8.self), count: c.width * c.height * 4))
}

func save(_ c: CGContext, _ name: String) {
    let rep = NSBitmapImageRep(cgImage: c.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(name))
}

// 1. Render all 15 companions across representative states and verify non-empty artwork.
var renderedCount = 0
for coat in CatCoatTheme.allCases {
    for state in [0, 1, 3, 4, 5, 7] {
        let c = frame(coat, .referenceHazel, state)
        precondition(pixels(c).filter { $0 != 0 }.count > 10000, "Empty render for \(coat) state \(state)")
        renderedCount += 1
    }
}
for (name, coat) in [("shorthair", CatCoatTheme.shorthair), ("orangeWhite", .orangeWhite)] {
    for state in 0..<8 {
        save(frame(coat, .referenceHazel, state), "\(name)-\(state).png")
    }
}
for (name, coat) in [("black", CatCoatTheme.classicBlack), ("siamese", .siamese), ("silverShaded", .silverShaded)] {
    save(frame(coat, coat == .siamese ? .siameseBlue : .neonChartreuse, 0), name + ".png")
}
print("PASS: rendered \(renderedCount) non-empty frames across all \(CatCoatTheme.allCases.count) companions")

// 2. Reaching arms must not intrude on face pixels across all companions.
for coat in CatCoatTheme.allCases {
    let active = pixels(frame(coat, .warmAmber, 8))
    let idle = pixels(frame(coat, .warmAmber, 9))
    for y in 160..<316 {
        for x in 240..<490 {
            let i = (y * 720 + x) * 4
            precondition(Array(active[i..<i + 4]) == Array(idle[i..<i + 4]), "Reaching arm changes face pixels: \(coat)")
        }
    }
}
print("PASS: reaching arms leave the face unchanged across all \(CatCoatTheme.allCases.count) skins")

// 3. Extreme turn/tilt/squash poses preserve face pixels during mouse and typing actions.
let classicCoats: [CatCoatTheme] = [.classicBlack, .siamese, .shorthair, .orangeWhite]
for coat in classicCoats {
    for pose in 1...8 {
        let active = pixels(frame(coat, .referenceHazel, 8, pose))
        let idle = pixels(frame(coat, .referenceHazel, 9, pose))
        let yaw: CGFloat = pose % 2 == 0 ? -1 : 1
        let tilt: CGFloat = pose % 2 == 0 ? -0.15 : 0.15
        let pitch: CGFloat = pose % 4 < 2 ? -1 : 1
        let cx = 184 + tilt * 36 + yaw * 7.5
        let cy = 126 + 14 + pitch * 4.8
        for y in Int((cy - 35) * 2)..<Int((cy + 32) * 2) {
            for x in Int((cx - 52) * 2)..<Int((cx + 52) * 2) {
                let i = (y * 720 + x) * 4
                precondition(Array(active[i..<i + 4]) == Array(idle[i..<i + 4]), "Arm intrudes on turned face: \(coat), pose \(pose)")
            }
        }
    }
}
print("PASS: 32 extreme turn/tilt/squash poses preserve face pixels during mouse and typing actions")

// 4. EyeColorTheme.saved backwards compatibility.
precondition(EyeColorTheme.saved("淡金青绿（参考图）") == .referenceHazel)
for eye in EyeColorTheme.allCases {
    precondition(EyeColorTheme.saved(eye.rawValue) == eye)
}
print("PASS: EyeColorTheme.saved restores both renamed and current saved settings")

// 5. CoatPatterns structural invariants & BaselinePatterns parity for shorthair + orangeWhite.
for coat in [CatCoatTheme.shorthair, .orangeWhite] {
    let marks = CoatPatterns.marks(for: coat)
    let lastBody = marks.lastIndex(where: { !$0.head })!
    let firstPattern = marks.firstIndex(where: { $0.head && !$0.skull && $0.rgb != 0xF2EEE4 })!
    precondition(firstPattern > lastBody, "Body element painted above head pattern")
    let face = marks.last!
    precondition(face.head && !face.skull && face.rgb == 0xF2EEE4 && face.alpha == 1 && face.width == 0, "Cheek/chin must be the opaque foreground coat layer")
}
func cheekPath(_ points: [CGPoint]) -> CGPath {
    let p = CGMutablePath()
    p.addLines(between: points)
    p.closeSubpath()
    return p
}
let roundedCheek = cheekPath(CoatPatterns.shorthair.last!.points)
precondition(roundedCheek.contains(CGPoint(x: 0, y: 34)), "Rounded chin lost its central arc")
precondition(!roundedCheek.contains(CGPoint(x: 14, y: 34)), "Shorthair lower chin still has a flat wide edge")

for coat in [CatCoatTheme.shorthair, .orangeWhite] {
    let now = CoatPatterns.marks(for: coat)
    let old = BaselinePatterns.marks(for: coat)
    let body = now.filter { !$0.head }
    let oldBody = old.filter { !$0.head }
    precondition(body.count == oldBody.count)
    for (index, pair) in zip(body, oldBody).enumerated() {
        let (a, b) = pair
        if coat == .orangeWhite && index == 0 {
            precondition(Array(a.points.prefix(25)) == Array(b.points.prefix(25)), "Rounded inner body-spot boundary changed")
            precondition(a.points.map { $0.x }.max()! > 80, "Outer orange spot does not bleed beyond silhouette")
            continue
        }
        precondition(a.points == b.points && a.rgb == b.rgb && a.width == b.width && a.alpha == b.alpha, "Original body coat artwork changed")
    }
    let patterns = now.filter { $0.head && !$0.skull && $0.rgb != 0xF2EEE4 }
    let oldPatterns = old.filter { $0.head && !$0.skull && $0.rgb != 0xF2EEE4 }
    precondition(patterns.count == oldPatterns.count)
    for (a, b) in zip(patterns, oldPatterns) {
        precondition(a.points == b.points && a.rgb == b.rgb && a.width == b.width && a.alpha == b.alpha, "Original head pattern changed")
    }
}
print("PASS: generated shorthair/orangeWhite artwork invariants and BaselinePatterns parity verified")

// 6. Keyboard legend toggle changes keys without changing face pixels.
let withoutLegends = pixels(frame(.orangeWhite, .referenceHazel, 0, 0, showKeyLegends: false))
let withLegends = pixels(frame(.orangeWhite, .referenceHazel, 0, 0, showKeyLegends: true))
precondition(withoutLegends != withLegends, "Keyboard legend toggle has no effect")
for y in 160..<342 {
    for x in 240..<490 {
        let i = (y * 720 + x) * 4
        precondition(Array(withoutLegends[i..<i + 4]) == Array(withLegends[i..<i + 4]), "Keyboard legends change face artwork")
    }
}
print("PASS: keyboard legend toggle changes keys without changing face pixels")

// 7. Nose and both mouth lobes stay visible at all nine full yaw/pitch poses.
func hasInk(_ data: [UInt8], _ at: CGPoint, _ nose: Bool) -> Bool {
    let px = Int(at.x * 2)
    let py = Int(at.y * 2)
    for y in (py - 2)...(py + 2) {
        for x in (px - 2)...(px + 2) {
            let i = (y * 720 + x) * 4
            let rgb = Array(data[i..<i + 3]).map { Int($0) }
            if nose && rgb[0] > 200 && rgb[0] - rgb[1] > 35 && rgb[2] - rgb[1] > 5 && rgb[2] < 200 { return true }
            if !nose && rgb.min()! > 85 && rgb.max()! < 205 && rgb.max()! - rgb.min()! < 20 { return true }
        }
    }
    return false
}
for (name, coat) in [("shorthair", CatCoatTheme.shorthair), ("orangeWhite", .orangeWhite)] {
    for pose in 0..<9 {
        let yaw = CGFloat(pose % 3 - 1)
        let pitch = CGFloat(pose / 3 - 1)
        let c = frame(coat, .referenceHazel, 11, pose)
        let data = pixels(c)
        let center = CGPoint(x: 184 + yaw * 7.5, y: 126 + pitch * 4.8)
        func location(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            let p = CurrentRenderer.projectHead3D(x: x, y: y, z: 30, yawRad: yaw * 0.5, pitchRad: pitch * 0.36).pt
            return CGPoint(x: center.x + p.x, y: center.y + p.y)
        }
        precondition(hasInk(data, location(0, 9.8), true), "Nose lost at pose \(pose), \(coat)")
        precondition(hasInk(data, location(-3.025, 17.0875), false), "Left mouth lost at pose \(pose), \(coat)")
        precondition(hasInk(data, location(3.025, 17.0875), false), "Right mouth lost at pose \(pose), \(coat)")
        save(c, "\(name)-muzzle-view-\(pose).png")
    }
}
print("PASS: noses and both mouth lobes visible in all 18 extreme yaw/pitch renders")

// 8. Duo Mode + Wardrobe + Special Poses smoke render (exercises CatWardrobeRenderer, DeskRenderer, CatSpecialPoses, CatSleepPoses, CatStretchPose).
do {
    let s = CatSettings.shared
    configureDeterministicSettings(coat: .silverShaded, eye: .emeraldSilver, duoMode: true, hat: .frogBeanie, accessory: .luckyRedScarf)
    s.partnerCoatTheme = .tabbyMittens
    s.partnerEyeTheme = .warmAmber
    s.partnerHat = .tangerine
    s.partnerAccessory = .goldBellCollar

    let left = CatPhysics()
    left.applySettingsCoat(.silverShaded)
    let right = CatPhysics()
    right.applySettingsCoat(.tabbyMittens)

    let duoW = Int(CatPhysics.duoCanvasSize.width * 2)
    let duoH = Int(CatPhysics.duoCanvasSize.height * 2)
    let ctx = CGContext(
        data: nil,
        width: duoW,
        height: duoH,
        bitsPerComponent: 8,
        bytesPerRow: duoW * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.translateBy(x: 0, y: CGFloat(duoH))
    ctx.scaleBy(x: 2, y: -2)
    CurrentRenderer.draw(in: ctx, physics: left, showPermissionPill: true, partnerPhysics: right)
    precondition(pixels(ctx).filter { $0 != 0 }.count > 20000, "Duo mode + wardrobe render was empty")
    save(ctx, "duo-wardrobe.png")
    print("PASS: Duo mode + wardrobe + permission pill rendered cleanly")
}

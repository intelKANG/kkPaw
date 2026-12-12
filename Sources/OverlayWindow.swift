import Foundation
import AppKit
import QuartzCore

private struct SublayerSliceGeometry: Equatable {
    let frame: CGRect
    let pixelOriginX: Int
    let pixelOriginY: Int
    let pixelWidth: Int
    let pixelHeight: Int
    let devScaleX: CGFloat
    let devScaleY: CGFloat

    static func compute(
        subRect: CGRect,
        canvasSize: CGSize,
        fullPW: Int,
        fullPH: Int,
        backingScale: CGFloat
    ) -> SublayerSliceGeometry {
        let devScaleX = CGFloat(fullPW) / max(1, canvasSize.width)
        let devScaleY = CGFloat(fullPH) / max(1, canvasSize.height)
        let px0 = max(0, min(fullPW - 1, Int(floor(subRect.minX * devScaleX))))
        let py0 = max(0, min(fullPH - 1, Int(floor(subRect.minY * devScaleY))))
        let px1 = max(px0 + 1, min(fullPW, Int(ceil(subRect.maxX * devScaleX))))
        let py1 = max(py0 + 1, min(fullPH, Int(ceil(subRect.maxY * devScaleY))))
        let subPW = px1 - px0
        let subPH = py1 - py0
        let invScale = 1.0 / max(1.0, backingScale)
        let frame = CGRect(
            x: CGFloat(px0) * invScale,
            y: CGFloat(py0) * invScale,
            width: CGFloat(subPW) * invScale,
            height: CGFloat(subPH) * invScale
        )
        return SublayerSliceGeometry(
            frame: frame,
            pixelOriginX: px0,
            pixelOriginY: py0,
            pixelWidth: subPW,
            pixelHeight: subPH,
            devScaleX: devScaleX,
            devScaleY: devScaleY
        )
    }
}

private enum CanvasSublayerKind {
    case pointer
    case desk
    case leftTail
    case leftBuddy
    case leftPaws
    case rightTail
    case rightBuddy
    case rightPaws
    case overlay
}

/// Native CALayerDelegate that draws directly into WindowServer-shared IOSurface/CABackingStore
/// (zero process-heap CGBitmapContext copies and zero CGBitmapContextCreateImage vm_copy faults).
private final class SublayerRenderDelegate: NSObject, CALayerDelegate {
    weak var owner: CatCanvasView?
    let kind: CanvasSublayerKind
    var geometry: SublayerSliceGeometry?
    var backingScale: CGFloat = 2.0

    init(owner: CatCanvasView, kind: CanvasSublayerKind) {
        self.owner = owner
        self.kind = kind
        super.init()
    }

    func draw(_ layer: CALayer, in ctx: CGContext) {
        guard let owner, let geometry else { return }
        autoreleasepool {
            ctx.clear(ctx.boundingBoxOfClipPath)
            let invScale = 1.0 / max(1.0, backingScale)
            let snappedSubMinX = CGFloat(geometry.pixelOriginX) / geometry.devScaleX
            let snappedSubMinY = CGFloat(geometry.pixelOriginY) / geometry.devScaleY
            ctx.saveGState()
            if layer.contentsAreFlipped() {
                ctx.scaleBy(x: geometry.devScaleX * invScale, y: geometry.devScaleY * invScale)
            } else {
                ctx.translateBy(x: 0, y: layer.bounds.height)
                ctx.scaleBy(x: geometry.devScaleX * invScale, y: -geometry.devScaleY * invScale)
            }
            ctx.translateBy(x: -snappedSubMinX, y: -snappedSubMinY)
            owner.drawSublayer(kind, in: ctx)
            ctx.restoreGState()
        }
    }
}

private struct PointerPose {
    struct StaticState: Equatable {
        let keyboardTheme: KeyboardTheme
        let eyeTheme: EyeColorTheme
        let usesTrackpad: Bool
        let duoMode: Bool
        let duoSpacing: DuoSpacing
        let duoSpacingPoints: CGFloat
        let flipped: Bool
        let leftPawOnMouse: Bool
        let size: CGSize
        let pixelW: Int
        let pixelH: Int
        let colorSpaceName: CFString?
    }

    let staticState: StaticState
    let mouseOffset: CGPoint
    let mousePressLeft: CGFloat
    let mousePressRight: CGFloat
    let mousePressMiddle: CGFloat

    init(
        physics: CatPhysics,
        settings: CatSettings,
        size: CGSize,
        pixelSize: (Int, Int),
        colorSpaceName: CFString?
    ) {
        staticState = StaticState(
            keyboardTheme: settings.keyboardTheme,
            eyeTheme: settings.eyeTheme,
            usesTrackpad: settings.effectiveUsesTrackpad,
            duoMode: settings.duoMode,
            duoSpacing: settings.duoSpacing,
            duoSpacingPoints: settings.duoSpacing.points,
            flipped: settings.flipHorizontal,
            leftPawOnMouse: physics.leftPawOnMouse,
            size: size,
            pixelW: pixelSize.0,
            pixelH: pixelSize.1,
            colorSpaceName: colorSpaceName
        )
        mouseOffset = physics.mouseOffset.point
        mousePressLeft = physics.mousePressLeft.value
        mousePressRight = physics.mousePressRight.value
        mousePressMiddle = physics.mousePressMiddle.value
    }

    func visiblyDiffers(from previous: PointerPose) -> Bool {
        if staticState != previous.staticState { return true }
        if hypot(mouseOffset.x - previous.mouseOffset.x, mouseOffset.y - previous.mouseOffset.y) >= 0.20 {
            return true
        }
        let pressDelta = max(
            abs(mousePressLeft - previous.mousePressLeft),
            max(abs(mousePressRight - previous.mousePressRight),
                abs(mousePressMiddle - previous.mousePressMiddle))
        )
        return pressDelta >= 0.025
    }
}

private struct DeskPose {
    struct StaticState: Equatable {
        let keyboardTheme: KeyboardTheme
        let eyeTheme: EyeColorTheme
        let showLegends: Bool
        let duoMode: Bool
        let duoSpacing: DuoSpacing
        let duoSpacingPoints: CGFloat
        let flipped: Bool
        let size: CGSize
        let pixelW: Int
        let pixelH: Int
        let colorSpaceName: CFString?
        let marqueeMode: KeyboardMarqueeMode
        let isMarqueeAnimating: Bool
        let christmasDeskDecorActive: Bool
        let treeOrnamentStage: Int
        let snowDustBucket: Int
        let festiveDeskPhaseBucket: Int
        let nightCompanionVisible: Bool
        let nightSteamActive: Bool
        let nightSteamPhase: Int
    }

    let staticState: StaticState
    let activeKeyGlowCount: Int
    let activeKeyGlowHash: Int
    let maxKeyGlowBucket: Int
    let marqueePhase: CGFloat

    init(
        duoEngine: DuoEngine,
        settings: CatSettings,
        size: CGSize,
        pixelSize: (Int, Int),
        colorSpaceName: CFString?
    ) {
        let physics = duoEngine.leftPhysics
        let animatingMarquee = physics.isMarqueeAnimating
        let stage = ChristmasStageController.shared
        let decorActive = settings.effectiveChristmasActive && settings.christmasDeskDecor
        let nightVisible = NightCompanionRenderer.isVisible(settings: settings)
        let nightSteamAlpha = nightVisible
            ? NightCompanionRenderer.effectiveNightSteamAlpha(
                idleSeconds: duoEngine.effectiveIdleSeconds,
                isDeeplySettled: duoEngine.isDeeplySettled
            )
            : 0
        let nightSteamActive = nightVisible && nightSteamAlpha > 0.01
        let nightSteamPhase = nightSteamActive ? Int((physics.time * 12.0).rounded()) : 0
        staticState = StaticState(
            keyboardTheme: settings.keyboardTheme,
            eyeTheme: settings.eyeTheme,
            showLegends: settings.showKeyLegends,
            duoMode: settings.duoMode,
            duoSpacing: settings.duoSpacing,
            duoSpacingPoints: settings.duoSpacing.points,
            flipped: settings.flipHorizontal,
            size: size,
            pixelW: pixelSize.0,
            pixelH: pixelSize.1,
            colorSpaceName: colorSpaceName,
            marqueeMode: settings.marqueeMode,
            isMarqueeAnimating: animatingMarquee,
            christmasDeskDecorActive: decorActive,
            treeOrnamentStage: decorActive ? stage.treeOrnamentStage : 0,
            snowDustBucket: decorActive ? Int((stage.snowAccumulation * 20).rounded()) : 0,
            festiveDeskPhaseBucket: stage.deskAnimationBucket,
            nightCompanionVisible: nightVisible,
            nightSteamActive: nightSteamActive,
            nightSteamPhase: nightSteamPhase
        )
        var glowCount = 0
        var glowHash = 0
        var maxGlow: CGFloat = 0
        // When marquee is off, active keycap glows are rendered purely on GPU via keyGlowContainerLayer
        // so deskLayer stays 100% frozen (0% CPU!) throughout rapid typing.
        if animatingMarquee {
            for (k, g) in physics.keyGlow where g > 0.001 {
                glowCount += 1
                glowHash ^= (k.hashValue &* 2_654_435_761)
                if g > maxGlow { maxGlow = g }
            }
        }
        activeKeyGlowCount = glowCount
        activeKeyGlowHash = glowHash
        maxKeyGlowBucket = glowCount > 0 ? Int((maxGlow * 14.0).rounded()) : 0
        marqueePhase = animatingMarquee ? physics.marqueePhase : 0
    }

    func keySetChanged(from previous: DeskPose) -> Bool {
        staticState != previous.staticState
            || activeKeyGlowCount != previous.activeKeyGlowCount
            || activeKeyGlowHash != previous.activeKeyGlowHash
    }

    func visiblyDiffers(from previous: DeskPose, allowGlowDecay: Bool) -> Bool {
        if keySetChanged(from: previous) { return true }
        if (staticState.isMarqueeAnimating || previous.staticState.isMarqueeAnimating)
            && abs(marqueePhase - previous.marqueePhase) >= 0.001 {
            return true
        }
        if allowGlowDecay
            && (activeKeyGlowCount > 0 || previous.activeKeyGlowCount > 0)
            && maxKeyGlowBucket != previous.maxKeyGlowBucket {
            return true
        }
        return false
    }
}

private struct BuddyTailPose {
    struct StaticState: Equatable {
        let duoMode: Bool
        let duoSpacing: DuoSpacing
        let duoSpacingPoints: CGFloat
        let isRightBuddy: Bool
        let coat: CatCoatTheme
        let mirrorTail: Bool
        let flipped: Bool
        let size: CGSize
        let pixelW: Int
        let pixelH: Int
        let colorSpaceName: CFString?
    }

    let staticState: StaticState
    let viewScale: CGFloat
    let tailRoot: CGPoint
    let tailC1: CGPoint
    let tailC2: CGPoint
    let tailTip: CGPoint
    let lie: CGFloat

    init(
        physics: CatPhysics,
        coat: CatCoatTheme,
        duoMode: Bool,
        duoSpacing: DuoSpacing,
        isRightBuddy: Bool,
        flipped: Bool,
        size: CGSize,
        pixelSize: (Int, Int),
        colorSpaceName: CFString?
    ) {
        staticState = StaticState(
            duoMode: duoMode,
            duoSpacing: duoSpacing,
            duoSpacingPoints: duoSpacing.points,
            isRightBuddy: isRightBuddy,
            coat: coat,
            mirrorTail: physics.mirrorTail,
            flipped: flipped,
            size: size,
            pixelW: pixelSize.0,
            pixelH: pixelSize.1,
            colorSpaceName: colorSpaceName
        )
        let activeSize = duoMode ? CGSize(width: 368.0 + duoSpacing.points, height: 320.0) : CatPhysics.soloCanvasSize
        viewScale = max(size.width / activeSize.width, size.height / activeSize.height)
        let curve = CatRenderer.tailCurve(physics, coat: coat)
        tailRoot = curve.root
        tailC1 = curve.control1
        tailC2 = curve.control2
        tailTip = curve.tip
        lie = physics.lieIntensity.value
    }

    func visiblyDiffers(from previous: BuddyTailPose, pixelThreshold: CGFloat = 0.22) -> Bool {
        if staticState != previous.staticState { return true }
        func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
        let movement = max(
            distance(tailRoot, previous.tailRoot),
            distance(tailC1, previous.tailC1),
            distance(tailC2, previous.tailC2),
            distance(tailTip, previous.tailTip),
            abs(lie - previous.lie) * 40.0
        )
        return movement * viewScale >= pixelThreshold
    }
}

private struct BuddyPawsPose {
    struct StaticState: Equatable {
        let duoMode: Bool
        let duoSpacing: DuoSpacing
        let duoSpacingPoints: CGFloat
        let isRightBuddy: Bool
        let coat: CatCoatTheme
        let flipped: Bool
        let size: CGSize
        let pixelW: Int
        let pixelH: Int
        let colorSpaceName: CFString?
        let pawOnMouse: Bool
        let leftPawTyping: Bool
        let rightPawTyping: Bool
        let hasOverriddenLeftPaw: Bool
        let hasOverriddenRightPaw: Bool
    }

    let staticState: StaticState
    let viewScale: CGFloat
    let seatX: CGFloat
    let seatY: CGFloat
    let breath: CGFloat
    let leftPaw: CGPoint
    let rightPaw: CGPoint
    let hindFoot: CGPoint
    let hindFootActive: CGFloat

    init(
        physics: CatPhysics,
        coat: CatCoatTheme,
        duoMode: Bool,
        duoSpacing: DuoSpacing,
        isRightBuddy: Bool,
        flipped: Bool,
        size: CGSize,
        pixelSize: (Int, Int),
        colorSpaceName: CFString?
    ) {
        staticState = StaticState(
            duoMode: duoMode,
            duoSpacing: duoSpacing,
            duoSpacingPoints: duoSpacing.points,
            isRightBuddy: isRightBuddy,
            coat: coat,
            flipped: flipped,
            size: size,
            pixelW: pixelSize.0,
            pixelH: pixelSize.1,
            colorSpaceName: colorSpaceName,
            pawOnMouse: physics.leftPawOnMouse,
            leftPawTyping: physics.leftPawTyping,
            rightPawTyping: physics.rightPawTyping,
            hasOverriddenLeftPaw: duoMode && physics.duoPawOverride.left != nil,
            hasOverriddenRightPaw: duoMode && physics.duoPawOverride.right != nil
        )
        let activeSize = duoMode ? CGSize(width: 368.0 + duoSpacing.points, height: 320.0) : CatPhysics.soloCanvasSize
        viewScale = max(size.width / activeSize.width, size.height / activeSize.height)
        let scruff = max(0, min(1, physics.scruffDrag.value))
        let lie = max(0, min(1, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        seatX = CatPhysics.seatAnchor.x + physics.bodyShiftX.value
        seatY = CatPhysics.seatAnchor.y - scruff * 22.0 + lieS * 10.0
        breath = physics.breathingOffset
        leftPaw = physics.leftPaw.point
        rightPaw = physics.rightPaw.point
        hindFoot = physics.hindFoot.point
        hindFootActive = physics.hindFootActive.value
    }

    func visiblyDiffers(from previous: BuddyPawsPose, pixelThreshold: CGFloat = 0.25) -> Bool {
        if staticState != previous.staticState { return true }
        func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
        let footWeight = max(hindFootActive, previous.hindFootActive)
        let movement = max(
            distance(leftPaw, previous.leftPaw),
            distance(rightPaw, previous.rightPaw),
            distance(hindFoot, previous.hindFoot) * footWeight,
            abs(hindFootActive - previous.hindFootActive) * 32,
            abs(seatX - previous.seatX),
            abs(seatY - previous.seatY),
            abs(breath - previous.breath) * 2.0
        )
        return movement * viewScale >= pixelThreshold
    }
}

private struct BuddyBodyPose {
    struct StaticState: Equatable {
        let duoMode: Bool
        let duoSpacing: DuoSpacing
        let duoSpacingPoints: CGFloat
        let isRightBuddy: Bool
        let isSplitMode: Bool
        let coat: CatCoatTheme
        let eyeTheme: EyeColorTheme
        let hat: CatHat
        let accessory: CatAccessory
        let flipped: Bool
        let size: CGSize
        let pixelW: Int
        let pixelH: Int
        let colorSpaceName: CFString?
        let pawOnMouse: Bool
        let leftPawTyping: Bool
        let rightPawTyping: Bool
        let hasOverriddenLeftPaw: Bool
        let hasOverriddenRightPaw: Bool
        let isHappyClosedEyes: Bool
        let isBlissfulSquint: Bool
        let sleepStyle: CatSleepStyle
        let christmasActive: Bool
        let christmasInteractions: Bool
    }

    let staticState: StaticState
    let viewScale: CGFloat
    let hasEffects: Bool
    let breath: CGFloat
    let head: CGPoint
    let bodyShiftX: CGFloat
    let bodySquash: CGFloat
    let bodyTilt: CGFloat
    let tail: CGPoint
    let tailBend: CGPoint
    let leftPaw: CGPoint
    let rightPaw: CGPoint
    let hindFoot: CGPoint
    let hindFootActive: CGFloat
    let eyeClosure: CGFloat
    let pupilScale: CGFloat
    let huntIntensity: CGFloat
    let earFold: CGFloat
    let earTwitch: CGFloat
    let yawn: CGFloat
    let lie: CGFloat
    let headTurn: CGPoint
    let headTilt: CGFloat
    let eyeGaze: CGPoint
    let musicHeadphoneIntensity: CGFloat
    let musicBeatPhase: CGFloat
    let scruffSwingY: CGFloat
    let scruffDizzyIntensity: CGFloat
    let bellyUpBlend: CGFloat
    let downwardDogBlend: CGFloat
    let downwardDogPeakPulse: CGFloat
    let snackMunchPhase: CGFloat
    let snackCheekPuff: CGFloat
    let accessoryJigglePhase: CGFloat
    let blepAmount: CGFloat
    let duoGroomLickPhase: CGFloat

    init(
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        hat: CatHat,
        accessory: CatAccessory,
        duoMode: Bool,
        duoSpacing: DuoSpacing,
        isRightBuddy: Bool,
        isSplitMode: Bool,
        flipped: Bool,
        christmasActive: Bool,
        christmasInteractions: Bool,
        size: CGSize,
        pixelSize: (Int, Int),
        colorSpaceName: CFString?
    ) {
        staticState = StaticState(
            duoMode: duoMode,
            duoSpacing: duoSpacing,
            duoSpacingPoints: duoSpacing.points,
            isRightBuddy: isRightBuddy,
            isSplitMode: isSplitMode,
            coat: coat,
            eyeTheme: eyeTheme,
            hat: hat,
            accessory: accessory,
            flipped: flipped,
            size: size,
            pixelW: pixelSize.0,
            pixelH: pixelSize.1,
            colorSpaceName: colorSpaceName,
            // When split, paw state is owned exclusively by BuddyPawsPose so typing never invalidates heavy body!
            pawOnMouse: isSplitMode ? false : physics.leftPawOnMouse,
            leftPawTyping: isSplitMode ? false : physics.leftPawTyping,
            rightPawTyping: isSplitMode ? false : physics.rightPawTyping,
            hasOverriddenLeftPaw: isSplitMode ? false : (duoMode && physics.duoPawOverride.left != nil),
            hasOverriddenRightPaw: isSplitMode ? false : (duoMode && physics.duoPawOverride.right != nil),
            isHappyClosedEyes: physics.isHappyClosedEyes,
            isBlissfulSquint: physics.isBlissfulSquint,
            sleepStyle: physics.sleepStyle,
            christmasActive: christmasActive,
            christmasInteractions: christmasInteractions
        )

        let activeSize = duoMode ? CGSize(width: 368.0 + duoSpacing.points, height: 320.0) : CatPhysics.soloCanvasSize
        viewScale = max(size.width / activeSize.width, size.height / activeSize.height)

        let effectiveAnger = physics.angerIntensity.value + physics.duoAngerBoost
        hasEffects = !physics.sparkles.isEmpty
            || !physics.musicNotes.isEmpty
            || physics.isSoloPlaying
            || physics.crossEyeAmount > 0.01
            || physics.bellyUpBlend > 0.005
            || physics.downwardDogBlend > 0.005
            || physics.snackCheekPuff > 0.005
            || physics.blepAmount > 0.005
            || physics.duoGroomLickPhase > 0.005
            || effectiveAnger > 0.02
            || physics.dizzyIntensity.value > 0.02
            || physics.scruffDrag.value > 0.02
            || physics.scruffDizzyIntensity.value > 0.02

        breath = physics.breathingOffset
        head = CatRenderer.headPosition(physics, coat: coat)
        bodyShiftX = physics.bodyShiftX.value
        bodySquash = physics.bodySquash.value
        bodyTilt = physics.bodyTilt.value
        if isSplitMode {
            // Tail is owned by ultra-light 60 FPS BuddyTailPose so continuous tail sway never invalidates heavy body!
            tail = .zero
            tailBend = .zero
        } else {
            let tailCurve = CatRenderer.tailCurve(physics, coat: coat)
            tail = tailCurve.tip
            tailBend = tailCurve.control2
        }
        leftPaw = isSplitMode ? .zero : physics.leftPaw.point
        rightPaw = isSplitMode ? .zero : physics.rightPaw.point
        hindFoot = isSplitMode ? .zero : physics.hindFoot.point
        hindFootActive = isSplitMode ? 0 : physics.hindFootActive.value
        eyeClosure = physics.effectiveEyeClosure
        pupilScale = physics.pupilScale.value
        huntIntensity = min(1.0, physics.huntIntensity.value + physics.duoHuntBoost)
        earFold = min(1.0, physics.earFold.value + physics.duoEarFoldBoost)
        earTwitch = physics.earTwitch.value
        yawn = physics.yawnAmount
        lie = physics.lieIntensity.value
        headTurn = CGPoint(
            x: physics.duoHeadYawOverride ?? physics.headYaw.value,
            y: physics.duoHeadPitchOverride ?? physics.headPitch.value
        )
        headTilt = physics.duoHeadTiltOverride ?? physics.headTilt.value
        eyeGaze = physics.eyeGaze.point
        musicHeadphoneIntensity = physics.musicHeadphoneIntensity.value
        musicBeatPhase = physics.musicHeadphoneIntensity.value > 0.02 ? physics.musicBeatPhase : 0
        scruffSwingY = physics.scruffSwingY.value
        scruffDizzyIntensity = physics.scruffDizzyIntensity.value
        bellyUpBlend = physics.bellyUpBlend
        downwardDogBlend = physics.downwardDogBlend
        downwardDogPeakPulse = physics.downwardDogPeakPulse
        snackMunchPhase = physics.snackMunchPhase
        snackCheekPuff = physics.snackCheekPuff
        accessoryJigglePhase = physics.accessoryJigglePhase
        blepAmount = physics.blepAmount
        duoGroomLickPhase = physics.duoGroomLickPhase
    }

    /// True ONLY when non-affine / 3D / expression / texture state has changed beyond `pixelThreshold`
    /// (requiring a CPU CoreGraphics vector redraw). Pure typing squash/tilt/shift & idle breathing
    /// return false here so they animate at full 60 FPS purely on the GPU via `gpuElasticTransform`.
    func requiresVectorRedraw(from baked: BuddyBodyPose, pixelThreshold: CGFloat = 0.25) -> Bool {
        if staticState != baked.staticState || hasEffects || baked.hasEffects {
            return true
        }
        if musicHeadphoneIntensity > 0.02 && abs(musicBeatPhase - baked.musicBeatPhase) >= 0.02 {
            return true
        }
        if accessoryJigglePhase > 0.32 || baked.accessoryJigglePhase > 0.32 {
            return true
        }
        // Keep GPU elastic transform within a tight distortion-free envelope
        if abs(bodySquash - baked.bodySquash) > 0.14
            || abs(bodyTilt - baked.bodyTilt) > 0.14
            || abs(headTilt - baked.headTilt) > 0.14
            || abs(bodyShiftX - baked.bodyShiftX) > 10.0
            || abs(head.x - baked.head.x) > 10.0
            || abs(head.y - baked.head.y) > 8.0 {
            return true
        }
        func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
        let footWeight = max(hindFootActive, baked.hindFootActive)
        var movement = max(
            distance(tail, baked.tail),
            distance(tailBend, baked.tailBend),
            distance(leftPaw, baked.leftPaw),
            distance(rightPaw, baked.rightPaw),
            distance(hindFoot, baked.hindFoot) * footWeight,
            abs(hindFootActive - baked.hindFootActive) * 32,
            abs(eyeClosure - baked.eyeClosure) * 40,
            abs(pupilScale - baked.pupilScale) * 14,
            abs(huntIntensity - baked.huntIntensity) * 36,
            abs(earFold - baked.earFold) * 22
        )
        movement = max(
            movement,
            abs(yawn - baked.yawn) * 30,
            abs(lie - baked.lie) * 62,
            distance(headTurn, baked.headTurn) * 24,
            distance(eyeGaze, baked.eyeGaze) * 10,
            abs(musicHeadphoneIntensity - baked.musicHeadphoneIntensity) * 24,
            abs(musicBeatPhase - baked.musicBeatPhase) * 4.0,
            abs(scruffSwingY - baked.scruffSwingY) * 20,
            abs(scruffDizzyIntensity - baked.scruffDizzyIntensity) * 24,
            abs(bellyUpBlend - baked.bellyUpBlend) * 80,
            abs(downwardDogBlend - baked.downwardDogBlend) * 80,
            abs(downwardDogPeakPulse - baked.downwardDogPeakPulse) * 24,
            abs(snackMunchPhase - baked.snackMunchPhase) * 18,
            abs(snackCheekPuff - baked.snackCheekPuff) * 40,
            abs(blepAmount - baked.blepAmount) * 40,
            abs(duoGroomLickPhase - baked.duoGroomLickPhase) * 36
        )
        return movement * viewScale >= pixelThreshold
    }

    /// True when the affine GPU-elastic properties (squash, tilt, shift, head bob, breathing)
    /// changed visibly since the last displayed GPU transform.
    func elasticDiffers(from displayed: BuddyBodyPose, pixelThreshold: CGFloat = 0.14) -> Bool {
        let movement = max(
            abs(bodyShiftX - displayed.bodyShiftX),
            abs(bodySquash - displayed.bodySquash) * 42.0,
            abs(bodyTilt - displayed.bodyTilt) * 48.0,
            abs(headTilt - displayed.headTilt) * 42.0,
            abs(head.y - displayed.head.y) * 0.65,
            abs(breath - displayed.breath) * 1.4
        )
        return movement * viewScale >= pixelThreshold
    }

    /// GPU-composited affine elastic transform anchored at the seated base (`anchorPoint = (0.5, 0.84)`):
    /// delivers silky 60 FPS typing bounce & idle breathing with 0% CoreGraphics CPU redraws!
    func gpuElasticTransform(
        from baked: BuddyBodyPose,
        viewScaleX: CGFloat,
        viewScaleY: CGFloat,
        flipped: Bool
    ) -> CATransform3D {
        let baseSquash = max(0.75, baked.bodySquash)
        let squashRatio = max(0.88, min(1.12, bodySquash / baseSquash))
        let breathScale = 1.0 + (breath - baked.breath) * 0.0045
        let sy = max(0.88, min(1.12, squashRatio * breathScale))
        let sx = 1.0 + (1.0 - sy) * 0.45
        let sign: CGFloat = flipped ? -1.0 : 1.0
        let dRot = ((bodyTilt - baked.bodyTilt) + (headTilt - baked.headTilt) * 0.38) * sign
        let dTx = (bodyShiftX - baked.bodyShiftX) * viewScaleX * sign
        let dTy = (head.y - baked.head.y) * 0.25 * viewScaleY

        var t = CATransform3DIdentity
        if abs(dTx) > 0.02 || abs(dTy) > 0.02 {
            t = CATransform3DTranslate(t, dTx, dTy, 0)
        }
        if abs(dRot) > 0.0004 {
            t = CATransform3DRotate(t, dRot, 0, 0, 1)
        }
        if abs(sx - 1.0) > 0.0005 || abs(sy - 1.0) > 0.0005 {
            t = CATransform3DScale(t, sx, sy, 1)
        }
        return t
    }

    func visiblyDiffers(from previous: BuddyBodyPose, pixelThreshold: CGFloat = 0.35) -> Bool {
        if staticState != previous.staticState || hasEffects || previous.hasEffects {
            return true
        }
        if musicHeadphoneIntensity > 0.02 && abs(musicBeatPhase - previous.musicBeatPhase) >= 0.02 {
            return true
        }
        func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
        let footWeight = max(hindFootActive, previous.hindFootActive)
        var movement = max(
            distance(head, previous.head),
            abs(bodyShiftX - previous.bodyShiftX),
            abs(bodySquash - previous.bodySquash) * 28,
            abs(bodyTilt - previous.bodyTilt) * 40,
            distance(tail, previous.tail),
            distance(tailBend, previous.tailBend),
            distance(leftPaw, previous.leftPaw),
            distance(rightPaw, previous.rightPaw),
            distance(hindFoot, previous.hindFoot) * footWeight,
            abs(hindFootActive - previous.hindFootActive) * 32,
            abs(eyeClosure - previous.eyeClosure) * 40,
            abs(pupilScale - previous.pupilScale) * 14,
            abs(huntIntensity - previous.huntIntensity) * 36,
            abs(earFold - previous.earFold) * 22,
            abs(earTwitch - previous.earTwitch) * 18
        )
        movement = max(
            movement,
            abs(yawn - previous.yawn) * 30,
            abs(lie - previous.lie) * 62,
            distance(headTurn, previous.headTurn) * 24,
            abs(headTilt - previous.headTilt) * 52,
            distance(eyeGaze, previous.eyeGaze) * 10,
            abs(musicHeadphoneIntensity - previous.musicHeadphoneIntensity) * 24,
            abs(musicBeatPhase - previous.musicBeatPhase) * 4.0,
            abs(scruffSwingY - previous.scruffSwingY) * 20,
            abs(scruffDizzyIntensity - previous.scruffDizzyIntensity) * 24,
            abs(bellyUpBlend - previous.bellyUpBlend) * 80,
            abs(downwardDogBlend - previous.downwardDogBlend) * 80,
            abs(downwardDogPeakPulse - previous.downwardDogPeakPulse) * 24,
            abs(snackMunchPhase - previous.snackMunchPhase) * 18,
            abs(snackCheekPuff - previous.snackCheekPuff) * 40,
            abs(accessoryJigglePhase - previous.accessoryJigglePhase) * 8.0,
            abs(blepAmount - previous.blepAmount) * 40,
            abs(duoGroomLickPhase - previous.duoGroomLickPhase) * 36
        )
        return movement * viewScale >= pixelThreshold
    }
}

private struct OverlayPose {
    struct StaticState: Equatable {
        let duoMode: Bool
        let duoSpacing: DuoSpacing
        let duoSpacingPoints: CGFloat
        let flipped: Bool
        let coat: CatCoatTheme
        let partnerCoat: CatCoatTheme
        let size: CGSize
        let scale: CGFloat
        let pixelW: Int
        let pixelH: Int
        let colorSpaceName: CFString?
        let isEditMode: Bool
        let language: String
        let showPermissionPill: Bool
        let permissionPillText: String
        let christmasActive: Bool
        let christmasSnow: Bool
        let giftPhase: InteractiveGiftPhase
        let activeGiftPrize: ChristmasGiftPrize?
    }

    let staticState: StaticState
    let hasAnimatingContent: Bool
    let christmasMotionActive: Bool
    let giftWobblePhase: CGFloat
    let giftConfettiCount: Int
    let giftBannerTimer: CGFloat
    let keepsakeBounceTimer: CGFloat

    static func hasOverlayContent(duoEngine: DuoEngine, settings: CatSettings, status: InputEngineStatus) -> Bool {
        let left = duoEngine.leftPhysics
        let right = duoEngine.rightPhysics
        let isDuo = settings.duoMode
        let hasOverriddenPaws = isDuo && (
            left.duoPawOverride.left != nil || left.duoPawOverride.right != nil
            || right.duoPawOverride.left != nil || right.duoPawOverride.right != nil
        )
        let hasChristmasOverlay = ChristmasStageController.shared.hasVisibleOverlay(isDeeplySettled: duoEngine.isDeeplySettled)
        return hasOverriddenPaws
            || !duoEngine.duoSparks.isEmpty
            || hasChristmasOverlay
            || settings.isEditMode
            || status.needsAttention
    }

    init(
        duoEngine: DuoEngine,
        settings: CatSettings,
        status: InputEngineStatus,
        size: CGSize,
        pixelSize: (Int, Int),
        colorSpaceName: CFString?
    ) {
        let left = duoEngine.leftPhysics
        let right = duoEngine.rightPhysics
        let isDuo = settings.duoMode
        let stage = ChristmasStageController.shared
        let xmasActive = settings.effectiveChristmasActive
        let giftOrXmas = xmasActive || stage.hasActiveGiftOrEffects
        let motionActive = stage.hasActiveMotion
        let needsAttention = status.needsAttention
        staticState = StaticState(
            duoMode: isDuo,
            duoSpacing: settings.duoSpacing,
            duoSpacingPoints: settings.duoSpacing.points,
            flipped: settings.flipHorizontal,
            coat: settings.coatTheme,
            partnerCoat: settings.partnerCoatTheme,
            size: size,
            scale: settings.scale,
            pixelW: pixelSize.0,
            pixelH: pixelSize.1,
            colorSpaceName: colorSpaceName,
            isEditMode: settings.isEditMode,
            language: settings.language,
            showPermissionPill: needsAttention,
            permissionPillText: needsAttention ? status.permissionPillText : "",
            christmasActive: xmasActive,
            christmasSnow: settings.christmasSnow,
            giftPhase: giftOrXmas ? stage.giftPhase : .hidden,
            activeGiftPrize: giftOrXmas ? stage.activeGiftPrize : nil
        )
        let hasOverriddenPaws = isDuo && (
            left.duoPawOverride.left != nil || left.duoPawOverride.right != nil
            || right.duoPawOverride.left != nil || right.duoPawOverride.right != nil
        )
        hasAnimatingContent = hasOverriddenPaws || !duoEngine.duoSparks.isEmpty || motionActive
        christmasMotionActive = motionActive
        if motionActive {
            giftWobblePhase = stage.giftWobblePhase
            giftConfettiCount = stage.giftConfetti.count
            giftBannerTimer = stage.giftBannerTimer
            keepsakeBounceTimer = stage.keepsakeBounceTimer
        } else {
            giftWobblePhase = 0
            giftConfettiCount = 0
            giftBannerTimer = 0
            keepsakeBounceTimer = 0
        }
    }

    func visiblyDiffers(from previous: OverlayPose) -> Bool {
        if staticState != previous.staticState { return true }
        if hasAnimatingContent || previous.hasAnimatingContent { return true }
        if christmasMotionActive || previous.christmasMotionActive {
            if abs(giftWobblePhase - previous.giftWobblePhase) >= 0.005 { return true }
            if giftConfettiCount != previous.giftConfettiCount { return true }
            if abs(giftBannerTimer - previous.giftBannerTimer) >= 0.01 { return true }
            if abs(keepsakeBounceTimer - previous.keepsakeBounceTimer) >= 0.005 { return true }
        }
        return false
    }
}

final class CatCanvasView: NSView {
    let duoEngine = DuoEngine()
    var physics: CatPhysics { duoEngine.leftPhysics }
    var onRequestPermission: (() -> Void)?
    var onRightClickMenu: ((NSEvent) -> Void)?
    var onWakeActive: (() -> Void)?
    var onChristmasGiftChanged: (() -> Void)?

    private var lastHoverCanvasPt: CGPoint?
    private var lastHoverWasPartner = false
    private var lastBodyHoverPt: CGPoint?
    private var lastBodyHoverWasPartner = false
    private var bodyStrokeAccumulator: CGFloat = 0
    private var lastBodyInteractTime: CFTimeInterval = 0
    private var wasCursorInsideWindow = false
    private var isDragging = false
    private var activeResizeCorner: Int = -1 // -1 = none, 0=TL, 1=TR, 2=BL, 3=BR
    private var resizeAnchorScreenPt: CGPoint = .zero
    private var resizeStartFrame: CGRect = .zero
    private var dragStartScreenPt: CGPoint = .zero
    private var dragStartWindowOrigin: CGPoint = .zero
    private var hasCustomCursor = false

    private final class BuddyLayerSlot {
        let isRightBuddy: Bool
        let tailLayer: CALayer
        let bodyLayer: CALayer
        let pawsLayer: CALayer
        var tailDelegate: SublayerRenderDelegate?
        var bodyDelegate: SublayerRenderDelegate?
        var pawsDelegate: SublayerRenderDelegate?

        var lastTailPose: BuddyTailPose?
        var lastBodyPose: BuddyBodyPose?
        var lastBodyDisplayPose: BuddyBodyPose?
        var lastPawsPose: BuddyPawsPose?
        var hasTailBacking = false
        var hasBodyBacking = false
        var hasPawsBacking = false
        var lastBodyRenderTime: CFTimeInterval = 0

        init(isRightBuddy: Bool) {
            self.isRightBuddy = isRightBuddy
            self.tailLayer = CatCanvasView.makeSublayer(initiallyHidden: true)
            self.bodyLayer = CatCanvasView.makeSublayer(initiallyHidden: isRightBuddy)
            self.pawsLayer = CatCanvasView.makeSublayer(initiallyHidden: true)
            self.bodyLayer.anchorPoint = CGPoint(x: 0.5, y: 0.84)
        }

        func attachDelegates(
            owner: CatCanvasView,
            tailKind: CanvasSublayerKind,
            bodyKind: CanvasSublayerKind,
            pawsKind: CanvasSublayerKind
        ) {
            let td = SublayerRenderDelegate(owner: owner, kind: tailKind)
            let bd = SublayerRenderDelegate(owner: owner, kind: bodyKind)
            let pd = SublayerRenderDelegate(owner: owner, kind: pawsKind)
            tailDelegate = td
            bodyDelegate = bd
            pawsDelegate = pd
            tailLayer.delegate = td
            bodyLayer.delegate = bd
            pawsLayer.delegate = pd
        }

        func detachDelegates() {
            tailLayer.delegate = nil
            bodyLayer.delegate = nil
            pawsLayer.delegate = nil
        }

        func invalidateCachedPoses() {
            lastTailPose = nil
            lastBodyPose = nil
            lastBodyDisplayPose = nil
            lastPawsPose = nil
        }

        func hideAndReleaseTail() {
            if !tailLayer.isHidden { tailLayer.isHidden = true }
            if hasTailBacking || tailLayer.contents != nil {
                tailLayer.contents = nil
                hasTailBacking = false
            }
            lastTailPose = nil
        }

        func hideAndReleasePaws() {
            if !pawsLayer.isHidden { pawsLayer.isHidden = true }
            if hasPawsBacking || pawsLayer.contents != nil {
                pawsLayer.contents = nil
                hasPawsBacking = false
            }
            lastPawsPose = nil
        }

        func hideAndReleaseAll() {
            hideAndReleaseTail()
            if !bodyLayer.isHidden { bodyLayer.isHidden = true }
            if hasBodyBacking || bodyLayer.contents != nil {
                bodyLayer.contents = nil
                hasBodyBacking = false
            }
            bodyLayer.transform = CATransform3DIdentity
            lastBodyPose = nil
            lastBodyDisplayPose = nil
            hideAndReleasePaws()
        }
    }

    private struct BuddySlotFrameContext {
        let settings: CatSettings
        let isDuo: Bool
        let duoSpacing: DuoSpacing
        let spacing: CGFloat
        let canvasSize: CGSize
        let viewSize: CGSize
        let backingScale: CGFloat
        let fullPW: Int
        let fullPH: Int
        let colorSpaceName: CFString?
        let flipped: Bool
        let now: CFTimeInterval
    }

    // 9 dirty-tracked native IOSurface-backed sublayers + 2 GPU sprite containers (exact painter's z-order)
    private let pointerLayer = CatCanvasView.makeSublayer()
    private let deskLayer = CatCanvasView.makeSublayer()
    private let keyGlowContainerLayer = CatCanvasView.makeSublayer(initiallyHidden: true)
    private let leftBuddySlot = BuddyLayerSlot(isRightBuddy: false)
    private let rightBuddySlot = BuddyLayerSlot(isRightBuddy: true)
    private let keycapContainerLayer = CatCanvasView.makeSublayer(initiallyHidden: true)
    private let overlayLayer = CatCanvasView.makeSublayer(initiallyHidden: true)

    private lazy var pointerDelegate = SublayerRenderDelegate(owner: self, kind: .pointer)
    private lazy var deskDelegate = SublayerRenderDelegate(owner: self, kind: .desk)
    private lazy var overlayDelegate = SublayerRenderDelegate(owner: self, kind: .overlay)

    // Reusable GPU CALayers for pressed/glowing keycaps and flying mechanical keycap sprites (0% CPU!)
    private var keyGlowPoolLayers: [CALayer] = []
    private var keycapPoolLayers: [CALayer] = []

    private var lastPointerPose: PointerPose?
    private var lastDeskPose: DeskPose?
    private var lastOverlayPose: OverlayPose?
    private var hasPointerBacking = false
    private var hasDeskBacking = false
    private var hasOverlayBacking = false
    private var lastDeskRenderTime: CFTimeInterval = 0
    private var lastRasterizedViewSize: CGSize = .zero

    private static let srgbColorSpace = CatRenderer.sharedRGBSpace
    private static let disabledLayerActions: [String: CAAction] = [
        "contents": NSNull(),
        "bounds": NSNull(),
        "position": NSNull(),
        "hidden": NSNull(),
        "contentsScale": NSNull(),
        "sublayers": NSNull(),
        "onOrderIn": NSNull(),
        "onOrderOut": NSNull(),
        "transform": NSNull(),
        "opacity": NSNull(),
        "anchorPoint": NSNull()
    ]

    private static func makeSublayer(initiallyHidden: Bool = false) -> CALayer {
        let sub = CALayer()
        sub.isOpaque = false
        sub.backgroundColor = CGColor.clear
        sub.contentsFormat = .RGBA8Uint
        sub.isHidden = initiallyHidden
        sub.actions = disabledLayerActions
        return sub
    }

    private static func pointerCanvasSubRect(
        isDuo: Bool,
        spacing: CGFloat,
        canvasSize: CGSize,
        flipped: Bool
    ) -> CGRect {
        let kbOffsetX: CGFloat = isDuo ? (4.0 + spacing * 0.5) : 0.0
        let unflippedX = max(0, kbOffsetX + 30.0)
        let w = min(96.0, max(1.0, canvasSize.width - unflippedX))
        let x = flipped ? max(0, canvasSize.width - unflippedX - w) : unflippedX
        let topY: CGFloat = 218.0
        return CGRect(x: x, y: topY, width: w, height: min(86.0, max(1.0, canvasSize.height - topY)))
    }

    private static func deskCanvasSubRect(canvasSize: CGSize, hasTallProps: Bool) -> CGRect {
        if hasTallProps {
            return CGRect(origin: .zero, size: canvasSize)
        }
        let topY: CGFloat = 176.0
        return CGRect(x: 0, y: topY, width: canvasSize.width, height: max(1.0, canvasSize.height - topY))
    }

    private static func buddyCanvasSubRect(
        isDuo: Bool,
        spacing: CGFloat,
        isRightBuddy: Bool,
        flipped: Bool
    ) -> CGRect {
        guard isDuo else {
            return CGRect(origin: .zero, size: CatPhysics.soloCanvasSize)
        }
        let canvasWidth: CGFloat = 368.0 + spacing
        let h: CGFloat = 320.0
        let subW: CGFloat = min(canvasWidth, 356.0)
        let unflippedX: CGFloat = isRightBuddy ? (canvasWidth - subW) : 0.0
        let x = flipped ? (canvasWidth - unflippedX - subW) : unflippedX
        return CGRect(x: x, y: 0, width: subW, height: h)
    }

    private static func buddyTailSubRect(
        isDuo: Bool,
        spacing: CGFloat,
        isRightBuddy: Bool,
        mirrorTail: Bool,
        flipped: Bool
    ) -> CGRect {
        let canvasWidth: CGFloat = isDuo ? (368.0 + spacing) : CatPhysics.soloCanvasSize.width
        let xOffset: CGFloat = isDuo ? (isRightBuddy ? (4.0 + spacing) : 4.0) : 0.0
        let localMinX: CGFloat = mirrorTail ? 34.0 : 188.0
        let localMaxX: CGFloat = mirrorTail ? 180.0 : 334.0
        let rawMinX = max(0, xOffset + localMinX)
        let rawMaxX = min(canvasWidth, xOffset + localMaxX)
        let subW = max(1.0, rawMaxX - rawMinX)
        let x = flipped ? (canvasWidth - rawMaxX) : rawMinX
        return CGRect(x: x, y: 122.0, width: subW, height: 148.0)
    }

    private static func buddyBodySubRect(
        isDuo: Bool,
        spacing: CGFloat,
        isRightBuddy: Bool,
        flipped: Bool,
        canSplit: Bool
    ) -> CGRect {
        guard canSplit else {
            return buddyCanvasSubRect(isDuo: isDuo, spacing: spacing, isRightBuddy: isRightBuddy, flipped: flipped)
        }
        let canvasWidth: CGFloat = isDuo ? (368.0 + spacing) : CatPhysics.soloCanvasSize.width
        let xOffset: CGFloat = isDuo ? (isRightBuddy ? (4.0 + spacing) : 4.0) : 0.0
        let rawMinX = max(0, xOffset + 86.0)
        let rawMaxX = min(canvasWidth, xOffset + 282.0)
        let subW = max(1.0, rawMaxX - rawMinX)
        let x = flipped ? (canvasWidth - rawMaxX) : rawMinX
        return CGRect(x: x, y: 16.0, width: subW, height: 248.0)
    }

    private static func buddyPawsSubRect(
        isDuo: Bool,
        spacing: CGFloat,
        isRightBuddy: Bool,
        flipped: Bool
    ) -> CGRect {
        let base = buddyCanvasSubRect(isDuo: isDuo, spacing: spacing, isRightBuddy: isRightBuddy, flipped: flipped)
        return CGRect(x: base.minX, y: 148.0, width: base.width, height: 168.0)
    }

    var isDraggingOrResizing: Bool { isDragging || activeResizeCorner >= 0 }
    var isCursorInsideWindow: Bool { wasCursorInsideWindow }

    override var isFlipped: Bool { true }
    override var isOpaque: Bool { false }
    override var acceptsFirstResponder: Bool { false }
    override var wantsUpdateLayer: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        configureLayerBacking()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureLayerBacking()
    }

    deinit {
        pointerLayer.delegate = nil
        deskLayer.delegate = nil
        leftBuddySlot.detachDelegates()
        rightBuddySlot.detachDelegates()
        overlayLayer.delegate = nil
    }

    private func configureLayerBacking() {
        let settings = CatSettings.shared
        duoEngine.leftPhysics.assignedHat = settings.hat
        duoEngine.leftPhysics.assignedAccessory = settings.accessory
        duoEngine.rightPhysics.assignedHat = settings.partnerHat
        duoEngine.rightPhysics.assignedAccessory = settings.partnerAccessory
        pointerLayer.delegate = pointerDelegate
        deskLayer.delegate = deskDelegate
        leftBuddySlot.attachDelegates(owner: self, tailKind: .leftTail, bodyKind: .leftBuddy, pawsKind: .leftPaws)
        rightBuddySlot.attachDelegates(owner: self, tailKind: .rightTail, bodyKind: .rightBuddy, pawsKind: .rightPaws)
        overlayLayer.delegate = overlayDelegate
        wantsLayer = true
        layerContentsRedrawPolicy = .onSetNeedsDisplay
        if let root = layer {
            ensureSublayersInstalled(in: root)
        }
    }

    private func ensureSublayersInstalled(in rootLayer: CALayer) {
        rootLayer.isOpaque = false
        rootLayer.backgroundColor = CGColor.clear
        rootLayer.actions = Self.disabledLayerActions
        if rootLayer.contents != nil {
            rootLayer.contents = nil
        }
        if pointerLayer.superlayer !== rootLayer
            || deskLayer.superlayer !== rootLayer
            || keyGlowContainerLayer.superlayer !== rootLayer
            || leftBuddySlot.tailLayer.superlayer !== rootLayer
            || leftBuddySlot.bodyLayer.superlayer !== rootLayer
            || leftBuddySlot.pawsLayer.superlayer !== rootLayer
            || rightBuddySlot.tailLayer.superlayer !== rootLayer
            || rightBuddySlot.bodyLayer.superlayer !== rootLayer
            || rightBuddySlot.pawsLayer.superlayer !== rootLayer
            || keycapContainerLayer.superlayer !== rootLayer
            || overlayLayer.superlayer !== rootLayer {
            rootLayer.sublayers = [
                pointerLayer,
                deskLayer,
                keyGlowContainerLayer,
                leftBuddySlot.tailLayer,
                leftBuddySlot.bodyLayer,
                leftBuddySlot.pawsLayer,
                rightBuddySlot.tailLayer,
                rightBuddySlot.bodyLayer,
                rightBuddySlot.pawsLayer,
                keycapContainerLayer,
                overlayLayer
            ]
        }
    }

    private func positionLayer(_ layer: CALayer, with frame: CGRect, transform: CATransform3D = CATransform3DIdentity) {
        let targetBounds = CGRect(origin: .zero, size: frame.size)
        let anchor = layer.anchorPoint
        let targetPos = CGPoint(
            x: frame.minX + frame.width * anchor.x,
            y: frame.minY + frame.height * anchor.y
        )
        if layer.bounds != targetBounds { layer.bounds = targetBounds }
        if layer.position != targetPos { layer.position = targetPos }
        if !CATransform3DEqualToTransform(layer.transform, transform) {
            layer.transform = transform
        }
    }

    private func canUseGPUElasticBody(
        for p: CatPhysics,
        canSplit: Bool,
        now: CFTimeInterval
    ) -> Bool {
        guard canSplit else { return false }
        let mouseMovingAnywhere = (now - InputEngine.shared.lastMouseMoveTime) < 0.45
        if mouseMovingAnywhere || wasCursorInsideWindow { return false }
        return p.lieIntensity.value < 0.05
            && !p.isBlinking
            && !p.isYawning
            && p.petHeadIntensity <= 0.02
            && p.petBodyIntensity <= 0.02
            && p.huntIntensity.value <= 0.02
            && p.accessoryJigglePhase <= 0.32
    }

    func invalidateCachedLayerPoses() {
        lastPointerPose = nil
        lastDeskPose = nil
        leftBuddySlot.invalidateCachedPoses()
        rightBuddySlot.invalidateCachedPoses()
        lastOverlayPose = nil
    }

    fileprivate func drawSublayer(_ kind: CanvasSublayerKind, in ctx: CGContext) {
        let settings = CatSettings.shared
        let isDuo = settings.duoMode
        let spacing = settings.duoSpacing.points
        let canvasWidth = isDuo ? (368.0 + spacing) : CatPhysics.soloCanvasSize.width
        let flipped = settings.flipHorizontal
        let leftPhysics = duoEngine.leftPhysics
        let rightPhysics = duoEngine.rightPhysics
        let leftDuoX: CGFloat = 4.0
        let rightDuoX: CGFloat = 4.0 + spacing

        switch kind {
        case .pointer:
            CatRenderer.drawPointerLayer(
                in: ctx,
                physics: leftPhysics,
                isDuo: isDuo,
                flipped: flipped
            )
        case .desk:
            CatRenderer.drawDeskLayer(
                in: ctx,
                physics: leftPhysics,
                isDuo: isDuo,
                flipped: flipped,
                includePointer: false,
                skipKeyGlow: !leftPhysics.isMarqueeAnimating
            )
        case .leftTail:
            CatRenderer.drawBuddyLayer(
                in: ctx,
                physics: leftPhysics,
                coat: settings.coatTheme,
                eyeTheme: settings.eyeTheme,
                xOffset: isDuo ? leftDuoX : 0.0,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: isDuo,
                pass: .tailOnly
            )
        case .leftBuddy:
            let split = leftBuddySlot.lastBodyPose?.staticState.isSplitMode
                ?? CatRenderer.canSplitBuddyBodyAndPaws(physics: leftPhysics, coat: settings.coatTheme)
            CatRenderer.drawBuddyLayer(
                in: ctx,
                physics: leftPhysics,
                coat: settings.coatTheme,
                eyeTheme: settings.eyeTheme,
                xOffset: isDuo ? leftDuoX : 0.0,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: isDuo,
                pass: split ? .bodyOnly : .full
            )
        case .leftPaws:
            CatRenderer.drawBuddyLayer(
                in: ctx,
                physics: leftPhysics,
                coat: settings.coatTheme,
                eyeTheme: settings.eyeTheme,
                xOffset: isDuo ? leftDuoX : 0.0,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: isDuo,
                pass: .pawsOnly
            )
        case .rightTail:
            CatRenderer.drawBuddyLayer(
                in: ctx,
                physics: rightPhysics,
                coat: settings.partnerCoatTheme,
                eyeTheme: settings.partnerEyeTheme,
                xOffset: rightDuoX,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: true,
                pass: .tailOnly
            )
        case .rightBuddy:
            let split = rightBuddySlot.lastBodyPose?.staticState.isSplitMode
                ?? CatRenderer.canSplitBuddyBodyAndPaws(physics: rightPhysics, coat: settings.partnerCoatTheme)
            CatRenderer.drawBuddyLayer(
                in: ctx,
                physics: rightPhysics,
                coat: settings.partnerCoatTheme,
                eyeTheme: settings.partnerEyeTheme,
                xOffset: rightDuoX,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: true,
                pass: split ? .bodyOnly : .full
            )
        case .rightPaws:
            CatRenderer.drawBuddyLayer(
                in: ctx,
                physics: rightPhysics,
                coat: settings.partnerCoatTheme,
                eyeTheme: settings.partnerEyeTheme,
                xOffset: rightDuoX,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: true,
                pass: .pawsOnly
            )
        case .overlay:
            let status = InputEngine.shared.status
            let needsAttention = status.needsAttention
            CatRenderer.drawOverlayLayer(
                in: ctx,
                leftPhysics: leftPhysics,
                rightPhysics: isDuo ? rightPhysics : nil,
                duoSparks: duoEngine.duoSparks,
                showPermissionPill: needsAttention,
                permissionPillText: needsAttention ? status.permissionPillText : "",
                skipFloatingKeycaps: true
            )
        }
    }

    private func bodyCadenceParams(
        for p: CatPhysics,
        isPartner: Bool,
        canSplit: Bool,
        now: CFTimeInterval,
        isDuo: Bool
    ) -> (minInterval: CFTimeInterval, threshold: CGFloat) {
        let input = InputEngine.shared
        let mouseMovingAnywhere = (now - input.lastMouseMoveTime) < 0.45
        // Standard Mode: full 60 FPS for any cursor movement, hover, blink, yawn, petting, hat jiggle, or hunting
        // (zero hover jump!). Only during pure keyboard typing (mouse stationary outside window) does the subtle
        // 2-4px damped torso bob run at 30 FPS while paws + tail + GPU keycaps remain full 60 FPS.
        if CatSettings.shared.highFrameRate {
            if !canSplit
                || mouseMovingAnywhere
                || wasCursorInsideWindow
                || p.isBlinking
                || p.isYawning
                || p.accessoryJigglePhase > 0.32
                || p.petHeadIntensity > 0.02
                || p.petBodyIntensity > 0.02
                || p.huntIntensity.value > 0.02 {
                return (0, 0.18)
            }
            let ownKeyRecent = isDuo ? (now - p.lastOwnKeyTime < 0.65) : (now - input.lastKeyActivityTime < 0.65)
            if p.leftPawTyping || p.rightPawTyping || ownKeyRecent {
                // GPU elastic bounce/tilt runs full 60 FPS; only heavy 2.5D key-look vector re-bake caps at 20 FPS!
                return (1.0 / 20.0, 0.45)
            }
            return (1.0 / 12.0, 0.45)
        }
        // Eco Mode ("省电模式"): unified jump-free cinema cadence — 24 FPS for both cats on any cursor/typing/interaction, 12 FPS quiet idle.
        if !canSplit
            || mouseMovingAnywhere
            || isBuddyFastActive(p, isPartner: isPartner, now: now, isDuo: isDuo) {
            return (1.0 / 24.0, 0.28)
        }
        return (1.0 / 12.0, 0.42)
    }

    private func isBuddyFastActive(_ p: CatPhysics, isPartner: Bool, now: CFTimeInterval, isDuo: Bool) -> Bool {
        if p.leftPawTyping || p.rightPawTyping { return true }
        let input = InputEngine.shared
        let ownKeyRecent = isDuo ? (now - p.lastOwnKeyTime < 0.65) : (now - input.lastKeyActivityTime < 0.65)
        if ownKeyRecent { return true }
        if !isPartner && (now - input.lastMouseClickTime < 0.65) { return true }
        if !p.sparkles.isEmpty || !p.musicNotes.isEmpty || p.isSoloPlaying { return true }
        if p.petHeadIntensity > 0.02 || p.petBodyIntensity > 0.02
            || p.huntIntensity.value > 0.02 || p.scruffDrag.value > 0.02
            || p.angerIntensity.value > 0.02 || p.dizzyIntensity.value > 0.02
            || p.scruffDizzyIntensity.value > 0.02
            || p.bellyUpBlend > 0.005 || p.downwardDogBlend > 0.005
            || p.snackCheekPuff > 0.005 || p.blepAmount > 0.005
            || p.duoGroomLickPhase > 0.005 || p.accessoryJigglePhase > 0.01
            || p.isBlinking || p.isYawning
            || abs(p.lieIntensity.value - p.lieIntensity.target) > 0.04
            || p.musicHeadphoneIntensity.value > 0.02
            || p.duoPawOverride.left != nil || p.duoPawOverride.right != nil {
            return true
        }
        if (now - input.lastMouseMoveTime < 0.45) && (!isDuo || !isPartner || wasCursorInsideWindow) {
            return true
        }
        return false
    }

    private func updateKeyGlowLayers(
        physics: CatPhysics,
        settings: CatSettings,
        canvasSize: CGSize,
        viewSize: CGSize,
        backingScale: CGFloat,
        flipped: Bool,
        spacing: CGFloat,
        isDuo: Bool
    ) {
        if physics.isMarqueeAnimating || physics.keyGlow.isEmpty {
            if !keyGlowContainerLayer.isHidden {
                keyGlowContainerLayer.isHidden = true
            }
            for layer in keyGlowPoolLayers {
                if !layer.isHidden { layer.isHidden = true }
                if layer.contents != nil { layer.contents = nil }
            }
            return
        }

        var activeKeys: [(PhysicalKey, CGFloat)] = []
        activeKeys.reserveCapacity(physics.keyGlow.count)
        for (k, g) in physics.keyGlow where g > 0.01 {
            activeKeys.append((k, g))
        }
        if activeKeys.isEmpty {
            if !keyGlowContainerLayer.isHidden {
                keyGlowContainerLayer.isHidden = true
            }
            for layer in keyGlowPoolLayers {
                if !layer.isHidden { layer.isHidden = true }
                if layer.contents != nil { layer.contents = nil }
            }
            return
        }

        if keyGlowContainerLayer.isHidden {
            keyGlowContainerLayer.isHidden = false
        }
        if keyGlowContainerLayer.frame != bounds {
            keyGlowContainerLayer.frame = bounds
        }

        while keyGlowPoolLayers.count < activeKeys.count {
            let sub = Self.makeSublayer(initiallyHidden: true)
            keyGlowContainerLayer.addSublayer(sub)
            keyGlowPoolLayers.append(sub)
        }

        let viewScaleX = viewSize.width / canvasSize.width
        let viewScaleY = viewSize.height / canvasSize.height
        let rasterScale = max(viewScaleX, viewScaleY) * backingScale
        let kbOffsetX: CGFloat = isDuo ? (4.0 + spacing * 0.5) : 0.0

        for (idx, entry) in activeKeys.enumerated() {
            let layer = keyGlowPoolLayers[idx]
            guard let sprite = CatRenderer.cachedKeyGlowSprite(
                for: entry.0,
                theme: settings.keyboardTheme,
                eyeTheme: settings.eyeTheme,
                showLegends: settings.showKeyLegends,
                flipped: flipped,
                rasterScale: rasterScale
            ) else {
                if !layer.isHidden { layer.isHidden = true }
                continue
            }

            let rawMinX = sprite.localRect.minX + kbOffsetX
            let rawMaxX = sprite.localRect.maxX + kbOffsetX
            let canvasX = flipped ? (canvasSize.width - rawMaxX) : rawMinX
            let targetFrame = CGRect(
                x: canvasX * viewScaleX,
                y: sprite.localRect.minY * viewScaleY,
                width: sprite.localRect.width * viewScaleX,
                height: sprite.localRect.height * viewScaleY
            )
            if layer.isHidden { layer.isHidden = false }
            if layer.frame != targetFrame { layer.frame = targetFrame }
            layer.contents = sprite.image
            layer.contentsScale = rasterScale
            layer.opacity = Float(min(1.0, max(0.0, entry.1)))
        }

        if keyGlowPoolLayers.count > activeKeys.count {
            for idx in activeKeys.count..<keyGlowPoolLayers.count {
                let layer = keyGlowPoolLayers[idx]
                if !layer.isHidden { layer.isHidden = true }
                if layer.contents != nil { layer.contents = nil }
            }
        }
    }

    private func updateFloatingKeycapLayers(
        badges: [FloatingKeycap],
        canvasSize: CGSize,
        viewSize: CGSize,
        backingScale: CGFloat,
        flipped: Bool,
        spacing: CGFloat,
        isDuo: Bool
    ) {
        if badges.isEmpty {
            if !keycapContainerLayer.isHidden {
                keycapContainerLayer.isHidden = true
            }
            for layer in keycapPoolLayers {
                if !layer.isHidden { layer.isHidden = true }
                if layer.contents != nil { layer.contents = nil }
            }
            return
        }

        if keycapContainerLayer.isHidden {
            keycapContainerLayer.isHidden = false
        }
        if keycapContainerLayer.frame != bounds {
            keycapContainerLayer.frame = bounds
        }

        while keycapPoolLayers.count < badges.count {
            let sub = Self.makeSublayer(initiallyHidden: true)
            sub.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            keycapContainerLayer.addSublayer(sub)
            keycapPoolLayers.append(sub)
        }

        let viewScaleX = viewSize.width / canvasSize.width
        let viewScaleY = viewSize.height / canvasSize.height
        let rasterScale = max(viewScaleX, viewScaleY) * backingScale
        let kbOffsetX: CGFloat = isDuo ? (4.0 + spacing * 0.5) : 0.0

        for (idx, badge) in badges.enumerated() {
            let layer = keycapPoolLayers[idx]
            guard let sprite = CatRenderer.cachedFloatingKeycapSprite(label: badge.label, rasterScale: rasterScale) else {
                if !layer.isHidden { layer.isHidden = true }
                continue
            }

            let progress = badge.age / badge.lifetime
            let scale: CGFloat
            if badge.age < 0.09 {
                let t = badge.age / 0.09
                scale = 0.72 + 0.38 * sin(t * .pi * 0.65)
            } else if badge.age < 0.18 {
                let t = (badge.age - 0.09) / 0.09
                scale = 1.10 - 0.10 * t
            } else {
                scale = 1.0
            }
            let alpha: Float = Float(progress < 0.62 ? 1.0 : max(0, 1.0 - (progress - 0.62) / 0.38))

            let rawCanvasX = badge.position.x + kbOffsetX
            let canvasX = flipped ? (canvasSize.width - rawCanvasX) : rawCanvasX
            let canvasY = badge.position.y
            let angle = flipped ? -badge.rotation : badge.rotation

            let targetBounds = CGRect(
                origin: .zero,
                size: CGSize(width: sprite.size.width * viewScaleX, height: sprite.size.height * viewScaleY)
            )
            let targetPos = CGPoint(x: canvasX * viewScaleX, y: canvasY * viewScaleY)
            if layer.isHidden { layer.isHidden = false }
            if layer.bounds != targetBounds { layer.bounds = targetBounds }
            if layer.position != targetPos { layer.position = targetPos }
            layer.contents = sprite.image
            layer.contentsScale = rasterScale
            layer.opacity = alpha
            layer.transform = CATransform3DScale(CATransform3DMakeRotation(angle, 0, 0, 1), scale, scale, 1)
        }

        if keycapPoolLayers.count > badges.count {
            for idx in badges.count..<keycapPoolLayers.count {
                let layer = keycapPoolLayers[idx]
                if !layer.isHidden { layer.isHidden = true }
                if layer.contents != nil { layer.contents = nil }
            }
        }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let root = layer {
            ensureSublayersInstalled(in: root)
            if let backingScale = window?.backingScaleFactor {
                root.contentsScale = backingScale
            }
        }
        invalidateCachedLayerPoses()
        needsDisplay = true
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        if let root = layer, let backingScale = window?.backingScaleFactor {
            root.contentsScale = backingScale
        }
        invalidateCachedLayerPoses()
        needsDisplay = true
    }

    private func currentRenderContextMetrics() -> (backingScale: CGFloat, fullPW: Int, fullPH: Int, colorSpace: CGColorSpace, csName: CFString?) {
        let backingScale = window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 2.0
        let fullPW = max(1, Int(round(bounds.width * backingScale)))
        let fullPH = max(1, Int(round(bounds.height * backingScale)))
        let colorSpace = Self.srgbColorSpace
        return (backingScale, fullPW, fullPH, colorSpace, colorSpace.name)
    }

    private func buddySlotAppearance(for slot: BuddyLayerSlot, settings: CatSettings) -> (
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        hat: CatHat,
        accessory: CatAccessory,
        canSplit: Bool
    ) {
        let physics = slot.isRightBuddy ? duoEngine.rightPhysics : duoEngine.leftPhysics
        let coat = slot.isRightBuddy ? settings.partnerCoatTheme : settings.coatTheme
        let eyeTheme = slot.isRightBuddy ? settings.partnerEyeTheme : settings.eyeTheme
        let hat = slot.isRightBuddy ? settings.partnerHat : settings.hat
        let accessory = slot.isRightBuddy ? settings.partnerAccessory : settings.accessory
        let canSplit = CatRenderer.canSplitBuddyBodyAndPaws(physics: physics, coat: coat)
        return (physics, coat, eyeTheme, hat, accessory, canSplit)
    }

    private func buddySlotGeometries(
        for slot: BuddyLayerSlot,
        physics: CatPhysics,
        canSplit: Bool,
        ctx: BuddySlotFrameContext
    ) -> (tail: SublayerSliceGeometry, body: SublayerSliceGeometry, paws: SublayerSliceGeometry) {
        let tailGeo = SublayerSliceGeometry.compute(
            subRect: Self.buddyTailSubRect(
                isDuo: ctx.isDuo,
                spacing: ctx.spacing,
                isRightBuddy: slot.isRightBuddy,
                mirrorTail: physics.mirrorTail,
                flipped: ctx.flipped
            ),
            canvasSize: ctx.canvasSize,
            fullPW: ctx.fullPW,
            fullPH: ctx.fullPH,
            backingScale: ctx.backingScale
        )
        let bodyGeo = SublayerSliceGeometry.compute(
            subRect: Self.buddyBodySubRect(
                isDuo: ctx.isDuo,
                spacing: ctx.spacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped,
                canSplit: canSplit
            ),
            canvasSize: ctx.canvasSize,
            fullPW: ctx.fullPW,
            fullPH: ctx.fullPH,
            backingScale: ctx.backingScale
        )
        let pawsGeo = SublayerSliceGeometry.compute(
            subRect: Self.buddyPawsSubRect(
                isDuo: ctx.isDuo,
                spacing: ctx.spacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped
            ),
            canvasSize: ctx.canvasSize,
            fullPW: ctx.fullPW,
            fullPH: ctx.fullPH,
            backingScale: ctx.backingScale
        )
        return (tailGeo, bodyGeo, pawsGeo)
    }

    private func stretchBuddySlot(_ slot: BuddyLayerSlot, ctx: BuddySlotFrameContext) {
        let app = buddySlotAppearance(for: slot, settings: ctx.settings)
        let geos = buddySlotGeometries(for: slot, physics: app.physics, canSplit: app.canSplit, ctx: ctx)
        if !slot.tailLayer.isHidden && slot.tailLayer.frame != geos.tail.frame {
            slot.tailLayer.frame = geos.tail.frame
        }
        if slot.isRightBuddy && slot.bodyLayer.isHidden {
            slot.bodyLayer.isHidden = false
        }
        positionLayer(slot.bodyLayer, with: geos.body.frame, transform: CATransform3DIdentity)
        if !slot.pawsLayer.isHidden && slot.pawsLayer.frame != geos.paws.frame {
            slot.pawsLayer.frame = geos.paws.frame
        }
    }

    private func updateBuddySlot(_ slot: BuddyLayerSlot, ctx: BuddySlotFrameContext) -> Bool {
        let app = buddySlotAppearance(for: slot, settings: ctx.settings)
        let geos = buddySlotGeometries(for: slot, physics: app.physics, canSplit: app.canSplit, ctx: ctx)
        var didRasterizeHeavy = false

        // a. Fast Tail Sublayer (uncapped 30-60 FPS, ~0.04ms, behind body!)
        if !app.canSplit {
            slot.hideAndReleaseTail()
        } else {
            if slot.tailLayer.isHidden { slot.tailLayer.isHidden = false }
            if slot.tailLayer.contentsScale != ctx.backingScale { slot.tailLayer.contentsScale = ctx.backingScale }
            if slot.tailLayer.frame != geos.tail.frame { slot.tailLayer.frame = geos.tail.frame }
            let tailPose = BuddyTailPose(
                physics: app.physics,
                coat: app.coat,
                duoMode: ctx.isDuo,
                duoSpacing: ctx.duoSpacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped,
                size: ctx.viewSize,
                pixelSize: (geos.tail.pixelWidth, geos.tail.pixelHeight),
                colorSpaceName: ctx.colorSpaceName
            )
            if slot.lastTailPose == nil || !slot.hasTailBacking || tailPose.visiblyDiffers(from: slot.lastTailPose!) {
                slot.tailDelegate?.geometry = geos.tail
                slot.tailDelegate?.backingScale = ctx.backingScale
                slot.tailLayer.setNeedsDisplay()
                slot.hasTailBacking = true
                slot.lastTailPose = tailPose
            }
        }

        // b. Body Sublayer (tight 196x248pt body-only rect; GPU elastic bounce during pure typing & idle breathing!)
        if slot.bodyLayer.isHidden { slot.bodyLayer.isHidden = false }
        if slot.bodyLayer.contentsScale != ctx.backingScale { slot.bodyLayer.contentsScale = ctx.backingScale }
        let viewScaleX = ctx.viewSize.width / ctx.canvasSize.width
        let viewScaleY = ctx.viewSize.height / ctx.canvasSize.height
        let bodyPose = BuddyBodyPose(
            physics: app.physics,
            coat: app.coat,
            eyeTheme: app.eyeTheme,
            hat: app.hat,
            accessory: app.accessory,
            duoMode: ctx.isDuo,
            duoSpacing: ctx.duoSpacing,
            isRightBuddy: slot.isRightBuddy,
            isSplitMode: app.canSplit,
            flipped: ctx.flipped,
            christmasActive: ctx.settings.effectiveChristmasActive,
            christmasInteractions: ctx.settings.christmasInteractions,
            size: ctx.viewSize,
            pixelSize: (geos.body.pixelWidth, geos.body.pixelHeight),
            colorSpaceName: ctx.colorSpaceName
        )
        let mustRedraw = slot.lastBodyPose == nil
            || !slot.hasBodyBacking
            || bodyPose.staticState != slot.lastBodyPose!.staticState
            || bodyPose.hasEffects
            || slot.lastBodyPose!.hasEffects
        let allowElastic = canUseGPUElasticBody(for: app.physics, canSplit: app.canSplit, now: ctx.now)
        let cadence = bodyCadenceParams(
            for: app.physics,
            isPartner: slot.isRightBuddy,
            canSplit: app.canSplit,
            now: ctx.now,
            isDuo: ctx.isDuo
        )
        let exitingElastic = !allowElastic && !CATransform3DIsIdentity(slot.bodyLayer.transform)
        let shouldRedraw: Bool
        if mustRedraw {
            shouldRedraw = true
        } else if allowElastic {
            shouldRedraw = (ctx.now - slot.lastBodyRenderTime >= cadence.minInterval)
                && bodyPose.requiresVectorRedraw(from: slot.lastBodyPose!, pixelThreshold: cadence.threshold)
        } else if exitingElastic, let baked = slot.lastBodyPose {
            shouldRedraw = bodyPose.visiblyDiffers(from: baked, pixelThreshold: cadence.threshold)
                || bodyPose.elasticDiffers(from: baked)
        } else if ctx.now - slot.lastBodyRenderTime >= cadence.minInterval {
            shouldRedraw = bodyPose.visiblyDiffers(from: slot.lastBodyPose!, pixelThreshold: cadence.threshold)
        } else {
            shouldRedraw = false
        }
        if shouldRedraw {
            positionLayer(slot.bodyLayer, with: geos.body.frame, transform: CATransform3DIdentity)
            slot.bodyDelegate?.geometry = geos.body
            slot.bodyDelegate?.backingScale = ctx.backingScale
            slot.bodyLayer.setNeedsDisplay()
            slot.hasBodyBacking = true
            slot.lastBodyPose = bodyPose
            slot.lastBodyDisplayPose = bodyPose
            slot.lastBodyRenderTime = ctx.now
            didRasterizeHeavy = true
        } else if allowElastic, let baked = slot.lastBodyPose {
            let t = bodyPose.gpuElasticTransform(
                from: baked,
                viewScaleX: viewScaleX,
                viewScaleY: viewScaleY,
                flipped: ctx.flipped
            )
            positionLayer(slot.bodyLayer, with: geos.body.frame, transform: t)
            slot.lastBodyDisplayPose = bodyPose
        } else {
            positionLayer(slot.bodyLayer, with: geos.body.frame, transform: CATransform3DIdentity)
            slot.lastBodyDisplayPose = slot.lastBodyPose
        }

        // c. Fast Paws Sublayer (uncapped 30-60 FPS, ~0.2ms, tight lower rect!)
        if !app.canSplit {
            slot.hideAndReleasePaws()
        } else {
            if slot.pawsLayer.isHidden { slot.pawsLayer.isHidden = false }
            if slot.pawsLayer.contentsScale != ctx.backingScale { slot.pawsLayer.contentsScale = ctx.backingScale }
            if slot.pawsLayer.frame != geos.paws.frame { slot.pawsLayer.frame = geos.paws.frame }
            let pawsPose = BuddyPawsPose(
                physics: app.physics,
                coat: app.coat,
                duoMode: ctx.isDuo,
                duoSpacing: ctx.duoSpacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped,
                size: ctx.viewSize,
                pixelSize: (geos.paws.pixelWidth, geos.paws.pixelHeight),
                colorSpaceName: ctx.colorSpaceName
            )
            if slot.lastPawsPose == nil || !slot.hasPawsBacking || pawsPose.visiblyDiffers(from: slot.lastPawsPose!) {
                slot.pawsDelegate?.geometry = geos.paws
                slot.pawsDelegate?.backingScale = ctx.backingScale
                slot.pawsLayer.setNeedsDisplay()
                slot.hasPawsBacking = true
                slot.lastPawsPose = pawsPose
            }
        }

        return didRasterizeHeavy
    }

    private func buddySlotNeedsDisplay(_ slot: BuddyLayerSlot, ctx: BuddySlotFrameContext) -> Bool {
        if slot.bodyLayer.isHidden || !slot.hasBodyBacking { return true }
        guard let prevBody = slot.lastBodyPose else { return true }
        let app = buddySlotAppearance(for: slot, settings: ctx.settings)
        let bodyGeo = SublayerSliceGeometry.compute(
            subRect: Self.buddyBodySubRect(
                isDuo: ctx.isDuo,
                spacing: ctx.spacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped,
                canSplit: app.canSplit
            ),
            canvasSize: ctx.canvasSize,
            fullPW: ctx.fullPW,
            fullPH: ctx.fullPH,
            backingScale: ctx.backingScale
        )
        let curBody = BuddyBodyPose(
            physics: app.physics,
            coat: app.coat,
            eyeTheme: app.eyeTheme,
            hat: app.hat,
            accessory: app.accessory,
            duoMode: ctx.isDuo,
            duoSpacing: ctx.duoSpacing,
            isRightBuddy: slot.isRightBuddy,
            isSplitMode: app.canSplit,
            flipped: ctx.flipped,
            christmasActive: ctx.settings.effectiveChristmasActive,
            christmasInteractions: ctx.settings.christmasInteractions,
            size: ctx.viewSize,
            pixelSize: (bodyGeo.pixelWidth, bodyGeo.pixelHeight),
            colorSpaceName: ctx.colorSpaceName
        )
        if curBody.staticState != prevBody.staticState || curBody.hasEffects || prevBody.hasEffects {
            return true
        }
        let allowElastic = canUseGPUElasticBody(for: app.physics, canSplit: app.canSplit, now: ctx.now)
        let cadence = bodyCadenceParams(
            for: app.physics,
            isPartner: slot.isRightBuddy,
            canSplit: app.canSplit,
            now: ctx.now,
            isDuo: ctx.isDuo
        )
        if allowElastic {
            if (ctx.now - slot.lastBodyRenderTime >= cadence.minInterval)
                && curBody.requiresVectorRedraw(from: prevBody, pixelThreshold: cadence.threshold) {
                return true
            }
            if curBody.elasticDiffers(from: slot.lastBodyDisplayPose ?? prevBody) { return true }
        } else {
            if !CATransform3DIsIdentity(slot.bodyLayer.transform) { return true }
            if ctx.now - slot.lastBodyRenderTime >= cadence.minInterval {
                if curBody.visiblyDiffers(from: prevBody, pixelThreshold: cadence.threshold) { return true }
            }
        }

        if app.canSplit {
            if slot.tailLayer.isHidden || !slot.hasTailBacking { return true }
            let tailGeo = SublayerSliceGeometry.compute(
                subRect: Self.buddyTailSubRect(
                    isDuo: ctx.isDuo,
                    spacing: ctx.spacing,
                    isRightBuddy: slot.isRightBuddy,
                    mirrorTail: app.physics.mirrorTail,
                    flipped: ctx.flipped
                ),
                canvasSize: ctx.canvasSize,
                fullPW: ctx.fullPW,
                fullPH: ctx.fullPH,
                backingScale: ctx.backingScale
            )
            guard let prevTail = slot.lastTailPose else { return true }
            let curTail = BuddyTailPose(
                physics: app.physics,
                coat: app.coat,
                duoMode: ctx.isDuo,
                duoSpacing: ctx.duoSpacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped,
                size: ctx.viewSize,
                pixelSize: (tailGeo.pixelWidth, tailGeo.pixelHeight),
                colorSpaceName: ctx.colorSpaceName
            )
            if curTail.visiblyDiffers(from: prevTail) { return true }

            if slot.pawsLayer.isHidden || !slot.hasPawsBacking { return true }
            let pawsGeo = SublayerSliceGeometry.compute(
                subRect: Self.buddyPawsSubRect(
                    isDuo: ctx.isDuo,
                    spacing: ctx.spacing,
                    isRightBuddy: slot.isRightBuddy,
                    flipped: ctx.flipped
                ),
                canvasSize: ctx.canvasSize,
                fullPW: ctx.fullPW,
                fullPH: ctx.fullPH,
                backingScale: ctx.backingScale
            )
            guard let prevPaws = slot.lastPawsPose else { return true }
            let curPaws = BuddyPawsPose(
                physics: app.physics,
                coat: app.coat,
                duoMode: ctx.isDuo,
                duoSpacing: ctx.duoSpacing,
                isRightBuddy: slot.isRightBuddy,
                flipped: ctx.flipped,
                size: ctx.viewSize,
                pixelSize: (pawsGeo.pixelWidth, pawsGeo.pixelHeight),
                colorSpaceName: ctx.colorSpaceName
            )
            if curPaws.visiblyDiffers(from: prevPaws) { return true }
        } else if !slot.tailLayer.isHidden || !slot.pawsLayer.isHidden {
            return true
        }

        return false
    }

    override func updateLayer() {
        autoreleasepool {
            guard let rootLayer = self.layer else { return }
            let settings = CatSettings.shared
            let isDuo = settings.duoMode
            let duoSpacing = settings.duoSpacing
            let spacing = duoSpacing.points
            let canvasWidth = isDuo ? (368.0 + spacing) : CatPhysics.soloCanvasSize.width
            let canvasSize = isDuo ? CGSize(width: canvasWidth, height: 320.0) : CatPhysics.soloCanvasSize
            guard canvasSize.width > 0, canvasSize.height > 0, bounds.width > 0, bounds.height > 0 else { return }

            let metrics = currentRenderContextMetrics()
            let backingScale = metrics.backingScale
            let fullPW = metrics.fullPW
            let fullPH = metrics.fullPH
            let csName = metrics.csName

            let now = CACurrentMediaTime()
            let status = InputEngine.shared.status
            let flipped = settings.flipHorizontal
            let viewSize = bounds.size
            let leftPhysics = duoEngine.leftPhysics
            let rightPhysics = duoEngine.rightPhysics
            if leftPhysics.assignedHat != settings.hat {
                leftPhysics.assignedHat = settings.hat
            }
            if leftPhysics.assignedAccessory != settings.accessory {
                leftPhysics.assignedAccessory = settings.accessory
            }
            if rightPhysics.assignedHat != settings.partnerHat {
                rightPhysics.assignedHat = settings.partnerHat
            }
            if rightPhysics.assignedAccessory != settings.partnerAccessory {
                rightPhysics.assignedAccessory = settings.partnerAccessory
            }

            let frameCtx = BuddySlotFrameContext(
                settings: settings,
                isDuo: isDuo,
                duoSpacing: duoSpacing,
                spacing: spacing,
                canvasSize: canvasSize,
                viewSize: viewSize,
                backingScale: backingScale,
                fullPW: fullPW,
                fullPH: fullPH,
                colorSpaceName: csName,
                flipped: flipped,
                now: now
            )

            CATransaction.begin()
            CATransaction.setDisableActions(true)

            ensureSublayersInstalled(in: rootLayer)
            if rootLayer.contentsScale != backingScale {
                rootLayer.contentsScale = backingScale
            }

            let fullCanvasRect = CGRect(origin: .zero, size: canvasSize)
            let fullGeo = SublayerSliceGeometry.compute(
                subRect: fullCanvasRect,
                canvasSize: canvasSize,
                fullPW: fullPW,
                fullPH: fullPH,
                backingScale: backingScale
            )
            let pointerGeo = SublayerSliceGeometry.compute(
                subRect: Self.pointerCanvasSubRect(isDuo: isDuo, spacing: spacing, canvasSize: canvasSize, flipped: flipped),
                canvasSize: canvasSize,
                fullPW: fullPW,
                fullPH: fullPH,
                backingScale: backingScale
            )
            let hasTallDeskProps = (settings.effectiveChristmasActive && settings.christmasDeskDecor)
                || NightCompanionRenderer.isVisible(settings: settings)
            let deskGeo = SublayerSliceGeometry.compute(
                subRect: Self.deskCanvasSubRect(canvasSize: canvasSize, hasTallProps: hasTallDeskProps),
                canvasSize: canvasSize,
                fullPW: fullPW,
                fullPH: fullPH,
                backingScale: backingScale
            )

            // Interactive corner-drag GPU stretch preview: avoid reallocating backing stores every drag pixel!
            let canGPUStretchHeavyLayers = activeResizeCorner >= 0
                && lastRasterizedViewSize.width > 0
                && hasPointerBacking
                && hasDeskBacking
                && leftBuddySlot.hasBodyBacking
                && (!isDuo || rightBuddySlot.hasBodyBacking)
                && abs(viewSize.width / lastRasterizedViewSize.width - 1.0) < 0.22

            if canGPUStretchHeavyLayers {
                if pointerLayer.frame != pointerGeo.frame { pointerLayer.frame = pointerGeo.frame }
                if deskLayer.frame != deskGeo.frame { deskLayer.frame = deskGeo.frame }
                stretchBuddySlot(leftBuddySlot, ctx: frameCtx)
                if isDuo {
                    stretchBuddySlot(rightBuddySlot, ctx: frameCtx)
                }
            } else {
                var rasterizedHeavy = false

                // 0. Pointer Sublayer (tiny 96x86pt mouse/trackpad — moving mouse NEVER triggers keyboard redraw!)
                if pointerLayer.contentsScale != backingScale { pointerLayer.contentsScale = backingScale }
                if pointerLayer.frame != pointerGeo.frame { pointerLayer.frame = pointerGeo.frame }
                let pointerPose = PointerPose(
                    physics: leftPhysics,
                    settings: settings,
                    size: viewSize,
                    pixelSize: (pointerGeo.pixelWidth, pointerGeo.pixelHeight),
                    colorSpaceName: csName
                )
                if lastPointerPose == nil || !hasPointerBacking || pointerPose.visiblyDiffers(from: lastPointerPose!) {
                    pointerDelegate.geometry = pointerGeo
                    pointerDelegate.backingScale = backingScale
                    pointerLayer.setNeedsDisplay()
                    hasPointerBacking = true
                    lastPointerPose = pointerPose
                    rasterizedHeavy = true
                }

                // 1. Desk Sublayer (keyboard + festive/night props — instant keyDown/Up flash, 15 FPS glow fade!)
                if deskLayer.contentsScale != backingScale { deskLayer.contentsScale = backingScale }
                if deskLayer.frame != deskGeo.frame { deskLayer.frame = deskGeo.frame }
                let deskPose = DeskPose(
                    duoEngine: duoEngine,
                    settings: settings,
                    size: viewSize,
                    pixelSize: (deskGeo.pixelWidth, deskGeo.pixelHeight),
                    colorSpaceName: csName
                )
                let glowInterval: CFTimeInterval = settings.highFrameRate ? (1.0 / 30.0) : (1.0 / 15.0)
                let allowGlowDecay = (now - lastDeskRenderTime >= glowInterval)
                if lastDeskPose == nil || !hasDeskBacking || deskPose.visiblyDiffers(from: lastDeskPose!, allowGlowDecay: allowGlowDecay) {
                    deskDelegate.geometry = deskGeo
                    deskDelegate.backingScale = backingScale
                    deskLayer.setNeedsDisplay()
                    hasDeskBacking = true
                    lastDeskPose = deskPose
                    lastDeskRenderTime = now
                    rasterizedHeavy = true
                }

                // 2. Left Buddy Tail + Body + Fast Paws Sublayers
                if updateBuddySlot(leftBuddySlot, ctx: frameCtx) {
                    rasterizedHeavy = true
                }

                // 3. Right Buddy Tail + Body + Fast Paws Sublayers — hidden with nil contents in Solo Mode!
                if !isDuo {
                    rightBuddySlot.hideAndReleaseAll()
                } else if updateBuddySlot(rightBuddySlot, ctx: frameCtx) {
                    rasterizedHeavy = true
                }

                if rasterizedHeavy {
                    lastRasterizedViewSize = viewSize
                }
            }

            // 3b. GPU-Composited Active Keycap Glow Sublayers (0% deskLayer CPU during typing!)
            updateKeyGlowLayers(
                physics: leftPhysics,
                settings: settings,
                canvasSize: canvasSize,
                viewSize: viewSize,
                backingScale: backingScale,
                flipped: flipped,
                spacing: spacing,
                isDuo: isDuo
            )

            // 4. GPU-Composited Floating Keycap Sublayers (0% CPU rasterization, 0 full-canvas overlay allocations!)
            updateFloatingKeycapLayers(
                badges: leftPhysics.floatingKeycaps,
                canvasSize: canvasSize,
                viewSize: viewSize,
                backingScale: backingScale,
                flipped: flipped,
                spacing: spacing,
                isDuo: isDuo
            )

            // 5. Overlay Sublayer — hidden with nil contents & ZERO backing store 99%+ of the time (including during typing!)
            let hasOverlay = OverlayPose.hasOverlayContent(duoEngine: duoEngine, settings: settings, status: status)
            if !hasOverlay {
                if !overlayLayer.isHidden { overlayLayer.isHidden = true }
                if hasOverlayBacking || overlayLayer.contents != nil {
                    overlayLayer.contents = nil
                    hasOverlayBacking = false
                }
                lastOverlayPose = nil
            } else {
                if overlayLayer.isHidden { overlayLayer.isHidden = false }
                if overlayLayer.contentsScale != backingScale { overlayLayer.contentsScale = backingScale }
                if overlayLayer.frame != fullGeo.frame { overlayLayer.frame = fullGeo.frame }
                let overlayPose = OverlayPose(
                    duoEngine: duoEngine,
                    settings: settings,
                    status: status,
                    size: viewSize,
                    pixelSize: (fullGeo.pixelWidth, fullGeo.pixelHeight),
                    colorSpaceName: csName
                )
                if lastOverlayPose == nil || !hasOverlayBacking || overlayPose.visiblyDiffers(from: lastOverlayPose!) {
                    overlayDelegate.geometry = fullGeo
                    overlayDelegate.backingScale = backingScale
                    overlayLayer.setNeedsDisplay()
                    hasOverlayBacking = true
                    lastOverlayPose = overlayPose
                }
            }

            CATransaction.commit()
        }
    }

    func poseNeedsDisplay() -> Bool {
        let settings = CatSettings.shared
        let isDuo = settings.duoMode
        let duoSpacing = settings.duoSpacing
        let spacing = duoSpacing.points
        let canvasWidth = isDuo ? (368.0 + spacing) : CatPhysics.soloCanvasSize.width
        let canvasSize = isDuo ? CGSize(width: canvasWidth, height: 320.0) : CatPhysics.soloCanvasSize
        guard canvasSize.width > 0, canvasSize.height > 0, bounds.width > 0, bounds.height > 0 else { return false }

        let leftPhysics = duoEngine.leftPhysics
        if !leftPhysics.floatingKeycaps.isEmpty || !keycapContainerLayer.isHidden {
            return true
        }
        if !leftPhysics.isMarqueeAnimating && (!leftPhysics.keyGlow.isEmpty || !keyGlowContainerLayer.isHidden) {
            return true
        }

        let metrics = currentRenderContextMetrics()
        let fullPW = metrics.fullPW
        let fullPH = metrics.fullPH
        let backingScale = metrics.backingScale
        let csName = metrics.csName

        let now = CACurrentMediaTime()
        let status = InputEngine.shared.status
        let flipped = settings.flipHorizontal
        let viewSize = bounds.size

        let frameCtx = BuddySlotFrameContext(
            settings: settings,
            isDuo: isDuo,
            duoSpacing: duoSpacing,
            spacing: spacing,
            canvasSize: canvasSize,
            viewSize: viewSize,
            backingScale: backingScale,
            fullPW: fullPW,
            fullPH: fullPH,
            colorSpaceName: csName,
            flipped: flipped,
            now: now
        )

        let fullGeo = SublayerSliceGeometry.compute(
            subRect: CGRect(origin: .zero, size: canvasSize),
            canvasSize: canvasSize,
            fullPW: fullPW,
            fullPH: fullPH,
            backingScale: backingScale
        )
        let pointerGeo = SublayerSliceGeometry.compute(
            subRect: Self.pointerCanvasSubRect(isDuo: isDuo, spacing: spacing, canvasSize: canvasSize, flipped: flipped),
            canvasSize: canvasSize,
            fullPW: fullPW,
            fullPH: fullPH,
            backingScale: backingScale
        )
        guard let prevPointer = lastPointerPose, hasPointerBacking else { return true }
        let curPointer = PointerPose(
            physics: leftPhysics,
            settings: settings,
            size: viewSize,
            pixelSize: (pointerGeo.pixelWidth, pointerGeo.pixelHeight),
            colorSpaceName: csName
        )
        if curPointer.visiblyDiffers(from: prevPointer) { return true }

        let hasTallDeskProps = (settings.effectiveChristmasActive && settings.christmasDeskDecor)
            || NightCompanionRenderer.isVisible(settings: settings)
        let deskGeo = SublayerSliceGeometry.compute(
            subRect: Self.deskCanvasSubRect(canvasSize: canvasSize, hasTallProps: hasTallDeskProps),
            canvasSize: canvasSize,
            fullPW: fullPW,
            fullPH: fullPH,
            backingScale: backingScale
        )

        guard let prevDesk = lastDeskPose, hasDeskBacking else { return true }
        let curDesk = DeskPose(
            duoEngine: duoEngine,
            settings: settings,
            size: viewSize,
            pixelSize: (deskGeo.pixelWidth, deskGeo.pixelHeight),
            colorSpaceName: csName
        )
        let glowInterval: CFTimeInterval = settings.highFrameRate ? (1.0 / 30.0) : (1.0 / 15.0)
        if curDesk.visiblyDiffers(from: prevDesk, allowGlowDecay: now - lastDeskRenderTime >= glowInterval) {
            return true
        }

        if buddySlotNeedsDisplay(leftBuddySlot, ctx: frameCtx) {
            return true
        }

        if isDuo {
            if buddySlotNeedsDisplay(rightBuddySlot, ctx: frameCtx) {
                return true
            }
        } else if !rightBuddySlot.tailLayer.isHidden || !rightBuddySlot.bodyLayer.isHidden || !rightBuddySlot.pawsLayer.isHidden {
            return true
        }

        let hasOverlay = OverlayPose.hasOverlayContent(duoEngine: duoEngine, settings: settings, status: status)
        if hasOverlay {
            if overlayLayer.isHidden { return true }
            guard let prevOverlay = lastOverlayPose else { return true }
            let curOverlay = OverlayPose(
                duoEngine: duoEngine,
                settings: settings,
                status: status,
                size: viewSize,
                pixelSize: (fullGeo.pixelWidth, fullGeo.pixelHeight),
                colorSpaceName: csName
            )
            if curOverlay.visiblyDiffers(from: prevOverlay) { return true }
        } else if !overlayLayer.isHidden {
            return true
        }

        return false
    }

    func canvasPoint(fromScreenPoint screenPt: CGPoint) -> CGPoint? {
        guard let win = window else { return nil }
        let frame = win.frame
        guard frame.contains(screenPt) else { return nil }
        let canvasSize = CatPhysics.activeCanvasSize
        let localX = (screenPt.x - frame.minX) / frame.width * canvasSize.width
        // Convert bottom-up screen Y to flipped top-down canvas Y
        let localY = (frame.maxY - screenPt.y) / frame.height * canvasSize.height
        return CGPoint(x: localX, y: localY)
    }

    private func setCustomCursor(_ cursor: NSCursor) {
        cursor.set()
        hasCustomCursor = true
    }

    private func resetCursorIfNeeded() {
        if hasCustomCursor {
            NSCursor.arrow.set()
            hasCustomCursor = false
        }
    }

    func dismissEditBoxIfNeeded() {
        guard CatSettings.shared.isEditMode, !isDraggingOrResizing else { return }
        CatSettings.shared.isEditMode = false
        needsDisplay = true
        updateHoverAndClickThrough(force: true)
    }

    /// Smart click-through & petting stroke check with O(1) early-exit when cursor is outside window.
    func updateHoverAndClickThrough(force: Bool = false) {
        guard let win = window else { return }
        if isDraggingOrResizing {
            win.ignoresMouseEvents = false
            return
        }

        // Skip WindowServer IPC (NSEvent.mouseLocation) when cursor is already stationary outside window
        if !force
            && !wasCursorInsideWindow
            && win.ignoresMouseEvents
            && !hasCustomCursor
            && (CACurrentMediaTime() - InputEngine.shared.lastMouseMoveTime > 0.15) {
            return
        }

        let screenPt = NSEvent.mouseLocation
        let winFrame = win.frame
        if !winFrame.contains(screenPt) {
            if !wasCursorInsideWindow && win.ignoresMouseEvents && !hasCustomCursor {
                return
            }
            wasCursorInsideWindow = false
            lastHoverCanvasPt = nil
            lastHoverWasPartner = false
            lastBodyHoverPt = nil
            lastBodyHoverWasPartner = false
            bodyStrokeAccumulator = 0
            duoEngine.leftPhysics.updateTailHover(canvasPoint: nil)
            duoEngine.rightPhysics.updateTailHover(canvasPoint: nil)
            if !win.ignoresMouseEvents {
                win.ignoresMouseEvents = true
            }
            resetCursorIfNeeded()
            return
        }

        wasCursorInsideWindow = true
        let canvasSize = CatPhysics.activeCanvasSize
        let pt = CGPoint(
            x: (screenPt.x - winFrame.minX) / winFrame.width * canvasSize.width,
            y: (winFrame.maxY - screenPt.y) / winFrame.height * canvasSize.height
        )

        let settings = CatSettings.shared
        if settings.isEditMode {
            lastBodyHoverPt = nil
            lastBodyHoverWasPartner = false
            bodyStrokeAccumulator = 0
            let editHit = CatRenderer.hitTestEditOverlay(point: pt)
            win.ignoresMouseEvents = (editHit < 0)
            if editHit == 10 || editHit == 11 || editHit == 13 {
                setCustomCursor(.pointingHand)
            } else if editHit >= 0 && editHit <= 3 {
                setCustomCursor(.crosshair)
            } else if editHit == 12 {
                setCustomCursor(.openHand)
            } else {
                resetCursorIfNeeded()
            }
            return
        }

        let catPt = settings.flipHorizontal
            ? CGPoint(x: canvasSize.width - pt.x, y: pt.y)
            : pt
        let showPill = InputEngine.shared.status.needsAttention
        let (zone, isPartner) = CatRenderer.hitTestDuo(
            point: catPt,
            leftPhysics: duoEngine.leftPhysics,
            rightPhysics: duoEngine.rightPhysics,
            showPermissionPill: showPill
        )
        let leftDuoX: CGFloat = 4.0
        let rightDuoX: CGFloat = 4.0 + settings.duoSpacing.points
        if settings.duoMode {
            duoEngine.leftPhysics.updateTailHover(canvasPoint: CGPoint(x: catPt.x - leftDuoX, y: catPt.y))
            duoEngine.rightPhysics.updateTailHover(canvasPoint: CGPoint(x: catPt.x - rightDuoX, y: catPt.y))
        } else {
            duoEngine.leftPhysics.updateTailHover(canvasPoint: catPt)
        }

        // Petting triggers strictly on the buddy's head (routed independently in Duo Mode)!
        if zone == .head {
            if lastHoverWasPartner != isPartner {
                lastHoverCanvasPt = nil
            }
            if let prev = lastHoverCanvasPt {
                let delta = hypot(catPt.x - prev.x, catPt.y - prev.y)
                if delta > 1.2 && delta < 80 {
                    let targetPhysics = isPartner ? duoEngine.rightPhysics : duoEngine.leftPhysics
                    let localPt: CGPoint
                    if settings.duoMode {
                        localPt = CGPoint(x: catPt.x - (isPartner ? rightDuoX : leftDuoX), y: catPt.y)
                    } else {
                        localPt = catPt
                    }
                    targetPhysics.registerPetStroke(canvasPoint: localPt, delta: delta, isHead: true)
                }
            }
            lastHoverCanvasPt = catPt
            lastHoverWasPartner = isPartner
        } else {
            lastHoverCanvasPt = nil
            lastHoverWasPartner = false
        }

        // Body-stroke playful interaction works in BOTH fullClickThrough and normal modes!
        if zone == .body {
            if lastBodyHoverWasPartner != isPartner {
                lastBodyHoverPt = nil
                bodyStrokeAccumulator = 0
            }
            if let prev = lastBodyHoverPt {
                let delta = hypot(catPt.x - prev.x, catPt.y - prev.y)
                if delta > 1.2 && delta < 80 {
                    bodyStrokeAccumulator += delta
                    let now = CACurrentMediaTime()
                    if bodyStrokeAccumulator >= 55.0 && (now - lastBodyInteractTime) >= 3.5 {
                        bodyStrokeAccumulator = 0
                        lastBodyInteractTime = now
                        if settings.duoMode {
                            duoEngine.triggerInteraction(preferPartner: isPartner)
                        } else {
                            physics.triggerSoloPlayInteraction()
                        }
                        onWakeActive?()
                        needsDisplay = true
                    }
                }
            }
            lastBodyHoverPt = catPt
            lastBodyHoverWasPartner = isPartner
        } else {
            lastBodyHoverPt = nil
            lastBodyHoverWasPartner = false
            bodyStrokeAccumulator = 0
        }

        // Smart Click-Through & Lock Position logic (hold Option ⌥ to temporarily unlock!)
        let optionHeld = NSEvent.modifierFlags.contains(.option)
        if settings.fullClickThrough && !optionHeld {
            // Keep permission pill clickable only if permission isn't granted yet
            win.ignoresMouseEvents = (zone != .permissionPill)
            if zone == .permissionPill {
                setCustomCursor(.pointingHand)
            } else {
                resetCursorIfNeeded()
            }
        } else {
            let shouldCapture = (zone != .none)
            if win.ignoresMouseEvents == shouldCapture {
                win.ignoresMouseEvents = !shouldCapture
            }
            let locked = settings.lockPosition && !optionHeld
            if zone == .christmasGift || zone == .christmasTree || zone == .christmasMug || zone == .permissionPill {
                setCustomCursor(.pointingHand)
            } else if zone == .head || (zone == .body && !locked) {
                setCustomCursor(.openHand)
            } else {
                resetCursorIfNeeded()
            }
        }
    }

    override func mouseDown(with event: NSEvent) {
        guard let win = window else { return }
        let screenPt = NSEvent.mouseLocation
        let showPill = InputEngine.shared.status.needsAttention
        let settings = CatSettings.shared
        let canvasSize = CatPhysics.activeCanvasSize

        if let pt = canvasPoint(fromScreenPoint: screenPt) {
            if settings.isEditMode {
                let hit = CatRenderer.hitTestEditOverlay(point: pt)
                if hit == 10 {
                    settings.flipHorizontal.toggle()
                    needsDisplay = true
                    return
                }
                if hit == 11 {
                    dismissEditBoxIfNeeded()
                    return
                }
                if hit == 13 {
                    (win as? OverlayWindow)?.applyScale(1.0)
                    needsDisplay = true
                    return
                }
                if hit >= 0 && hit <= 3 {
                    activeResizeCorner = hit
                    resizeStartFrame = win.frame
                    // Anchor the opposite corner in screen space (AppKit Y is bottom-up)
                    let f = win.frame
                    switch hit {
                    case 0: resizeAnchorScreenPt = CGPoint(x: f.maxX, y: f.minY) // dragging TL -> anchor BR
                    case 1: resizeAnchorScreenPt = CGPoint(x: f.minX, y: f.minY) // dragging TR -> anchor BL
                    case 2: resizeAnchorScreenPt = CGPoint(x: f.maxX, y: f.maxY) // dragging BL -> anchor TR
                    default: resizeAnchorScreenPt = CGPoint(x: f.minX, y: f.maxY) // dragging BR -> anchor TL
                    }
                    return
                }
            }

            let catPt = settings.flipHorizontal
                ? CGPoint(x: canvasSize.width - pt.x, y: pt.y)
                : pt
            let hit = CatRenderer.hitTestDuo(
                point: catPt,
                leftPhysics: duoEngine.leftPhysics,
                rightPhysics: duoEngine.rightPhysics,
                showPermissionPill: showPill
            )
            let zone = hit.zone
            if zone == .permissionPill {
                onRequestPermission?()
                return
            }
            if zone == .christmasGift {
                handleChristmasGiftClick()
                return
            }
            if zone == .christmasTree {
                handleChristmasTreeClick()
                return
            }
            if zone == .christmasMug {
                handleHotCocoaMugClick()
                return
            }

            // Double-clicking the buddy triggers a playful interaction (Duo interaction or Solo playful hop/wave)!
            if event.clickCount == 2 && !settings.isEditMode && (zone == .head || zone == .body) {
                if settings.duoMode {
                    duoEngine.triggerInteraction(preferPartner: hit.isPartner)
                } else {
                    physics.triggerSoloPlayInteraction()
                }
                onWakeActive?()
                needsDisplay = true
                return
            }
        }

        let optionHeld = event.modifierFlags.contains(.option) || NSEvent.modifierFlags.contains(.option)
        if settings.lockPosition && !settings.isEditMode && !optionHeld {
            return
        }

        isDragging = true
        dragStartScreenPt = screenPt
        dragStartWindowOrigin = win.frame.origin
        duoEngine.setDragging(true, dragDx: 0, dragDy: 0)
        setCustomCursor(.closedHand)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let win = window else { return }
        let currentScreenPt = NSEvent.mouseLocation
        let canvasSize = CatPhysics.activeCanvasSize
        if activeResizeCorner >= 0 {
            autoreleasepool {
                let dx = abs(currentScreenPt.x - resizeAnchorScreenPt.x)
                let dy = abs(currentScreenPt.y - resizeAnchorScreenPt.y)
                let sx = dx / canvasSize.width
                let sy = dy / canvasSize.height
                let newScale = max(0.40, min(2.50, max(sx, sy)))
                let newW = canvasSize.width * newScale
                let newH = canvasSize.height * newScale
                let originX = (activeResizeCorner == 0 || activeResizeCorner == 2)
                    ? (resizeAnchorScreenPt.x - newW)
                    : resizeAnchorScreenPt.x
                let originY = (activeResizeCorner == 2 || activeResizeCorner == 3)
                    ? (resizeAnchorScreenPt.y - newH)
                    : resizeAnchorScreenPt.y
                CatSettings.shared.setScale(newScale, persist: false)
                win.setFrame(CGRect(x: originX, y: originY, width: newW, height: newH), display: false)
                needsDisplay = true
            }
            return
        }
        guard isDragging else { return }
        let prevOrigin = win.frame.origin
        let newOrigin = CGPoint(
            x: dragStartWindowOrigin.x + (currentScreenPt.x - dragStartScreenPt.x),
            y: dragStartWindowOrigin.y + (currentScreenPt.y - dragStartScreenPt.y)
        )
        let stepDx = newOrigin.x - prevOrigin.x
        let stepDy = newOrigin.y - prevOrigin.y
        let dragDx = CatSettings.shared.flipHorizontal ? -stepDx : stepDx
        duoEngine.setDragging(true, dragDx: dragDx, dragDy: stepDy)
        win.setFrameOrigin(newOrigin)
    }

    override func mouseUp(with event: NSEvent) {
        guard let win = window else { return }
        if activeResizeCorner >= 0 {
            activeResizeCorner = -1
            invalidateCachedLayerPoses()
            needsDisplay = true
            CatSettings.shared.persistScale()
            OverlayWindow.saveWindowOrigin(win.frame.origin)
            updateHoverAndClickThrough(force: true)
            return
        }
        guard isDragging else { return }
        isDragging = false
        duoEngine.setDragging(false)
        setCustomCursor(.openHand)
        OverlayWindow.saveWindowOrigin(win.frame.origin)
    }

    override func rightMouseDown(with event: NSEvent) {
        onRightClickMenu?(event)
    }

    private func handleChristmasGiftClick() {
        let settings = CatSettings.shared
        let outcome = ChristmasStageController.shared.handleGiftOrKeepsakeClick(settings: settings)
        switch outcome {
        case .none:
            return
        case .pounced:
            duoEngine.leftPhysics.wakeGently()
            if settings.duoMode {
                duoEngine.rightPhysics.wakeGently()
                duoEngine.triggerGiftPounce(unwrapped: false, prize: nil)
            } else {
                physics.triggerGiftPounce(unwrapped: false, prize: nil)
            }
            KeySoundEngine.shared.playHolidayChime(.bellTap, forcePlay: true)
        case .unwrapped(let prize, let isNew):
            duoEngine.leftPhysics.wakeGently()
            if settings.duoMode {
                duoEngine.rightPhysics.wakeGently()
                duoEngine.triggerGiftPounce(unwrapped: true, prize: prize)
            } else {
                physics.triggerGiftPounce(unwrapped: true, prize: prize)
            }
            KeySoundEngine.shared.playHolidayChime(
                prize.isSecretRare ? .treeStar : .giftUnwrap,
                volume: isNew ? 0.80 : 0.72,
                forcePlay: true
            )
            onChristmasGiftChanged?()
        case .keepsakeTapped(let prize):
            duoEngine.leftPhysics.wakeGently()
            if settings.duoMode {
                duoEngine.rightPhysics.wakeGently()
                duoEngine.triggerGiftPounce(unwrapped: false, prize: prize)
            } else {
                physics.triggerGiftPounce(unwrapped: false, prize: prize)
            }
            KeySoundEngine.shared.playHolidayChime(.bellTap, volume: 0.56, forcePlay: true)
        }
        invalidateCachedLayerPoses()
        needsDisplay = true
        onWakeActive?()
    }

    private func handleChristmasTreeClick() {
        let settings = CatSettings.shared
        let kbOffsetX: CGFloat = settings.duoMode ? (4.0 + settings.duoSpacing.points * 0.5) : 0.0
        let treeTarget = CGPoint(x: kbOffsetX + 31.0, y: 242.0)
        ChristmasStageController.shared.handleMiniChristmasTreeClick()
        KeySoundEngine.shared.playHolidayChime(.christmasTree, volume: 0.76, forcePlay: true)
        duoEngine.leftPhysics.triggerDeskPropGlance(worldTarget: treeTarget)
        if settings.duoMode {
            duoEngine.rightPhysics.triggerDeskPropGlance(worldTarget: treeTarget)
        }
        invalidateCachedLayerPoses()
        needsDisplay = true
        onWakeActive?()
    }

    private func handleHotCocoaMugClick() {
        let settings = CatSettings.shared
        let kbOffsetX: CGFloat = settings.duoMode ? (4.0 + settings.duoSpacing.points * 0.5) : 0.0
        let mugTarget = CGPoint(x: kbOffsetX + 334.0, y: 218.0)
        ChristmasStageController.shared.handleHotCocoaMugClick()
        KeySoundEngine.shared.playHolidayChime(.cocoaMug, volume: 0.78, forcePlay: true)
        duoEngine.leftPhysics.triggerDeskPropGlance(worldTarget: mugTarget)
        if settings.duoMode {
            duoEngine.rightPhysics.triggerDeskPropGlance(worldTarget: mugTarget)
        }
        invalidateCachedLayerPoses()
        needsDisplay = true
        onWakeActive?()
    }

    override func magnify(with event: NSEvent) {
        let settings = CatSettings.shared
        guard !settings.lockPosition || settings.isEditMode else {
            super.magnify(with: event)
            return
        }
        let factor = max(0.75, min(1.35, 1.0 + event.magnification))
        let newScale = settings.scale * factor
        (window as? OverlayWindow)?.applyScale(newScale, persist: false)
    }

    override func scrollWheel(with event: NSEvent) {
        // Ignore inertial momentum phase so zooming stops crisply when fingers lift
        guard event.momentumPhase.isEmpty else { return }
        let settings = CatSettings.shared
        guard settings.isEditMode || event.modifierFlags.contains(.option) else {
            super.scrollWheel(with: event)
            return
        }
        let rawDelta = event.hasPreciseScrollingDeltas
            ? event.scrollingDeltaY * 0.004
            : event.scrollingDeltaY * 0.03
        guard abs(rawDelta) > 0.0005 else { return }
        let newScale = settings.scale * (1.0 + rawDelta)
        (window as? OverlayWindow)?.applyScale(newScale, persist: false)
    }
}

final class OverlayWindow: NSPanel {
    fileprivate static let posXKey = "kkPaw.PosX"
    fileprivate static let posYKey = "kkPaw.PosY"
    fileprivate static let legacyKKcatPosXKey = "KKcat.PosX"
    fileprivate static let legacyKKcatPosYKey = "KKcat.PosY"
    fileprivate static let legacyKuroPosXKey = "KuroCat.PosX"
    fileprivate static let legacyKuroPosYKey = "KuroCat.PosY"

    let catView = CatCanvasView()
    private var pendingScalePersistWorkItem: DispatchWorkItem?

    init() {
        let scale = CatSettings.shared.scale
        let canvasSize = CatPhysics.activeCanvasSize
        let size = CGSize(
            width: canvasSize.width * scale,
            height: canvasSize.height * scale
        )
        let origin = OverlayWindow.initialOrigin(for: size)

        super.init(
            contentRect: CGRect(origin: origin, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        title = "kkPaw"
        sharingType = .readOnly
        isOpaque = false
        backgroundColor = .clear
        colorSpace = .sRGB
        hasShadow = false
        isMovable = false
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        acceptsMouseMovedEvents = true
        ignoresMouseEvents = true

        applyWindowLevelAndBehavior()
        applyEffectiveOpacity(hiddenByFullscreen: false)

        catView.frame = CGRect(origin: .zero, size: size)
        catView.autoresizingMask = [.width, .height]
        catView.wantsLayer = true
        catView.layerContentsRedrawPolicy = .onSetNeedsDisplay
        contentView = catView
    }

    func applyEffectiveOpacity(hiddenByFullscreen: Bool = false) {
        let clamped = max(0.3, min(1.0, CatSettings.shared.windowOpacity))
        alphaValue = hiddenByFullscreen ? 0.0 : CGFloat(clamped)
    }

    func applyWindowLevelAndBehavior() {
        if CatSettings.shared.fullScreenOverlay {
            level = .statusBar
            collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        } else {
            level = .floating
            collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        }
    }

    func applyScale(_ newScale: CGFloat, persist: Bool = true) {
        let clampedScale = max(0.40, min(2.50, newScale))
        CatSettings.shared.setScale(clampedScale, persist: persist)
        let oldFrame = frame
        let canvasSize = CatPhysics.activeCanvasSize
        let newSize = CGSize(
            width: canvasSize.width * clampedScale,
            height: canvasSize.height * clampedScale
        )
        // Anchor bottom-center so scaling stays grounded even when resting beside the Dock
        var newOrigin = CGPoint(
            x: (oldFrame.midX - newSize.width * 0.5).rounded(),
            y: oldFrame.minY
        )
        if let sf = Self.bestScreen(for: oldFrame, fallback: screen)?.frame {
            let minX = sf.minX - newSize.width * 0.35
            let maxX = sf.maxX - newSize.width * 0.65
            if minX <= maxX {
                newOrigin.x = max(minX, min(maxX, newOrigin.x))
            }
            let minY = sf.minY - newSize.height * 0.25
            let maxY = sf.maxY - newSize.height * 0.25
            if minY <= maxY {
                newOrigin.y = max(minY, min(maxY, newOrigin.y))
            }
        }
        setFrame(CGRect(origin: newOrigin, size: newSize), display: true)
        catView.needsDisplay = true
        pendingScalePersistWorkItem?.cancel()
        if persist {
            pendingScalePersistWorkItem = nil
            Self.saveWindowOrigin(newOrigin)
        } else {
            let work = DispatchWorkItem { [weak self] in
                guard let self else { return }
                self.pendingScalePersistWorkItem = nil
                CatSettings.shared.persistScale()
                Self.saveWindowOrigin(self.frame.origin)
            }
            pendingScalePersistWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
        }
    }

    /// Resizes window width when toggling Duo Mode or changing Duo spacing while preserving the
    /// exact horizontal center (shared keyboard anchor) and vertical position (never yanking above the Dock).
    func syncCanvasSizeForDuoMode() {
        let scale = CatSettings.shared.scale
        let canvasSize = CatPhysics.activeCanvasSize
        let oldFrame = frame
        let newSize = CGSize(
            width: canvasSize.width * scale,
            height: canvasSize.height * scale
        )
        var newOrigin = CGPoint(
            x: (oldFrame.midX - newSize.width * 0.5).rounded(),
            y: oldFrame.minY
        )
        if let sf = Self.bestScreen(for: oldFrame, fallback: screen)?.frame {
            let minX = sf.minX - newSize.width * 0.35
            let maxX = sf.maxX - newSize.width * 0.65
            if minX <= maxX {
                newOrigin.x = max(minX, min(maxX, newOrigin.x))
            }
        }
        setFrame(CGRect(origin: newOrigin, size: newSize), display: true)
        catView.needsDisplay = true
        Self.saveWindowOrigin(newOrigin)
    }

    /// Ensures at least 60% of the window lies within some connected `NSScreen.visibleFrame`;
    /// if not (e.g. external monitor unplugged or resolution changed), clamps onto mouse/main screen and saves.
    func clampToVisibleScreens() {
        let current = frame
        if Self.isSufficientlyVisibleOnAnyScreen(current) {
            return
        }
        guard let targetScreen = Self.screenContainingMouse() ?? screen ?? NSScreen.main ?? NSScreen.screens.first else {
            return
        }
        let vis = targetScreen.visibleFrame
        let clampedOrigin = CGPoint(
            x: max(vis.minX, min(vis.maxX - current.width, current.origin.x)),
            y: max(vis.minY, min(vis.maxY - current.height, current.origin.y))
        )
        setFrameOrigin(clampedOrigin)
        catView.needsDisplay = true
        Self.saveWindowOrigin(clampedOrigin)
    }

    func resetPosition() {
        let targetScreen = Self.screenContainingMouse() ?? screen ?? NSScreen.main ?? NSScreen.screens.first
        let origin = Self.defaultOrigin(for: frame.size, on: targetScreen)
        setFrameOrigin(origin)
        catView.needsDisplay = true
        Self.saveWindowOrigin(origin)
    }

    /// Spawns a persistent interactive 3D Christmas blind box on the desk, wakes the
    /// companion(s) from deep sleep if needed, plays a festive chime, and forces a render.
    func spawnInteractiveChristmasGift() {
        let settings = CatSettings.shared
        catView.duoEngine.leftPhysics.wakeGently()
        if settings.duoMode {
            catView.duoEngine.rightPhysics.wakeGently()
        }
        ChristmasStageController.shared.spawnInteractiveGift(settings: settings)
        KeySoundEngine.shared.playHolidayChime(.giftUnwrap, forcePlay: true)
        catView.invalidateCachedLayerPoses()
        catView.needsDisplay = true
        catView.updateHoverAndClickThrough(force: true)
        catView.onWakeActive?()
    }

    fileprivate static func saveWindowOrigin(_ origin: CGPoint) {
        let d = UserDefaults.standard
        d.set(Double(origin.x), forKey: posXKey)
        d.set(Double(origin.y), forKey: posYKey)
    }

    private static func screenContainingMouse() -> NSScreen? {
        let mouseLoc = NSEvent.mouseLocation
        if let exact = NSScreen.screens.first(where: { $0.frame.contains(mouseLoc) }) {
            return exact
        }
        return NSScreen.screens.first(where: { $0.frame.insetBy(dx: -1, dy: -1).contains(mouseLoc) })
    }

    private static func bestScreen(for rect: CGRect, fallback: NSScreen?) -> NSScreen? {
        var best: NSScreen?
        var bestArea: CGFloat = 0
        for s in NSScreen.screens {
            let inter = rect.intersection(s.frame)
            if !inter.isNull {
                let area = inter.width * inter.height
                if area > bestArea {
                    bestArea = area
                    best = s
                }
            }
        }
        return best ?? fallback ?? screenContainingMouse() ?? NSScreen.main ?? NSScreen.screens.first
    }

    private static func isSufficientlyVisibleOnAnyScreen(_ rect: CGRect) -> Bool {
        for s in NSScreen.screens {
            let bounds = s.frame
            let maxPossibleArea = max(1.0, min(rect.width, bounds.width) * min(rect.height, bounds.height))
            let inter = rect.intersection(bounds)
            if !inter.isNull && (inter.width * inter.height) >= maxPossibleArea * 0.55 {
                return true
            }
        }
        return false
    }

    private static func initialOrigin(for size: CGSize) -> CGPoint {
        let d = UserDefaults.standard
        let savedOrigin: CGPoint?
        if d.object(forKey: posXKey) != nil && d.object(forKey: posYKey) != nil {
            savedOrigin = CGPoint(x: CGFloat(d.double(forKey: posXKey)),
                                  y: CGFloat(d.double(forKey: posYKey)))
        } else if d.object(forKey: legacyKKcatPosXKey) != nil && d.object(forKey: legacyKKcatPosYKey) != nil {
            let migrated = CGPoint(x: CGFloat(d.double(forKey: legacyKKcatPosXKey)),
                                   y: CGFloat(d.double(forKey: legacyKKcatPosYKey)))
            saveWindowOrigin(migrated)
            savedOrigin = migrated
        } else if d.object(forKey: legacyKuroPosXKey) != nil && d.object(forKey: legacyKuroPosYKey) != nil {
            let migrated = CGPoint(x: CGFloat(d.double(forKey: legacyKuroPosXKey)),
                                   y: CGFloat(d.double(forKey: legacyKuroPosYKey)))
            saveWindowOrigin(migrated)
            savedOrigin = migrated
        } else if let legacy = d.persistentDomain(forName: "com.kang.kkcat"),
                  let x = (legacy[legacyKKcatPosXKey] as? NSNumber)?.doubleValue ?? (legacy[legacyKuroPosXKey] as? NSNumber)?.doubleValue,
                  let y = (legacy[legacyKKcatPosYKey] as? NSNumber)?.doubleValue ?? (legacy[legacyKuroPosYKey] as? NSNumber)?.doubleValue {
            let migrated = CGPoint(x: CGFloat(x), y: CGFloat(y))
            saveWindowOrigin(migrated)
            savedOrigin = migrated
        } else {
            savedOrigin = nil
        }

        if let saved = savedOrigin {
            let rect = CGRect(origin: saved, size: size)
            if isSufficientlyVisibleOnAnyScreen(rect) {
                return saved
            }
        }
        return defaultOrigin(for: size)
    }

    private static func defaultOrigin(for size: CGSize, on targetScreen: NSScreen? = nil) -> CGPoint {
        let vis = (targetScreen ?? screenContainingMouse() ?? NSScreen.main ?? NSScreen.screens.first)?.visibleFrame
            ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        let rawX = vis.maxX - size.width - 28
        let rawY = vis.minY + 18
        return CGPoint(
            x: max(vis.minX, min(vis.maxX - size.width, rawX)),
            y: max(vis.minY, min(vis.maxY - size.height, rawY))
        )
    }
}

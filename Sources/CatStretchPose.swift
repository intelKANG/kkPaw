import Foundation
import CoreGraphics

extension CatRenderer {

    // MARK: - 15-Coat Body Type Proportions for Photo-Accurate Downward-Dog Stretch

    private struct StretchBodySpec {
        let rumpDrop: CGFloat
        let ribBulge: CGFloat
        let rumpPlush: CGFloat
        let groinDrop: CGFloat
        let bellySag: CGFloat
        let chestDrop: CGFloat
        let headScale: CGFloat
        let jowlDrop: CGFloat
        let napeLift: CGFloat
        let spanBonus: CGFloat
        let frontReach: CGFloat
        let hockHeight: CGFloat
        let metatarsusDX: CGFloat
        let ankleWidth: CGFloat
        let pawPadLength: CGFloat
        let limbThicknessScale: CGFloat
        let tailWidth: CGFloat
        let earScale: CGFloat
        let snubMuzzle: Bool
        let isLongPlume: Bool
        let isLightCoat: Bool
        let useCoolAO: Bool

        static func forCoat(_ coat: CatCoatTheme) -> StretchBodySpec {
            switch coat {
            // MARK: Tier 1 — Big Chonk (大胖: 大头) & Chubby (胖: Milkee)
            case .goldenDatou:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: 10.2, rumpPlush: 8.4, groinDrop: 9.2,
                    bellySag: 6.5, chestDrop: 4.2, headScale: 1.12, jowlDrop: 3.4, napeLift: -5.0,
                    spanBonus: 1.0, frontReach: 90.5, hockHeight: 18.8, metatarsusDX: 16.0,
                    ankleWidth: 12.4, pawPadLength: 14.0, limbThicknessScale: 1.22, tailWidth: 15.2,
                    earScale: 0.90, snubMuzzle: false, isLongPlume: false, isLightCoat: false, useCoolAO: false
                )
            case .silverShaded:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: 6.8, rumpPlush: 5.8, groinDrop: 6.2,
                    bellySag: 4.2, chestDrop: 2.8, headScale: 1.08, jowlDrop: 2.3, napeLift: -3.4,
                    spanBonus: 0.5, frontReach: 93.0, hockHeight: 19.6, metatarsusDX: 16.5,
                    ankleWidth: 11.6, pawPadLength: 13.8, limbThicknessScale: 1.14, tailWidth: 13.8,
                    earScale: 0.93, snubMuzzle: false, isLongPlume: false, isLightCoat: true, useCoolAO: true
                )

            // MARK: Tier 2 — Medium-Chubby (中胖: 咪咪 / 一哥) & Slightly-Plush Long (微胖修长: 泰戈尔)
            case .exoticMimi:
                return StretchBodySpec(
                    rumpDrop: 2.0, ribBulge: 2.2, rumpPlush: 2.0, groinDrop: 2.0,
                    bellySag: 0.7, chestDrop: 1.0, headScale: 1.05, jowlDrop: 1.4, napeLift: -1.4,
                    spanBonus: -0.5, frontReach: 95.0, hockHeight: 19.8, metatarsusDX: 16.4,
                    ankleWidth: 10.8, pawPadLength: 13.3, limbThicknessScale: 1.05, tailWidth: 12.6,
                    earScale: 0.85, snubMuzzle: true, isLongPlume: false, isLightCoat: false, useCoolAO: false
                )
            case .chinchillaYige:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: 5.0, rumpPlush: 4.4, groinDrop: 4.5,
                    bellySag: 2.6, chestDrop: 2.0, headScale: 1.06, jowlDrop: 1.8, napeLift: -2.5,
                    spanBonus: 0.5, frontReach: 94.0, hockHeight: 20.0, metatarsusDX: 16.6,
                    ankleWidth: 11.3, pawPadLength: 13.6, limbThicknessScale: 1.10, tailWidth: 15.4,
                    earScale: 0.92, snubMuzzle: false, isLongPlume: true, isLightCoat: true, useCoolAO: true
                )
            case .ragdollTagore:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: 3.8, rumpPlush: 3.5, groinDrop: 3.4,
                    bellySag: 1.8, chestDrop: 1.5, headScale: 1.04, jowlDrop: 1.2, napeLift: -1.8,
                    spanBonus: 2.0, frontReach: 96.5, hockHeight: 20.8, metatarsusDX: 17.0,
                    ankleWidth: 11.0, pawPadLength: 13.8, limbThicknessScale: 1.07, tailWidth: 14.6,
                    earScale: 0.98, snubMuzzle: false, isLongPlume: true, isLightCoat: true, useCoolAO: false
                )

            // MARK: Tier 3 — Dwarf Short-Legged Sausage (微圆矮脚: 多比)
            case .munchkinDobby:
                return StretchBodySpec(
                    rumpDrop: 22.5, ribBulge: 2.8, rumpPlush: 2.8, groinDrop: 3.8,
                    bellySag: 2.0, chestDrop: 1.6, headScale: 1.01, jowlDrop: 0.8, napeLift: -1.0,
                    spanBonus: 2.5, frontReach: 80.0, hockHeight: 12.8, metatarsusDX: 10.0,
                    ankleWidth: 10.0, pawPadLength: 11.4, limbThicknessScale: 0.96, tailWidth: 11.2,
                    earScale: 0.98, snubMuzzle: false, isLongPlume: false, isLightCoat: true, useCoolAO: false
                )

            // MARK: Tier 4 — Skinny / Lithe / Sighthound Cats (瘦精精苗条猫梯队)
            case .tabbyMittens:
                return StretchBodySpec(
                    rumpDrop: -1.5, ribBulge: -7.6, rumpPlush: -6.4, groinDrop: -10.2,
                    bellySag: -6.2, chestDrop: -4.6, headScale: 0.89, jowlDrop: -2.0, napeLift: 3.0,
                    spanBonus: 3.0, frontReach: 106.5, hockHeight: 24.4, metatarsusDX: 19.2,
                    ankleWidth: 8.2, pawPadLength: 13.2, limbThicknessScale: 0.80, tailWidth: 8.8,
                    earScale: 1.06, snubMuzzle: false, isLongPlume: false, isLightCoat: false, useCoolAO: false
                )
            case .devonRex:
                return StretchBodySpec(
                    rumpDrop: -2.0, ribBulge: -7.2, rumpPlush: -6.0, groinDrop: -9.8,
                    bellySag: -5.8, chestDrop: -4.5, headScale: 0.88, jowlDrop: -2.1, napeLift: 3.2,
                    spanBonus: 2.8, frontReach: 105.5, hockHeight: 24.5, metatarsusDX: 19.2,
                    ankleWidth: 8.0, pawPadLength: 13.0, limbThicknessScale: 0.79, tailWidth: 8.4,
                    earScale: 1.28, snubMuzzle: false, isLongPlume: false, isLightCoat: true, useCoolAO: false
                )
            case .siamese:
                return StretchBodySpec(
                    rumpDrop: -1.2, ribBulge: -4.4, rumpPlush: -3.8, groinDrop: -6.0,
                    bellySag: -3.6, chestDrop: -2.8, headScale: 0.93, jowlDrop: -1.4, napeLift: 2.0,
                    spanBonus: 2.0, frontReach: 102.0, hockHeight: 23.2, metatarsusDX: 18.5,
                    ankleWidth: 9.0, pawPadLength: 13.4, limbThicknessScale: 0.87, tailWidth: 9.4,
                    earScale: 1.14, snubMuzzle: false, isLongPlume: false, isLightCoat: true, useCoolAO: false
                )

            // MARK: Tier 5 — Balanced Standard & Trim-Standard Cats (标准匀称梯队)
            case .tabbyNaonao:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: -0.8, rumpPlush: 0.4, groinDrop: 0.6,
                    bellySag: 0.3, chestDrop: -1.6, headScale: 0.91, jowlDrop: -1.0, napeLift: 1.2,
                    spanBonus: 1.0, frontReach: 99.0, hockHeight: 22.0, metatarsusDX: 17.8,
                    ankleWidth: 9.6, pawPadLength: 13.5, limbThicknessScale: 0.91, tailWidth: 10.0,
                    earScale: 1.02, snubMuzzle: false, isLongPlume: false, isLightCoat: false, useCoolAO: false
                )
            case .blueWhiteGougou:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: -1.6, rumpPlush: -1.2, groinDrop: -1.8,
                    bellySag: -1.0, chestDrop: -1.0, headScale: 0.99, jowlDrop: 0.0, napeLift: 0.4,
                    spanBonus: 0.5, frontReach: 99.0, hockHeight: 22.0, metatarsusDX: 17.6,
                    ankleWidth: 10.2, pawPadLength: 13.5, limbThicknessScale: 0.97, tailWidth: 12.0,
                    earScale: 0.95, snubMuzzle: false, isLongPlume: false, isLightCoat: true, useCoolAO: true
                )
            case .silverWuhua:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: 1.2, rumpPlush: 1.1, groinDrop: 0.9,
                    bellySag: 0.4, chestDrop: 0.4, headScale: 1.01, jowlDrop: 0.3, napeLift: -0.4,
                    spanBonus: 0.5, frontReach: 97.5, hockHeight: 21.4, metatarsusDX: 17.4,
                    ankleWidth: 10.6, pawPadLength: 13.5, limbThicknessScale: 1.01, tailWidth: 11.6,
                    earScale: 1.00, snubMuzzle: false, isLongPlume: false, isLightCoat: true, useCoolAO: true
                )
            case .orangeWhite, .shorthair, .classicBlack:
                return StretchBodySpec(
                    rumpDrop: 0.0, ribBulge: 0.0, rumpPlush: 0.0, groinDrop: 0.0,
                    bellySag: 0.0, chestDrop: 0.0, headScale: 1.00, jowlDrop: 0.0, napeLift: 0.0,
                    spanBonus: 0.0, frontReach: 98.0, hockHeight: 21.5, metatarsusDX: 17.5,
                    ankleWidth: 10.6, pawPadLength: 13.5, limbThicknessScale: 1.00, tailWidth: 11.8,
                    earScale: 1.00, snubMuzzle: false, isLongPlume: false, isLightCoat: false, useCoolAO: false
                )
            }
        }
    }

    // MARK: - Cached Gradients for Zero Per-Frame Allocations

    private static let stretchRagdollSaddleGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x6D5543, 0.58).cgColor,
            RGBA.hex(0x8D7562, 0.25).cgColor,
            RGBA.hex(0xEAE3D9, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.54, 1.0]
    )

    private static let stretchRagdollHaunchGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x463226, 0.80).cgColor,
            RGBA.hex(0x5E4738, 0.38).cgColor,
            RGBA.hex(0x5E4738, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )

    private static let stretchCoolLightAOGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x8FA1BA, 0.28).cgColor,
            RGBA.hex(0xA6B5C9, 0.13).cgColor,
            RGBA.hex(0xA6B5C9, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )

    private static let stretchWarmLightAOGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x9E8770, 0.22).cgColor,
            RGBA.hex(0xB8A38D, 0.10).cgColor,
            RGBA.hex(0xB8A38D, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )

    private static let stretchCoolGroinAOGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x8597B0, 0.30).cgColor,
            RGBA.hex(0x9EAEBF, 0.12).cgColor,
            RGBA.hex(0x9EAEBF, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )

    private static let stretchWarmGroinAOGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x6E5640, 0.24).cgColor,
            RGBA.hex(0x8F765E, 0.09).cgColor,
            RGBA.hex(0x8F765E, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )

    private static let stretchSiameseToastedGrad: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x9E826A, 0.34).cgColor,
            RGBA.hex(0xC9B39B, 0.14).cgColor,
            RGBA.hex(0xF6EFE4, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )

    private static var stretchShoulderBlendGradCache: [CatCoatTheme: CGGradient] = [:]
    private static var stretchWhiteMittenGradCache: [CatCoatTheme: CGGradient] = [:]

    private static func stretchShoulderBlendGrad(for coat: CatCoatTheme) -> CGGradient? {
        if let cached = stretchShoulderBlendGradCache[coat] { return cached }
        let chestBlend: RGBA
        if coat == .orangeWhite {
            chestBlend = RGBA.hex(0xDC8F44)
        } else if coat == .blueWhiteGougou || coat == .chinchillaYige || coat == .silverWuhua {
            chestBlend = poseCoatBellyRGBA(coat) ?? bodyRGBA(coat)
        } else {
            chestBlend = bodyRGBA(coat)
        }
        guard let grad = CGGradient(
            colorsSpace: sharedRGBSpace,
            colors: [chestBlend.withAlpha(0.92).cgColor, chestBlend.withAlpha(0.0).cgColor] as CFArray,
            locations: [0.0, 1.0]
        ) else { return nil }
        stretchShoulderBlendGradCache[coat] = grad
        return grad
    }

    private static func stretchWhiteMittenGrad(for coat: CatCoatTheme) -> CGGradient? {
        if let cached = stretchWhiteMittenGradCache[coat] { return cached }
        let paw = pawRGBA(coat)
        guard let grad = CGGradient(
            colorsSpace: sharedRGBSpace,
            colors: [paw.withAlpha(0.0).cgColor, paw.withAlpha(1.0).cgColor] as CFArray,
            locations: [0.0, 1.0]
        ) else { return nil }
        stretchWhiteMittenGradCache[coat] = grad
        return grad
    }

    // MARK: - Straight Taut Sloping Front Arm (Photo-Accurate ~14° Ramp, Zero Mid-Arm Sag)

    private static func stretchCubicPoint(
        _ p0: CGPoint,
        _ c1: CGPoint,
        _ c2: CGPoint,
        _ p3: CGPoint,
        t: CGFloat
    ) -> CGPoint {
        let u = 1.0 - t
        let uu = u * u
        let tt = t * t
        return CGPoint(
            x: uu * u * p0.x + 3.0 * uu * t * c1.x + 3.0 * u * tt * c2.x + tt * t * p3.x,
            y: uu * u * p0.y + 3.0 * uu * t * c1.y + 3.0 * u * tt * c2.y + tt * t * p3.y
        )
    }

    private static func stretchCubicTangent(
        _ p0: CGPoint,
        _ c1: CGPoint,
        _ c2: CGPoint,
        _ p3: CGPoint,
        t: CGFloat
    ) -> CGPoint {
        let u = 1.0 - t
        return CGPoint(
            x: 3.0 * u * u * (c1.x - p0.x) + 6.0 * u * t * (c2.x - c1.x) + 3.0 * t * t * (p3.x - c2.x),
            y: 3.0 * u * u * (c1.y - p0.y) + 6.0 * u * t * (c2.y - c1.y) + 3.0 * t * t * (p3.y - c2.y)
        )
    }

    /// Nearly straight taut sloping spline from shoulder/chest to outstretched wrist (only ~1.1pt anatomical triceps curve).
    private static func stretchTautArmControls(
        shoulder: CGPoint,
        wrist: CGPoint
    ) -> (c1: CGPoint, c2: CGPoint) {
        let dx = wrist.x - shoulder.x
        let dy = wrist.y - shoulder.y
        let c1 = CGPoint(x: shoulder.x + dx * 0.34, y: shoulder.y + dy * 0.34 + 1.2)
        let c2 = CGPoint(x: shoulder.x + dx * 0.68, y: shoulder.y + dy * 0.68 + 0.9)
        return (c1, c2)
    }

    private static func makeTautStretchArmPath(
        shoulder: CGPoint,
        wrist: CGPoint,
        shoulderW: CGFloat,
        midW: CGFloat,
        wristW: CGFloat,
        isOpenShoulder: Bool
    ) -> CGPath {
        let (c1, c2) = stretchTautArmControls(shoulder: shoulder, wrist: wrist)
        let steps = 16
        var upper: [CGPoint] = []
        var lower: [CGPoint] = []
        upper.reserveCapacity(steps + 1)
        lower.reserveCapacity(steps + 1)

        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let p = stretchCubicPoint(shoulder, c1, c2, wrist, t: t)
            let tan = stretchCubicTangent(shoulder, c1, c2, wrist, t: t)
            let len = max(0.001, hypot(tan.x, tan.y))
            // Because shoulder.x > wrist.x (tan.x < 0), (-tan.y, tan.x) points DOWN, and (tan.y, -tan.x) points UP!
            let upX = tan.y / len
            let upY = -tan.x / len

            let baseW: CGFloat
            if t < 0.45 {
                let u = t / 0.45
                let s = u * u * (3.0 - 2.0 * u)
                baseW = shoulderW + (midW - shoulderW) * s
            } else {
                let u = (t - 0.45) / 0.55
                let s = u * u * (3.0 - 2.0 * u)
                baseW = midW + (wristW - midW) * s
            }
            let dTriceps = (t - 0.22) / 0.18
            let tricepsPush = exp(-(dTriceps * dTriceps)) * 0.9
            let upperHW = baseW * 0.5
            let lowerHW = baseW * 0.5 + tricepsPush

            upper.append(CGPoint(x: p.x + upX * upperHW, y: p.y + upY * upperHW))
            lower.append(CGPoint(x: p.x - upX * lowerHW, y: p.y - upY * lowerHW))
        }

        let path = CGMutablePath()
        if isOpenShoulder {
            // Open shoulder so ZERO sleeve cutoff seam slices across the chest/deltoid!
            let upperStart = 4
            let lowerEnd = 3
            path.move(to: upper[upperStart])
            for i in (upperStart + 1)...steps { path.addLine(to: upper[i]) }
            path.addQuadCurve(
                to: lower[steps],
                control: CGPoint(x: wrist.x - 4.4, y: wrist.y + 0.6)
            )
            for i in stride(from: steps - 1, through: lowerEnd, by: -1) { path.addLine(to: lower[i]) }
        } else {
            path.move(to: upper[0])
            for i in 1...steps { path.addLine(to: upper[i]) }
            path.addQuadCurve(
                to: lower[steps],
                control: CGPoint(x: wrist.x - 4.4, y: wrist.y + 0.6)
            )
            for i in stride(from: steps - 1, through: 0, by: -1) { path.addLine(to: lower[i]) }
            path.addQuadCurve(
                to: upper[0],
                control: CGPoint(x: shoulder.x + 6.0, y: shoulder.y - 2.0)
            )
            path.closeSubpath()
        }
        return path
    }

    private static func drawTautStretchArm(
        in ctx: CGContext,
        shoulder: CGPoint,
        wrist: CGPoint,
        groundY: CGFloat,
        shoulderW: CGFloat,
        midW: CGFloat,
        wristW: CGFloat,
        coat: CatCoatTheme,
        spec: StretchBodySpec,
        isFar: Bool,
        drawOutline: Bool
    ) {
        let isDarkRim = (coat == .classicBlack)
        let (c1, c2) = stretchTautArmControls(shoulder: shoulder, wrist: wrist)
        let armPath = makeTautStretchArmPath(
            shoulder: shoulder, wrist: wrist,
            shoulderW: shoulderW, midW: midW, wristW: wristW,
            isOpenShoulder: false
        )
        let armRimPath = makeTautStretchArmPath(
            shoulder: shoulder, wrist: wrist,
            shoulderW: shoulderW, midW: midW, wristW: wristW,
            isOpenShoulder: true
        )

        ctx.saveGState()
        if drawOutline {
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            if isDarkRim {
                blackOutlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(blackOutlineWidth * 2.0)
            } else {
                poseOuterRimRGBA(coat).setStroke(in: ctx)
                ctx.setLineWidth(2.05)
            }
            ctx.addPath(armRimPath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(armPath)
        ctx.clip()

        let bounds = armPath.boundingBox.insetBy(dx: -4, dy: -4)
        if coat == .orangeWhite, let oGrad = orangeWhiteStretchGradient {
            ctx.drawLinearGradient(oGrad, start: shoulder, end: wrist, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        } else if coat == .ragdollTagore, let tGrad = ragdollTagoreLimbGradient {
            ctx.drawLinearGradient(tGrad, start: shoulder, end: wrist, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        } else if coat == .siamese, let sGrad = siameseLimbGradient {
            ctx.drawLinearGradient(sGrad, start: shoulder, end: wrist, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        } else {
            let baseC: RGBA = (coat == .blueWhiteGougou) ? RGBA.hex(0xF8F8F6) : limbRGBA(coat)
            baseC.setFill(in: ctx)
            ctx.fill(bounds)
        }

        // Flowing tabby forearm bands (matching the reference photo's striped outstretched forelegs!)
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            ctx.setLineCap(.round)
            for rt: CGFloat in [0.22, 0.38, 0.54, 0.69] {
                let p = stretchCubicPoint(shoulder, c1, c2, wrist, t: rt)
                let tan = stretchCubicTangent(shoulder, c1, c2, wrist, t: rt)
                let len = max(0.001, hypot(tan.x, tan.y))
                let upX = tan.y / len
                let upY = -tan.x / len
                let halfSpan = (rt < 0.45 ? midW : wristW) * 0.60
                ctx.move(to: CGPoint(x: p.x + upX * halfSpan, y: p.y + upY * halfSpan))
                ctx.addQuadCurve(
                    to: CGPoint(x: p.x - upX * halfSpan, y: p.y - upY * halfSpan),
                    control: CGPoint(x: p.x + 1.8, y: p.y + 0.8)
                )
            }
            ctx.strokePath()
        } else if coat == .devonRex {
            RGBA.hex(0xB8AA9C, 0.62).setStroke(in: ctx)
            ctx.setLineWidth(1.2)
            for rt: CGFloat in [0.28, 0.50, 0.68] {
                let p = stretchCubicPoint(shoulder, c1, c2, wrist, t: rt)
                ctx.move(to: CGPoint(x: p.x + 1.0, y: p.y - 4.0))
                ctx.addQuadCurve(to: CGPoint(x: p.x - 1.0, y: p.y + 4.0), control: CGPoint(x: p.x - 2.4, y: p.y))
            }
            ctx.strokePath()
        }

        // Subtle ventral underside AO along the forearm for 3D cylindrical volume
        if !isDarkRim {
            let aoGrad = spec.useCoolAO ? stretchCoolLightAOGrad : stretchWarmLightAOGrad
            if let ao = aoGrad {
                let midP = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.5)
                ctx.drawLinearGradient(
                    ao,
                    start: CGPoint(x: midP.x, y: midP.y + midW * 0.55),
                    end: CGPoint(x: midP.x, y: midP.y - midW * 0.35),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }

        // Soft feathered shoulder blend into chest/upper-rib coat (zero sleeve seam!)
        if !isFar && coat != .classicBlack {
            if let shGrad = stretchShoulderBlendGrad(for: coat) {
                let fadeEnd = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.30)
                ctx.drawLinearGradient(shGrad, start: shoulder, end: fadeEnd, options: [.drawsBeforeStartLocation])
            }
        }

        // White gripping front mitten cuff (matching reference photo's white front paws!)
        let hasWhiteMitten = (
            coat == .orangeWhite || coat == .tabbyMittens || coat == .silverShaded ||
            coat == .silverWuhua || coat == .munchkinDobby || coat == .blueWhiteGougou ||
            coat == .ragdollTagore || coat == .chinchillaYige || coat == .devonRex || coat == .shorthair
        )
        if hasWhiteMitten {
            let cuffStart = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.72)
            let cuffSolid = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.87)
            if let mGrad = stretchWhiteMittenGrad(for: coat) {
                ctx.drawLinearGradient(mGrad, start: cuffStart, end: cuffSolid, options: [.drawsAfterEndLocation])
            }
        }

        // Subtle dorsal forearm highlight
        if !isFar && !isDarkRim {
            RGBA(1.0, 0.99, 0.96, 0.22).setStroke(in: ctx)
            ctx.setLineWidth(2.0)
            ctx.setLineCap(.round)
            let hStart = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.18)
            let hMid = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.50)
            let hEnd = stretchCubicPoint(shoulder, c1, c2, wrist, t: 0.82)
            ctx.move(to: CGPoint(x: hStart.x, y: hStart.y - 3.6))
            ctx.addQuadCurve(
                to: CGPoint(x: hEnd.x, y: hEnd.y - 2.4),
                control: CGPoint(x: hMid.x, y: hMid.y - 3.0)
            )
            ctx.strokePath()
        }

        if isFar {
            RGBA(0.05, 0.06, 0.09, 0.14).setFill(in: ctx)
            ctx.fill(bounds)
        }
        ctx.restoreGState()

        // 3 sculpted gripping front toes planted cleanly on `groundY`
        let toeCol: RGBA = isDarkRim ? catBlackRGBA : pawRGBA(coat)
        let toeRim: RGBA = isDarkRim ? blackOutlineRGBA : poseOuterRimRGBA(coat)
        let pawAnchor = CGPoint(x: wrist.x - 4.4, y: groundY - 2.6)
        let toes: [(dx: CGFloat, dy: CGFloat, rx: CGFloat, ry: CGFloat)] = [
            ( 1.8, -2.0, 4.9, 2.6),
            (-3.6,  0.0, 5.5, 2.8),
            ( 1.0,  1.3, 5.1, 2.5)
        ]
        for toe in toes {
            let tRect = CGRect(
                x: pawAnchor.x + toe.dx - toe.rx,
                y: pawAnchor.y + toe.dy - toe.ry,
                width: toe.rx * 2.0,
                height: toe.ry * 2.0
            )
            toeCol.setFill(in: ctx)
            ctx.fillEllipse(in: tRect)
            if isFar {
                RGBA(0.05, 0.06, 0.09, 0.12).setFill(in: ctx)
                ctx.fillEllipse(in: tRect)
            }
            toeRim.setStroke(in: ctx)
            ctx.setLineWidth(isDarkRim ? 1.2 : 0.85)
            ctx.strokeEllipse(in: tRect)
        }
        ctx.restoreGState()
    }

    // MARK: - True Feline Digitigrade Far Hind Leg (Raised Hock + ~43° Angled White Metatarsus!)

    private static func makeDigitigradeStretchHindLegPath(
        groinStifle: CGPoint,
        rumpBack: CGPoint,
        ankleFront: CGPoint,
        pawToeTip: CGPoint,
        pawPadBack: CGPoint,
        hockBack: CGPoint,
        groundY: CGFloat
    ) -> CGPath {
        let p = CGMutablePath()
        p.move(to: groinStifle)
        // Anterior stifle -> slender anterior ankle bend
        p.addCurve(
            to: ankleFront,
            control1: CGPoint(x: groinStifle.x + 8.5, y: groinStifle.y + 4.5),
            control2: CGPoint(x: ankleFront.x - 3.0, y: ankleFront.y - 6.5)
        )
        // Angled sloping white dorsal instep -> grounded front toes
        let instepMid = CGPoint(x: pawToeTip.x + 6.5, y: groundY - 6.8)
        p.addQuadCurve(
            to: instepMid,
            control: CGPoint(x: ankleFront.x - 6.5, y: groundY - 12.5)
        )
        p.addQuadCurve(
            to: pawToeTip,
            control: CGPoint(x: pawToeTip.x + 2.4, y: groundY - 6.5)
        )
        // Rounded toe tip -> flat planted paw pad sole ONLY (hock stays OFF the desk!)
        p.addQuadCurve(
            to: CGPoint(x: pawToeTip.x + 2.4, y: groundY + 0.2),
            control: CGPoint(x: pawToeTip.x - 2.8, y: groundY - 0.4)
        )
        p.addLine(to: pawPadBack)
        // ~43° angled raised metatarsus rising from planted paw pad up-back to protruding feline hock/calcaneus!
        p.addCurve(
            to: hockBack,
            control1: CGPoint(x: pawPadBack.x + 5.2, y: pawPadBack.y - 5.2),
            control2: CGPoint(x: hockBack.x - 1.8, y: hockBack.y + 5.2)
        )
        // Muscular posterior hamstring sweeping up and backward into plush rounded rump!
        p.addCurve(
            to: rumpBack,
            control1: CGPoint(x: hockBack.x + 3.0, y: hockBack.y - 14.0),
            control2: CGPoint(x: rumpBack.x - 1.2, y: rumpBack.y + 18.5)
        )
        p.closeSubpath()
        return p
    }

    private static func drawFarStretchHindLeg(
        in ctx: CGContext,
        groinStifle: CGPoint,
        rumpBack: CGPoint,
        ankleFront: CGPoint,
        pawToeTip: CGPoint,
        pawPadBack: CGPoint,
        hockBack: CGPoint,
        groundY: CGFloat,
        coat: CatCoatTheme
    ) {
        let isDarkRim = (coat == .classicBlack)
        let legPath = makeDigitigradeStretchHindLegPath(
            groinStifle: groinStifle,
            rumpBack: rumpBack,
            ankleFront: ankleFront,
            pawToeTip: pawToeTip,
            pawPadBack: pawPadBack,
            hockBack: hockBack,
            groundY: groundY
        )

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
        } else {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(2.05)
        }
        ctx.addPath(legPath)
        ctx.strokePath()

        ctx.saveGState()
        ctx.addPath(legPath)
        ctx.clip()

        let bounds = legPath.boundingBox.insetBy(dx: -4, dy: -4)
        if coat == .orangeWhite, let oGrad = orangeWhiteStretchGradient {
            ctx.drawLinearGradient(
                oGrad,
                start: rumpBack,
                end: CGPoint(x: pawToeTip.x, y: groundY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else if coat == .ragdollTagore, let tGrad = ragdollTagoreLimbGradient {
            ctx.drawLinearGradient(
                tGrad,
                start: rumpBack,
                end: CGPoint(x: pawToeTip.x, y: groundY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else if coat == .siamese, let sGrad = siameseLimbGradient {
            ctx.drawLinearGradient(
                sGrad,
                start: rumpBack,
                end: CGPoint(x: pawToeTip.x, y: groundY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else if let bGrad = poseBodyGradient(coat) {
            ctx.drawLinearGradient(
                bGrad,
                start: rumpBack,
                end: CGPoint(x: pawToeTip.x, y: groundY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else {
            let baseC: RGBA = (coat == .blueWhiteGougou) ? RGBA.hex(0xF8F8F6) : limbRGBA(coat)
            baseC.setFill(in: ctx)
            ctx.fill(bounds)
        }

        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.8)
            ctx.setLineCap(.round)
            for frac: CGFloat in [0.46, 0.72, 0.88] {
                let fy = rumpBack.y + (hockBack.y - rumpBack.y) * frac
                let fx = rumpBack.x + (hockBack.x - rumpBack.x) * frac
                ctx.move(to: CGPoint(x: fx + 3.0, y: fy - 1.0))
                ctx.addQuadCurve(
                    to: CGPoint(x: fx - 22.0, y: fy + 4.5),
                    control: CGPoint(x: fx - 9.0, y: fy - 0.8)
                )
            }
            ctx.strokePath()
        }

        drawHindSockClipped(
            in: ctx,
            ankleFront: ankleFront,
            hockBack: hockBack,
            pawToeTip: pawToeTip,
            groundY: groundY,
            coat: coat
        )

        // ~14% depth AO so far hind leg sits naturally behind near leg
        RGBA(0.05, 0.06, 0.09, 0.14).setFill(in: ctx)
        ctx.fill(bounds)
        ctx.restoreGState()

        drawHindFootToes(
            in: ctx,
            pawToeTip: pawToeTip,
            groundY: groundY,
            coat: coat,
            isFar: true
        )
        ctx.restoreGState()
    }

    private static func drawHindSockClipped(
        in ctx: CGContext,
        ankleFront: CGPoint,
        hockBack: CGPoint,
        pawToeTip: CGPoint,
        groundY: CGFloat,
        coat: CatCoatTheme
    ) {
        let hasHindSock = (
            coat == .orangeWhite || coat == .tabbyMittens || coat == .silverShaded ||
            coat == .silverWuhua || coat == .munchkinDobby || coat == .blueWhiteGougou ||
            coat == .ragdollTagore || coat == .chinchillaYige || coat == .devonRex || coat == .shorthair
        )
        if hasHindSock {
            // Iconic angled white feline sock reaching cleanly up to the protruding hock/ankle (matching reference photo!)
            let sockPath = CGMutablePath()
            sockPath.move(to: CGPoint(x: ankleFront.x - 14.0, y: ankleFront.y + 4.5))
            sockPath.addQuadCurve(
                to: CGPoint(x: hockBack.x + 8.0, y: hockBack.y - 3.5),
                control: CGPoint(x: (ankleFront.x + hockBack.x) * 0.5, y: hockBack.y - 4.0)
            )
            sockPath.addLine(to: CGPoint(x: hockBack.x + 8.0, y: groundY + 8.0))
            sockPath.addLine(to: CGPoint(x: pawToeTip.x - 10.0, y: groundY + 8.0))
            sockPath.closeSubpath()
            pawRGBA(coat).setFill(in: ctx)
            ctx.addPath(sockPath)
            ctx.fillPath()
        } else if coat == .tabbyNaonao {
            pawRGBA(coat).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: pawToeTip.x - 4.0, y: groundY - 8.5, width: 13.5, height: 10.8))
        } else if coat == .siamese {
            siamesePointRGBA.withAlpha(0.92).setFill(in: ctx)
            ctx.fill(CGRect(x: pawToeTip.x - 8.0, y: hockBack.y - 10.0, width: 56.0, height: groundY - hockBack.y + 18.0))
        }
    }

    private static func drawHindFootToes(
        in ctx: CGContext,
        pawToeTip: CGPoint,
        groundY: CGFloat,
        coat: CatCoatTheme,
        isFar: Bool
    ) {
        let isDarkRim = (coat == .classicBlack)
        let toeCol: RGBA = isDarkRim ? catBlackRGBA : pawRGBA(coat)
        let toeRim: RGBA = isDarkRim ? blackOutlineRGBA : poseOuterRimRGBA(coat)
        let toes: [(dx: CGFloat, dy: CGFloat, rx: CGFloat, ry: CGFloat)] = [
            ( 4.2, -2.7, 4.2, 2.9),
            ( 1.4, -2.4, 4.3, 3.0),
            (-1.0, -2.7, 3.9, 2.7)
        ]
        for toe in toes {
            let tRect = CGRect(
                x: pawToeTip.x + toe.dx - toe.rx,
                y: groundY + toe.dy - toe.ry,
                width: toe.rx * 2.0,
                height: toe.ry * 2.0
            )
            toeCol.setFill(in: ctx)
            ctx.fillEllipse(in: tRect)
            if isFar {
                RGBA(0.05, 0.06, 0.09, 0.12).setFill(in: ctx)
                ctx.fillEllipse(in: tRect)
            }
            toeRim.setStroke(in: ctx)
            ctx.setLineWidth(isDarkRim ? 1.2 : 0.85)
            ctx.strokeEllipse(in: tRect)
        }
    }

    // MARK: - True Side-Profile Feline Ears & Serene Non-Smiling Profile Face

    private static func stretchProfileEarColors(_ coat: CatCoatTheme) -> (outer: RGBA, inner: RGBA, tuft: RGBA) {
        switch coat {
        case .orangeWhite:
            return (RGBA.hex(0xD8873B), RGBA.hex(0xF1C5B4, 0.90), RGBA.hex(0xF9F2E8, 0.90))
        case .ragdollTagore:
            return (RGBA.hex(0x3E2C22), RGBA.hex(0x9E8778, 0.85), RGBA.hex(0xF5EFE6, 0.94))
        case .siamese:
            return (siamesePointRGBA, RGBA.hex(0x7D675B, 0.84), RGBA.hex(0xE8DEC8, 0.82))
        case .blueWhiteGougou:
            return (RGBA.hex(0x404650), RGBA.hex(0xD9B5BE, 0.86), RGBA.hex(0xF3F3F1, 0.88))
        case .devonRex:
            return (RGBA.hex(0x4E3624), RGBA.hex(0xF0C5C8, 0.92), RGBA.hex(0xF7F1E7, 0.86))
        case .chinchillaYige:
            return (RGBA.hex(0xFFFFFF), RGBA.hex(0xF3CDD4, 0.90), RGBA.hex(0xFFFFFF, 0.98))
        case .goldenDatou:
            return (RGBA.hex(0xCFA36E), RGBA.hex(0xECC2BA, 0.88), RGBA.hex(0xFBF6EC, 0.92))
        case .silverShaded:
            return (RGBA.hex(0xB8BCC2), RGBA.hex(0xE8C8CD, 0.88), RGBA.hex(0xFAF9F6, 0.92))
        case .silverWuhua:
            return (RGBA.hex(0xC6C9CE), RGBA.hex(0xECCAD0, 0.88), RGBA.hex(0xFAFAFA, 0.92))
        case .munchkinDobby:
            return (RGBA.hex(0xB9B1A5), RGBA.hex(0xE4C6C0, 0.88), RGBA.hex(0xF6F3EE, 0.90))
        case .tabbyMittens:
            return (RGBA.hex(0x70695F), RGBA.hex(0xDFB6B3, 0.86), RGBA.hex(0xEFECE4, 0.88))
        case .tabbyNaonao:
            return (RGBA.hex(0x7A6D5C), RGBA.hex(0xE4B8B4, 0.86), RGBA.hex(0xF1ECE3, 0.88))
        case .exoticMimi:
            return (RGBA.hex(0x8C6B4E), RGBA.hex(0xDEB5AD, 0.86), RGBA.hex(0xEFE5D8, 0.86))
        case .shorthair:
            return (RGBA.hex(0x9EA29E), RGBA.hex(0xE5C0C0, 0.88), RGBA.hex(0xF4F3EF, 0.88))
        case .classicBlack:
            return (catBlackRGBA, RGBA.hex(0x3B3034, 0.92), RGBA.hex(0x2B2D32, 0.86))
        }
    }

    private static func drawStretchProfileEar(
        in ctx: CGContext,
        baseFront: CGPoint,
        baseBack: CGPoint,
        tip: CGPoint,
        coat: CatCoatTheme,
        spec: StretchBodySpec,
        isFar: Bool
    ) {
        let isDarkRim = (coat == .classicBlack)
        let cols = stretchProfileEarColors(coat)

        let earPath = CGMutablePath()
        earPath.move(to: baseFront)
        earPath.addQuadCurve(
            to: CGPoint(x: tip.x - 1.0, y: tip.y + 1.4),
            control: CGPoint(x: (baseFront.x + tip.x) * 0.5 - 2.4, y: (baseFront.y + tip.y) * 0.5 - 0.6)
        )
        earPath.addQuadCurve(
            to: CGPoint(x: tip.x + 1.5, y: tip.y + 1.2),
            control: CGPoint(x: tip.x + 0.1, y: tip.y - 0.6)
        )
        earPath.addQuadCurve(
            to: baseBack,
            control: CGPoint(x: (tip.x + baseBack.x) * 0.5 + 3.4, y: (tip.y + baseBack.y) * 0.5 - 0.8)
        )
        earPath.closeSubpath()

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        // Outer rim along front, softly rounded tip & back ear edges (leave bottom skull join open!)
        let rim = CGMutablePath()
        rim.move(to: baseFront)
        rim.addQuadCurve(
            to: CGPoint(x: tip.x - 1.0, y: tip.y + 1.4),
            control: CGPoint(x: (baseFront.x + tip.x) * 0.5 - 2.4, y: (baseFront.y + tip.y) * 0.5 - 0.6)
        )
        rim.addQuadCurve(
            to: CGPoint(x: tip.x + 1.5, y: tip.y + 1.2),
            control: CGPoint(x: tip.x + 0.1, y: tip.y - 0.6)
        )
        rim.addQuadCurve(
            to: baseBack,
            control: CGPoint(x: (tip.x + baseBack.x) * 0.5 + 3.4, y: (tip.y + baseBack.y) * 0.5 - 0.8)
        )
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
        } else {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.9)
        }
        ctx.addPath(rim)
        ctx.strokePath()

        ctx.saveGState()
        ctx.addPath(earPath)
        ctx.clip()

        cols.outer.setFill(in: ctx)
        ctx.fill(earPath.boundingBox.insetBy(dx: -3, dy: -3))

        // Side-3/4 inner concha opening forward-left (wider on near ear, slim sliver on far ear)
        let innerPath = CGMutablePath()
        let innerFrac: CGFloat = isFar ? 0.36 : 0.62
        let midBase = CGPoint(
            x: baseFront.x + (baseBack.x - baseFront.x) * innerFrac,
            y: baseFront.y + (baseBack.y - baseFront.y) * innerFrac + 1.0
        )
        let innerTip = CGPoint(
            x: tip.x + (baseFront.x - tip.x) * 0.14 + (isFar ? -0.4 : 0.8),
            y: tip.y + (baseFront.y - tip.y) * 0.22
        )
        innerPath.move(to: CGPoint(x: baseFront.x + 1.2, y: baseFront.y + 0.6))
        innerPath.addQuadCurve(
            to: innerTip,
            control: CGPoint(x: (baseFront.x + innerTip.x) * 0.5 - 0.8, y: (baseFront.y + innerTip.y) * 0.5)
        )
        innerPath.addQuadCurve(
            to: midBase,
            control: CGPoint(x: (innerTip.x + midBase.x) * 0.5 + 1.0, y: (innerTip.y + midBase.y) * 0.5 + 0.5)
        )
        innerPath.closeSubpath()
        cols.inner.setFill(in: ctx)
        ctx.addPath(innerPath)
        ctx.fillPath()

        // Delicate ear-furnishing wisps on near ear (extra plush on longhair Yige & Tagore)
        if !isFar {
            cols.tuft.setStroke(in: ctx)
            ctx.setLineWidth(spec.isLongPlume ? 1.55 : 1.05)
            ctx.setLineCap(.round)
            let w0 = CGPoint(x: baseFront.x + 2.6, y: baseFront.y - 1.2)
            ctx.move(to: w0)
            ctx.addQuadCurve(
                to: CGPoint(x: w0.x + (spec.isLongPlume ? 5.8 : 4.2), y: w0.y - (spec.isLongPlume ? 6.2 : 4.2)),
                control: CGPoint(x: w0.x + 1.6, y: w0.y - 4.0)
            )
            if spec.isLongPlume {
                let w1 = CGPoint(x: baseFront.x + 4.4, y: baseFront.y - 2.6)
                ctx.move(to: w1)
                ctx.addQuadCurve(
                    to: CGPoint(x: w1.x + 5.2, y: w1.y - 7.5),
                    control: CGPoint(x: w1.x + 1.2, y: w1.y - 5.2)
                )
            }
            ctx.strokePath()
        }

        if isFar {
            RGBA(0.05, 0.06, 0.09, 0.14).setFill(in: ctx)
            ctx.fill(earPath.boundingBox.insetBy(dx: -3, dy: -3))
        }
        ctx.restoreGState()
        ctx.restoreGState()
    }

    /// Draws the serene, non-smiling natural side-profile feline eye slit, profile nose,
    /// quiet closed lip-cleft, and forward-sweeping whiskers (ZERO sideways smile/laugh/tongue/blush!).
    private static func drawStretchProfileFace(
        in ctx: CGContext,
        crownTop: CGPoint,
        noseTip: CGPoint,
        muzzleLow: CGPoint,
        headScale: CGFloat,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isDevon = (coat == .devonRex)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isYige = (coat == .chinchillaYige)
        let isGougou = (coat == .blueWhiteGougou)
        let isDobby = (coat == .munchkinDobby)
        let isExotic = (coat == .exoticMimi)

        // 1. Soft pale eye-spectacle highlight on tabby/shaded coats (subtle anatomical realism)
        let eyeOuter = CGPoint(x: crownTop.x - 2.8 * headScale, y: crownTop.y + 14.8 * headScale)
        let eyeInner = CGPoint(x: crownTop.x - 10.6 * headScale, y: crownTop.y + 16.4 * headScale)
        let eyeMid = CGPoint(x: (eyeOuter.x + eyeInner.x) * 0.5, y: (eyeOuter.y + eyeInner.y) * 0.5)

        if coat == .orangeWhite || coat == .munchkinDobby || coat == .tabbyMittens ||
            coat == .tabbyNaonao || coat == .exoticMimi || coat == .shorthair {
            RGBA.hex(0xFAF5EC, isExotic ? 0.34 : 0.54).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: eyeMid.x - 5.2, y: eyeMid.y - 3.2, width: 10.8, height: 6.4))
        }

        // 2. Single calm, natural closed feline profile eye slit (NO upward `^` laugh, NO second eye!)
        let lidCol: RGBA = isGougou ? RGBA.hex(0xE8ECEF, 0.92) : poseClosedLidRGBA(coat, eyeTheme: eyeTheme)
        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        lidCol.setStroke(in: ctx)
        ctx.setLineWidth(isExotic ? 1.85 : 2.1)
        ctx.move(to: eyeOuter)
        // Gently relaxed straight-to-subtly-downward closed lid following the tilted head (serene, focused on stretching)
        ctx.addQuadCurve(
            to: eyeInner,
            control: CGPoint(x: eyeMid.x - 0.3, y: eyeMid.y + 0.95)
        )
        ctx.strokePath()

        // Delicate outer tear/eyelid crease flick
        lidCol.withAlpha(0.55).setStroke(in: ctx)
        ctx.setLineWidth(1.15)
        ctx.move(to: eyeOuter)
        ctx.addLine(to: CGPoint(x: eyeOuter.x + 2.4, y: eyeOuter.y - 0.6))
        ctx.strokePath()
        ctx.restoreGState()

        // 3. Sculpted side-profile nose triangle at `noseTip` (+ Datou signature beauty mole!)
        let nosePath = CGMutablePath()
        nosePath.move(to: CGPoint(x: noseTip.x + 0.2, y: noseTip.y - 0.4))
        nosePath.addQuadCurve(
            to: CGPoint(x: noseTip.x + 4.0, y: noseTip.y - 1.3),
            control: CGPoint(x: noseTip.x + 2.2, y: noseTip.y - 1.6)
        )
        nosePath.addQuadCurve(
            to: CGPoint(x: noseTip.x + 2.2, y: noseTip.y + 2.1),
            control: CGPoint(x: noseTip.x + 3.6, y: noseTip.y + 1.0)
        )
        nosePath.closeSubpath()
        poseNoseRGBA(coat).setFill(in: ctx)
        ctx.addPath(nosePath)
        ctx.fillPath()

        if !isDarkRim {
            let rimN: RGBA = isYige ? RGBA.hex(0x1D1F21, 0.88)
                : (isDobby ? RGBA.hex(0x221F1E, 0.84)
                   : (isTagore ? RGBA.hex(0x0D0C0C, 0.88) : RGBA.hex(0x454240, 0.72)))
            rimN.setStroke(in: ctx)
            ctx.setLineWidth(0.75)
            ctx.addPath(nosePath)
            ctx.strokePath()
        }
        if isDatou {
            // Crisp dark beauty mole on upper rim of Datou's pink profile nose
            RGBA.hex(0x35261E, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: noseTip.x + 1.4, y: noseTip.y - 2.3, width: 2.1, height: 2.1))
        }

        // 4. Quiet, understated closed neutral lip-cleft tuck (ZERO grin, ZERO `:3`, ZERO tongue, ZERO blush!)
        let lipCol: RGBA = isDarkRim
            ? RGBA(0.76, 0.79, 0.82, 0.65)
            : (isTagore ? RGBA.hex(0xD8CBBF, 0.78) : RGBA.hex(0x6B5D54, 0.62))
        lipCol.setStroke(in: ctx)
        ctx.setLineWidth(1.0)
        ctx.setLineCap(.round)
        let lipStart = CGPoint(x: muzzleLow.x + 0.6, y: muzzleLow.y - 1.2)
        ctx.move(to: lipStart)
        ctx.addQuadCurve(
            to: CGPoint(x: lipStart.x + 4.4, y: lipStart.y + 0.4),
            control: CGPoint(x: lipStart.x + 2.2, y: lipStart.y + 0.6)
        )
        ctx.strokePath()

        // 5. Three delicate forward-downward profile whiskers emerging from the whisker pad
        let wBase = CGPoint(x: muzzleLow.x + 4.2, y: muzzleLow.y - 2.4)
        let whiskerCol: RGBA = (isDarkRim || isTagore || isYige || isGougou || isDobby || isDatou)
            ? RGBA.hex((isTagore || isGougou) ? 0xFFFFFF : 0xF5F6F7, isTagore ? 0.90 : 0.80)
            : RGBA.hex(0x74706A, 0.56)
        whiskerCol.setStroke(in: ctx)
        ctx.setLineWidth(0.92)
        ctx.setLineCap(.round)

        if isDevon {
            for (dy0, dxEnd, dyEnd, wave): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                (-1.2, -11.5, -1.6, -1.2),
                ( 0.4, -12.8,  1.2,  1.2),
                ( 2.0, -10.4,  3.6, -1.0)
            ] {
                let p0 = CGPoint(x: wBase.x, y: wBase.y + dy0)
                let p3 = CGPoint(x: wBase.x + dxEnd, y: wBase.y + dyEnd)
                let c1 = CGPoint(x: p0.x + dxEnd * 0.36, y: p0.y + wave)
                let c2 = CGPoint(x: p0.x + dxEnd * 0.78, y: p3.y - wave)
                ctx.move(to: p0)
                ctx.addCurve(to: p3, control1: c1, control2: c2)
            }
        } else {
            for (dy0, dxEnd, dyEnd): (CGFloat, CGFloat, CGFloat) in [
                (-1.4, -14.5, -1.8),
                ( 0.3, -16.0,  1.6),
                ( 2.0, -13.5,  4.4)
            ] {
                let p0 = CGPoint(x: wBase.x, y: wBase.y + dy0)
                let p2 = CGPoint(x: wBase.x + dxEnd, y: wBase.y + dyEnd)
                ctx.move(to: p0)
                ctx.addQuadCurve(
                    to: p2,
                    control: CGPoint(x: (p0.x + p2.x) * 0.5, y: (p0.y + p2.y) * 0.5 - 0.8)
                )
            }
        }
        ctx.strokePath()
    }

    // MARK: - Flagship Photo-Accurate 2.5D Feline Downward-Dog Wake-Up Stretch

    static func drawDownwardDogStretchBuddy(
        in ctx: CGContext,
        seatX: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        blend: CGFloat,
        isFlipped: Bool = false
    ) {
        let b = max(0, min(1, blend))
        let fadeAlpha: CGFloat = b < 0.24 ? {
            let u = max(0, (b - 0.02) / 0.22)
            return u * u * (3.0 - 2.0 * u)
        }() : 1.0
        guard fadeAlpha > 0.01 else { return }

        let bs = b * b * (3.0 - 2.0 * b)
        let pulse = physics.downwardDogPeakPulse
        let spec = StretchBodySpec.forCoat(coat)

        let isDarkRim = (coat == .classicBlack)
        let isDevon = (coat == .devonRex)
        let isYige = (coat == .chinchillaYige)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isSiamese = (coat == .siamese)
        let isOrange = (coat == .orangeWhite)

        let reach = pulse * 4.0
        let groundY: CGFloat = 233.0
        let isDuo = (physics.duoRole != .solo)
        let mirrorOutward = (physics.duoRole == .right)
        let poseX: CGFloat = isDuo ? (seatX - 13.0) : seatX
        let effectiveSpanBonus: CGFloat = isDuo ? 0.0 : spec.spanBonus
        let hs = spec.headScale

        // 1. Photo-Projected Landmarks with Full 15-Coat Fat-Chonk vs Standard vs Skinny-Lithe Differentiation:
        //    - Fat cats: broad high dorsal dome, spherical rump & drumstick thigh, convex hanging belly/pouch,
        //                rounder jowl head + thick no-neck roll, stockier cobby reach & plush limbs!
        //    - Skinny cats: sleek dorsal arch, high concave sighthound waist tuck, narrow thigh on tall slender hocks,
        //                   long rangy reach, dainty wedge head + distinct slender neck!
        let rumpPeak = CGPoint(
            x: poseX + 31.0 + effectiveSpanBonus * 0.4,
            y: 118.0 + spec.rumpDrop - pulse * 2.8 - spec.rumpPlush * 0.72
        )
        let crownTop = CGPoint(
            x: poseX - 50.5 - reach * 0.40 + (1.0 - hs) * 14.0,
            y: 183.0 + spec.rumpDrop * 0.16 + pulse * 1.4 - (hs - 1.0) * 18.0
        )
        let occiputBack = CGPoint(
            x: crownTop.x + 12.0 * hs,
            y: crownTop.y + 3.0 * hs + spec.napeLift * 0.35
        )
        let napeWithers = CGPoint(
            x: crownTop.x + 19.0 * hs,
            y: crownTop.y + 4.4 * hs + spec.napeLift
        )
        let thoracicRise = CGPoint(
            x: poseX - 18.5 - spec.ribBulge * 0.32,
            y: 158.5 + spec.rumpDrop * 0.52 - spec.ribBulge * 0.90 + pulse * 1.0
        )
        let rumpExtra: CGFloat = spec.rumpPlush * (isDuo ? 0.65 : 0.78)
        let rumpBack = CGPoint(
            x: rumpPeak.x + 25.0 + rumpExtra,
            y: rumpPeak.y + 30.5 + spec.rumpPlush * 0.35
        )

        // Shorter, cuter domestic feline side-profile muzzle, nose & chin scaled by headScale + chubby jowlDrop!
        let browStop = CGPoint(
            x: crownTop.x - (spec.snubMuzzle ? 11.6 : 13.0) * hs,
            y: crownTop.y + 13.8 * hs
        )
        let noseTip = CGPoint(
            x: crownTop.x - (spec.snubMuzzle ? 13.8 : 16.0) * hs,
            y: crownTop.y + 20.0 * hs
        )
        let muzzleLow = CGPoint(
            x: crownTop.x - (spec.snubMuzzle ? 12.0 : 14.0) * hs,
            y: crownTop.y + 26.2 * hs + spec.jowlDrop * 0.45
        )
        let chinTuck = CGPoint(
            x: crownTop.x - 4.5 * hs,
            y: crownTop.y + 29.0 * hs + spec.jowlDrop
        )

        // True digitigrade feline hind-leg landmarks (hock stays OFF desk; fat cats get huge drumstick thigh,
        // skinny cats get lean thigh + tall slender ankle!)
        let nearHockBack = CGPoint(
            x: rumpPeak.x + 7.5 + spec.rumpPlush * 0.16,
            y: groundY - spec.hockHeight
        )
        let nearAnkleFront = CGPoint(
            x: nearHockBack.x - spec.ankleWidth,
            y: nearHockBack.y - 1.2
        )
        let nearPawPadBack = CGPoint(
            x: nearHockBack.x - spec.metatarsusDX,
            y: groundY + 0.2
        )
        let nearPawToeTip = CGPoint(
            x: nearPawPadBack.x - spec.pawPadLength,
            y: groundY - 2.8
        )
        let groinStifle = CGPoint(
            x: poseX + 10.5 - spec.rumpPlush * 0.36,
            y: 194.5 + spec.rumpDrop * 0.30 + spec.groinDrop
        )
        let chestLow = CGPoint(
            x: poseX - 31.5,
            y: min(groundY - 9.2, 218.5 + spec.chestDrop + pulse * 0.7)
        )

        // Far hind leg: exact same digitigrade angle, grounded parallel ahead (`Δx = -9.0`, `Δy = -1.0`)
        let farHindDX: CGFloat = -9.0
        let farHindGroundY: CGFloat = groundY - 1.0
        let farHindDY: CGFloat = farHindGroundY - groundY

        // Straight taut sloping front arms (~13–15° ramp from low shoulder/chest to gripping front paws!)
        let frontShoulderW: CGFloat = 20.5 * spec.limbThicknessScale
        let frontMidW: CGFloat = 14.0 * spec.limbThicknessScale
        let frontWristW: CGFloat = 10.6 * spec.limbThicknessScale

        let nearShoulder = CGPoint(
            x: poseX - 33.5,
            y: 207.8 + spec.chestDrop * 0.35 + spec.rumpDrop * 0.08
        )
        let nearFrontWrist = CGPoint(
            x: poseX - spec.frontReach - reach,
            y: groundY - frontWristW * 0.46
        )

        // Far front arm: peeks parallel along upper-left edge of near forearm & white paw!
        let farFrontGroundY: CGFloat = groundY - 5.2
        let farShoulder = CGPoint(
            x: poseX - 44.5,
            y: 204.0 + spec.chestDrop * 0.28 + spec.rumpDrop * 0.08
        )
        let farFrontWrist = CGPoint(
            x: nearFrontWrist.x + 5.5,
            y: farFrontGroundY - frontWristW * 0.42
        )

        // Side-profile ear geometry (softer, slightly broader feline ears scaled cleanly with headScale)
        let earH: CGFloat = 15.6 * spec.earScale
        let earW: CGFloat = 12.6 * spec.earScale
        let farEarBaseFront = CGPoint(x: crownTop.x - 7.0 * hs, y: crownTop.y + 3.2 * hs)
        let farEarBaseBack = CGPoint(x: crownTop.x + 2.4 * hs, y: crownTop.y + 1.0 * hs)
        let farEarTip = CGPoint(
            x: crownTop.x - 8.4 * hs - (isDevon ? 3.2 : 1.0),
            y: crownTop.y - earH * 0.84
        )
        let nearEarBaseFront = CGPoint(x: crownTop.x + 0.6 * hs, y: crownTop.y + 2.2 * hs)
        let nearEarBaseBack = CGPoint(x: crownTop.x + 0.6 * hs + earW, y: crownTop.y + 5.8 * hs)
        let nearEarTip = CGPoint(
            x: crownTop.x + 1.4 * hs + (isDevon ? 2.4 : 0.0),
            y: crownTop.y - earH
        )

        ctx.saveGState()
        ctx.setAlpha(fadeAlpha)
        if mirrorOutward {
            ctx.translateBy(x: seatX, y: 0)
            ctx.scaleBy(x: -1.0, y: 1.0)
            ctx.translateBy(x: -seatX, y: 0)
        }
        let scalePop = 0.94 + 0.06 * bs
        ctx.translateBy(x: poseX, y: groundY)
        ctx.scaleBy(x: scalePop, y: scalePop)
        ctx.translateBy(x: -poseX, y: -groundY)

        // 1. Grounded Desk Contact Shadows (planted front paws, narrow wedge under forearm,
        //    and BOTH planted hind paw pads — leaving crisp air space under the raised digitigrade hock!)
        RGBA(0.04, 0.04, 0.06, 0.13).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: nearFrontWrist.x - 15.0, y: groundY - 4.0, width: 88.0, height: 9.0))
        RGBA(0.04, 0.04, 0.06, 0.11).setFill(in: ctx)
        ctx.fillEllipse(
            in: CGRect(
                x: nearPawToeTip.x + farHindDX - 5.0,
                y: groundY - 4.2,
                width: (nearPawPadBack.x + 4.0) - (nearPawToeTip.x + farHindDX - 5.0),
                height: 8.6
            )
        )

        // 2. High Question-Mark (`?`) Hooked Tail Rising from Upper-Rear Rump Slope (Duo safe inner gap!)
        let tailRoot = CGPoint(x: rumpPeak.x + 15.5 + rumpExtra * 0.25, y: rumpPeak.y + 9.0)
        let duoTailOutX: CGFloat = spec.isLongPlume ? 8.5 : (spec.rumpPlush >= 5.0 ? 9.5 : 11.5)
        let tailC1 = CGPoint(x: tailRoot.x + (isDuo ? 1.8 : 3.8), y: rumpPeak.y - 39.0)
        let tailC2 = CGPoint(x: tailRoot.x + (isDuo ? duoTailOutX : 26.5), y: rumpPeak.y - 41.0)
        let tailTip = CGPoint(
            x: tailRoot.x + (isDuo ? duoTailOutX + 0.8 : 29.0) + pulse * (isDuo ? 1.0 : 2.6),
            y: rumpPeak.y - 10.0
        )
        drawPoseCurvedTail(
            in: ctx,
            root: tailRoot,
            c1: tailC1,
            c2: tailC2,
            tip: tailTip,
            width: spec.tailWidth,
            coat: coat
        )

        // 3. Far Limbs & Far Ear (behind unified torso/head with natural depth AO)
        drawTautStretchArm(
            in: ctx,
            shoulder: farShoulder,
            wrist: farFrontWrist,
            groundY: farFrontGroundY,
            shoulderW: frontShoulderW * 0.88,
            midW: frontMidW * 0.88,
            wristW: frontWristW * 0.88,
            coat: coat,
            spec: spec,
            isFar: true,
            drawOutline: true
        )

        drawFarStretchHindLeg(
            in: ctx,
            groinStifle: CGPoint(x: groinStifle.x + farHindDX, y: groinStifle.y + farHindDY),
            rumpBack: CGPoint(x: rumpBack.x + farHindDX, y: rumpBack.y + farHindDY),
            ankleFront: CGPoint(x: nearAnkleFront.x + farHindDX, y: nearAnkleFront.y + farHindDY),
            pawToeTip: CGPoint(x: nearPawToeTip.x + farHindDX, y: nearPawToeTip.y + farHindDY),
            pawPadBack: CGPoint(x: nearPawPadBack.x + farHindDX, y: farHindGroundY + 0.2),
            hockBack: CGPoint(x: nearHockBack.x + farHindDX, y: nearHockBack.y + farHindDY),
            groundY: farHindGroundY,
            coat: coat
        )

        drawStretchProfileEar(
            in: ctx,
            baseFront: farEarBaseFront,
            baseBack: farEarBaseBack,
            tip: farEarTip,
            coat: coat,
            spec: spec,
            isFar: true
        )

        // 4. Unified Continuous Silhouette Path:
        //    Crown -> Short Nape/Withers -> Steep Convex Thoracic-Lumbar Arch -> Broad Round Rump ->
        //    Forward-Tapered Pear Thigh -> Raised Digitigrade Hock -> ~43° White Metatarsus ->
        //    Planted Paw -> Groin/Stifle -> Smooth Diagonal Belly -> Low Chest -> Throat ->
        //    Low-Tucked Chin -> Profile Muzzle -> Nose Tip -> Sloping Forehead -> Crown!
        let unifiedBody = CGMutablePath()
        unifiedBody.move(to: crownTop)

        // Crown -> Occiput -> Short Furry Nape -> Withers Turn
        unifiedBody.addCurve(
            to: napeWithers,
            control1: CGPoint(x: crownTop.x + 8.5, y: crownTop.y + 0.4),
            control2: CGPoint(x: occiputBack.x + 3.5, y: napeWithers.y + 0.4)
        )

        // Short crisp neck-withers turn (~5pt) immediately into steep thoracic climb (~65°!)
        unifiedBody.addCurve(
            to: thoracicRise,
            control1: CGPoint(x: napeWithers.x + 4.8, y: napeWithers.y - 1.2),
            control2: CGPoint(x: thoracicRise.x - 5.2, y: thoracicRise.y + 11.5)
        )

        // C1-collinear BROAD CONVEX THORACIC-LUMBAR ARCH -> Plush Round Rump Dome
        // (Direct 1:1 ribBulge scaling: fat chonks arch broad & plump, skinny cats stay sleek & lithe!)
        unifiedBody.addCurve(
            to: rumpPeak,
            control1: CGPoint(x: thoracicRise.x + 8.8, y: thoracicRise.y - 19.5 - spec.ribBulge * 0.65),
            control2: CGPoint(x: poseX + 7.5 - spec.ribBulge * 0.35, y: rumpPeak.y + 0.5 - spec.ribBulge * 0.45)
        )

        // Full Rounded Fluffy Posterior Rump (giant spherical peach butt on fat cats vs lean croup on skinny cats!)
        unifiedBody.addCurve(
            to: rumpBack,
            control1: CGPoint(x: rumpPeak.x + 17.5 + rumpExtra * 0.78, y: rumpPeak.y + 0.6),
            control2: CGPoint(x: rumpBack.x + 2.5 + max(0, spec.rumpPlush) * 0.20, y: rumpPeak.y + 15.0)
        )

        // Muscular Pear Thigh Sweeping Down & Forward into Slender Raised Hock (~18.8–24.6pt off desk!)
        unifiedBody.addCurve(
            to: nearHockBack,
            control1: CGPoint(x: rumpBack.x - 0.6 + spec.rumpPlush * 0.18, y: rumpBack.y + 22.0 + spec.rumpPlush * 0.35),
            control2: CGPoint(x: nearHockBack.x + 4.2 + spec.rumpPlush * 0.20, y: nearHockBack.y - 13.0)
        )

        // ~43° Angled Digitigrade Metatarsus (Hock OFF desk -> Planted Paw Pad Back!)
        unifiedBody.addCurve(
            to: nearPawPadBack,
            control1: CGPoint(x: nearHockBack.x - 1.8, y: nearHockBack.y + 5.2),
            control2: CGPoint(x: nearPawPadBack.x + 5.2, y: nearPawPadBack.y - 5.2)
        )

        // Flat Planted Hind Paw Sole -> Rounded Front Toe Tip
        unifiedBody.addLine(to: CGPoint(x: nearPawToeTip.x + 2.4, y: groundY + 0.2))
        unifiedBody.addQuadCurve(
            to: nearPawToeTip,
            control: CGPoint(x: nearPawToeTip.x - 2.8, y: groundY - 0.4)
        )

        // Sloping Dorsal White Instep -> Slender Anterior Ankle Bend -> Stifle/Groin
        let nearInstepMid = CGPoint(x: nearPawToeTip.x + 6.5, y: groundY - 6.8)
        unifiedBody.addQuadCurve(
            to: nearInstepMid,
            control: CGPoint(x: nearPawToeTip.x + 2.4, y: groundY - 6.5)
        )
        unifiedBody.addQuadCurve(
            to: nearAnkleFront,
            control: CGPoint(x: nearAnkleFront.x - 6.5, y: groundY - 12.5)
        )
        unifiedBody.addCurve(
            to: groinStifle,
            control1: CGPoint(x: nearAnkleFront.x - 3.0, y: nearAnkleFront.y - 6.5),
            control2: CGPoint(x: groinStifle.x + 8.5, y: groinStifle.y + 4.5)
        )

        // Ventral Belly & Chest Silhouette:
        // - Fat cats (`bellySag > 0`): plump convex rounded belly & squishy primordial pouch (still >= 9pt above desk!)
        // - Standard cats (`bellySag == 0`): photo-accurate ~27° taut diagonal belly (~62pt mid-torso)
        // - Skinny cats (`bellySag < 0`): deeply tucked concave sighthound waist (~44–47pt mid-torso!)
        let bellyC1Y = min(groundY - 9.5, groinStifle.y + 6.5 + spec.bellySag * 1.25)
        let bellyC2Y = min(groundY - 7.5, chestLow.y - 3.2 + spec.bellySag * 0.90)
        unifiedBody.addCurve(
            to: chestLow,
            control1: CGPoint(x: poseX - 1.5 + max(0, spec.bellySag) * 0.55, y: bellyC1Y),
            control2: CGPoint(x: poseX - 18.5, y: bellyC2Y)
        )

        // Seamless Furry Throat -> Low-Tucked Chin -> Rounded Profile Muzzle -> Nose Tip -> Forehead -> Crown
        unifiedBody.addCurve(
            to: chinTuck,
            control1: CGPoint(x: poseX - 42.0, y: chestLow.y - 0.5),
            control2: CGPoint(x: chinTuck.x + 7.5, y: chinTuck.y + 1.5)
        )
        unifiedBody.addQuadCurve(
            to: muzzleLow,
            control: CGPoint(x: muzzleLow.x + 3.2, y: chinTuck.y + 0.6)
        )
        unifiedBody.addQuadCurve(
            to: noseTip,
            control: CGPoint(x: noseTip.x - 1.2, y: muzzleLow.y - 2.0)
        )
        unifiedBody.addQuadCurve(
            to: browStop,
            control: CGPoint(x: noseTip.x + 1.4, y: browStop.y + 3.8)
        )
        unifiedBody.addCurve(
            to: crownTop,
            control1: CGPoint(x: browStop.x + 0.8, y: browStop.y - 7.8),
            control2: CGPoint(x: crownTop.x - 8.6, y: crownTop.y - 0.2)
        )
        unifiedBody.closeSubpath()

        let nearArmRimPath = makeTautStretchArmPath(
            shoulder: nearShoulder,
            wrist: nearFrontWrist,
            shoulderW: frontShoulderW,
            midW: frontMidW,
            wristW: frontWristW,
            isOpenShoulder: true
        )

        // Pass 1: Unified Outer Silhouette Rim (ZERO neck seam, ZERO hip seam, ZERO shoulder cutoff!)
        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
        } else {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(2.15)
        }
        ctx.addPath(unifiedBody)
        ctx.strokePath()
        ctx.addPath(nearArmRimPath)
        ctx.strokePath()
        ctx.restoreGState()

        // Pass 2: Clipped Volumetric 2.5D 15-Coat Unified Fill (Head + Neck + Convex Torso + Near Hind Leg)
        ctx.saveGState()
        ctx.addPath(unifiedBody)
        ctx.clip()

        let bodyBounds = unifiedBody.boundingBox.insetBy(dx: -6, dy: -6)
        if isOrange, let oGrad = orangeWhiteStretchGradient {
            ctx.drawLinearGradient(
                oGrad,
                start: CGPoint(x: rumpPeak.x, y: rumpPeak.y),
                end: CGPoint(x: poseX - 36.0, y: 222.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else if let bGrad = poseBodyGradient(coat) {
            ctx.drawLinearGradient(
                bGrad,
                start: CGPoint(x: rumpPeak.x, y: rumpPeak.y),
                end: CGPoint(x: poseX - 36.0, y: 222.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else {
            poseCoatBaseFillRGBA(coat).setFill(in: ctx)
            ctx.fill(bodyBounds)
        }

        // Coat-specific dorsal saddles, bicolor profile head masks & fur textures
        if isGougou {
            // Continuous British charcoal-slate cap + arched convex dorsal saddle wrapping cleanly over full spine & haunch!
            let saddle = CGMutablePath()
            saddle.move(to: CGPoint(x: noseTip.x - 8.0, y: rumpPeak.y - 44.0))
            saddle.addLine(to: CGPoint(x: rumpBack.x + 18.0, y: rumpPeak.y - 44.0))
            saddle.addLine(to: CGPoint(x: rumpBack.x + 18.0, y: nearHockBack.y - 12.0))
            saddle.addCurve(
                to: CGPoint(x: poseX + 16.0, y: rumpPeak.y + 62.0),
                control1: CGPoint(x: rumpBack.x - 8.0, y: nearHockBack.y - 20.0),
                control2: CGPoint(x: poseX + 34.0, y: rumpPeak.y + 72.0)
            )
            saddle.addCurve(
                to: CGPoint(x: poseX - 24.0, y: 196.0),
                control1: CGPoint(x: poseX + 2.0, y: rumpPeak.y + 52.0),
                control2: CGPoint(x: poseX - 8.0, y: 204.0)
            )
            // Classic British Bicolor slate cap sweeping above the white profile muzzle/cheek wedge
            saddle.addQuadCurve(
                to: CGPoint(x: crownTop.x - 4.0, y: crownTop.y + 20.5),
                control: CGPoint(x: poseX - 38.0, y: 202.0)
            )
            saddle.addQuadCurve(
                to: CGPoint(x: browStop.x - 4.0, y: browStop.y + 3.5),
                control: CGPoint(x: crownTop.x - 12.0, y: crownTop.y + 19.0)
            )
            saddle.closeSubpath()
            RGBA.hex(0x404650, 0.96).setFill(in: ctx)
            ctx.addPath(saddle)
            ctx.fillPath()

            // Subtle slate dorsal volume sheen tracking the convex spine
            RGBA.hex(0x555D6A, 0.32).setStroke(in: ctx)
            ctx.setLineWidth(5.2)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: thoracicRise.x + 4.0, y: thoracicRise.y + 2.0))
            ctx.addCurve(
                to: CGPoint(x: rumpPeak.x + 10.0, y: rumpPeak.y + 12.0),
                control1: CGPoint(x: thoracicRise.x + 14.0, y: thoracicRise.y - 16.0),
                control2: CGPoint(x: poseX + 12.0, y: rumpPeak.y + 8.0)
            )
            ctx.strokePath()
        } else if isTagore {
            // Silky Ragdoll smoky-fawn dorsal saddle + feathered walnut-seal haunch + seal profile muzzle mask!
            if let sGrad = stretchRagdollSaddleGrad {
                let sC = CGPoint(x: poseX + 14.0, y: rumpPeak.y + 28.0)
                ctx.drawRadialGradient(sGrad, startCenter: sC, startRadius: 6.0, endCenter: sC, endRadius: 68.0, options: [.drawsBeforeStartLocation])
            }
            if let hGrad = stretchRagdollHaunchGrad {
                let hC = CGPoint(x: rumpPeak.x + 8.0, y: rumpPeak.y + 52.0)
                ctx.drawRadialGradient(hGrad, startCenter: hC, startRadius: 4.0, endCenter: hC, endRadius: 42.0, options: [.drawsBeforeStartLocation])
            }
            if let tLeg = ragdollTagoreLimbGradient {
                ctx.saveGState()
                ctx.clip(to: CGRect(x: nearAnkleFront.x - 20.0, y: rumpPeak.y + 42.0, width: 76.0, height: groundY - rumpPeak.y))
                ctx.drawLinearGradient(
                    tLeg,
                    start: CGPoint(x: rumpPeak.x + 4.0, y: rumpPeak.y + 48.0),
                    end: CGPoint(x: nearAnkleFront.x, y: nearHockBack.y + 4.0),
                    options: [.drawsAfterEndLocation]
                )
                ctx.restoreGState()
            }
            // Feathered Ragdoll seal-point profile mask over nose/muzzle/eye + crisp white chin!
            if let outerMask = ragdollMaskOuterGradient {
                let mC = CGPoint(x: noseTip.x + 7.5, y: noseTip.y - 1.5)
                ctx.drawRadialGradient(outerMask, startCenter: mC, startRadius: 2.0, endCenter: mC, endRadius: 20.0, options: [.drawsBeforeStartLocation])
            }
            if let coreMask = ragdollMaskCoreGradient {
                let mC = CGPoint(x: noseTip.x + 4.0, y: noseTip.y - 0.5)
                ctx.drawRadialGradient(coreMask, startCenter: mC, startRadius: 1.0, endCenter: mC, endRadius: 11.5, options: [.drawsBeforeStartLocation])
            }
            RGBA.hex(0xFAF9F6, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: muzzleLow.x - 2.0, y: muzzleLow.y - 1.8, width: 14.5, height: 7.0))
        } else if isDevon {
            // Cocoa-chocolate rear saddle + cocoa profile crown/eye monocle patch + sinusoidal Marcel waves!
            let dSaddle = CGMutablePath()
            dSaddle.move(to: CGPoint(x: poseX - 10.0, y: rumpPeak.y - 40.0))
            dSaddle.addLine(to: CGPoint(x: rumpBack.x + 18.0, y: rumpPeak.y - 40.0))
            dSaddle.addLine(to: CGPoint(x: rumpBack.x + 18.0, y: rumpPeak.y + 34.0))
            dSaddle.addCurve(
                to: CGPoint(x: poseX + 8.0, y: rumpPeak.y + 48.0),
                control1: CGPoint(x: rumpPeak.x + 12.0, y: rumpPeak.y + 56.0),
                control2: CGPoint(x: poseX + 20.0, y: rumpPeak.y + 56.0)
            )
            dSaddle.addQuadCurve(
                to: CGPoint(x: poseX - 10.0, y: thoracicRise.y - 14.0),
                control: CGPoint(x: poseX - 4.0, y: thoracicRise.y + 12.0)
            )
            dSaddle.closeSubpath()
            RGBA.hex(0x4E3624, 0.95).setFill(in: ctx)
            ctx.addPath(dSaddle)
            ctx.fillPath()

            // Cocoa ear/temple/eye monocle patch on profile skull
            let headPatch = CGMutablePath()
            headPatch.move(to: CGPoint(x: crownTop.x - 12.0, y: crownTop.y - 8.0))
            headPatch.addLine(to: CGPoint(x: occiputBack.x + 6.0, y: crownTop.y - 8.0))
            headPatch.addQuadCurve(
                to: CGPoint(x: crownTop.x + 4.0, y: crownTop.y + 20.0),
                control: CGPoint(x: occiputBack.x + 4.0, y: crownTop.y + 14.0)
            )
            headPatch.addQuadCurve(
                to: CGPoint(x: crownTop.x - 14.5, y: crownTop.y + 15.5),
                control: CGPoint(x: crownTop.x - 6.0, y: crownTop.y + 21.5)
            )
            headPatch.closeSubpath()
            RGBA.hex(0x4E3624, 0.95).setFill(in: ctx)
            ctx.addPath(headPatch)
            ctx.fillPath()

            // Crisp sinusoidal Marcel wave fur ripples across the deep ivory ribcage/flank
            ctx.setLineCap(.round)
            let waveSpecs: [(x: CGFloat, y: CGFloat, dx: CGFloat, dy: CGFloat)] = [
                (poseX - 24.0, 184.0, 24.0, 10.0),
                (poseX - 14.0, 170.0, 26.0, 11.0),
                (poseX -  2.0, 158.0, 26.0, 11.5),
                (poseX + 10.0, 148.0, 24.0, 12.0)
            ]
            for w in waveSpecs {
                for pass in 0..<2 {
                    let yOff: CGFloat = (pass == 0) ? 0.0 : 1.5
                    (pass == 0 ? RGBA.hex(0xFFFFFF, 0.64) : RGBA.hex(0xAE9D8D, 0.78)).setStroke(in: ctx)
                    ctx.setLineWidth(1.4)
                    ctx.move(to: CGPoint(x: w.x, y: w.y + yOff))
                    ctx.addCurve(
                        to: CGPoint(x: w.x + w.dx, y: w.y + w.dy + yOff),
                        control1: CGPoint(x: w.x + w.dx * 0.34, y: w.y + w.dy + 2.4 + yOff),
                        control2: CGPoint(x: w.x + w.dx * 0.66, y: w.y - 2.4 + yOff)
                    )
                    ctx.strokePath()
                }
            }
        } else if isSiamese {
            if let toast = stretchSiameseToastedGrad {
                let sC = CGPoint(x: poseX + 12.0, y: rumpPeak.y + 24.0)
                ctx.drawRadialGradient(toast, startCenter: sC, startRadius: 6.0, endCenter: sC, endRadius: 62.0, options: [.drawsBeforeStartLocation])
            }
            if let sLeg = siameseLimbGradient {
                ctx.saveGState()
                ctx.clip(to: CGRect(x: nearAnkleFront.x - 22.0, y: rumpPeak.y + 46.0, width: 76.0, height: groundY - rumpPeak.y))
                ctx.drawLinearGradient(
                    sLeg,
                    start: CGPoint(x: rumpPeak.x + 4.0, y: rumpPeak.y + 52.0),
                    end: CGPoint(x: nearAnkleFront.x, y: nearHockBack.y + 2.0),
                    options: [.drawsAfterEndLocation]
                )
                ctx.restoreGState()
            }
            if let sMask = siameseMaskGradient {
                let mC = CGPoint(x: noseTip.x + 6.0, y: noseTip.y - 1.5)
                ctx.drawRadialGradient(sMask, startCenter: mC, startRadius: 2.0, endCenter: mC, endRadius: 19.0, options: [.drawsBeforeStartLocation])
            }
        }

        // Sleek light underbelly / front chest trim + profile muzzle/chin snow-cream puff
        if let bellyCol = poseCoatBellyRGBA(coat), !isGougou {
            // Subtle white chest/underbelly edge (thin & natural just like the reference photo!)
            let belly = CGMutablePath()
            belly.move(to: CGPoint(x: chinTuck.x - 2.0, y: chinTuck.y - 2.0))
            belly.addCurve(
                to: CGPoint(x: poseX - 16.0, y: chestLow.y - 8.5),
                control1: CGPoint(x: poseX - 36.0, y: chestLow.y - 11.0),
                control2: CGPoint(x: poseX - 24.0, y: chestLow.y - 7.5)
            )
            belly.addCurve(
                to: CGPoint(x: groinStifle.x + 1.0, y: groinStifle.y + 2.0),
                control1: CGPoint(x: poseX - 4.0, y: chestLow.y - 10.5),
                control2: CGPoint(x: poseX + 3.0, y: groinStifle.y + 8.0)
            )
            belly.addLine(to: CGPoint(x: groinStifle.x - 4.0, y: groundY + 4.0))
            belly.addLine(to: CGPoint(x: noseTip.x - 8.0, y: groundY + 4.0))
            belly.closeSubpath()
            bellyCol.withAlpha(isOrange ? 0.90 : 0.82).setFill(in: ctx)
            ctx.addPath(belly)
            ctx.fillPath()

            // Crisp white lower muzzle/chin wedge matching the reference photo's white snout & chin!
            if isOrange || coat == .tabbyMittens || coat == .tabbyNaonao ||
                coat == .munchkinDobby || coat == .goldenDatou || coat == .silverShaded ||
                coat == .silverWuhua || coat == .shorthair {
                let muzzlePatch = CGMutablePath()
                muzzlePatch.move(to: CGPoint(x: noseTip.x - 3.0, y: noseTip.y + 1.0))
                muzzlePatch.addQuadCurve(
                    to: CGPoint(x: crownTop.x - 2.0, y: crownTop.y + 23.0),
                    control: CGPoint(x: muzzleLow.x + 6.0, y: muzzleLow.y - 5.0)
                )
                muzzlePatch.addLine(to: CGPoint(x: chinTuck.x + 12.0, y: chinTuck.y + 8.0))
                muzzlePatch.addLine(to: CGPoint(x: noseTip.x - 4.0, y: chinTuck.y + 8.0))
                muzzlePatch.closeSubpath()
                bellyCol.withAlpha(isOrange ? 0.96 : 0.88).setFill(in: ctx)
                ctx.addPath(muzzlePatch)
                ctx.fillPath()
            }
        }

        // Flowing curved tabby stripes sweeping organically perpendicular to the steep convex spine,
        // across the deep ribcage/flank/pear thigh, plus realistic side-profile cheek "pencil" stripes!
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setFill(in: ctx)
            let bandSpecs: [(dx: CGFloat, dy: CGFloat, len: CGFloat, thick: CGFloat, bow: CGFloat, endDX: CGFloat)] = [
                (-24.0, 166.0, 34.0, 3.8, -4.0,  7.0), // withers / shoulder band
                (-14.0, 146.0, 46.0, 4.4, -5.5, 10.0), // upper thoracic ribcage
                ( -2.0, 130.0, 56.0, 4.9, -7.0, 12.0), // deep mid-ribcage sweep
                ( 11.0, 121.0, 62.0, 5.2, -7.5, 13.0), // broad lumbar flank
                ( 24.0, 117.0, 64.0, 5.0, -6.0, 10.0), // upper croup/haunch
                ( 37.0, 121.0, 62.0, 4.8, -4.0,  5.0), // outer pear haunch
                ( 48.0, 136.0, 52.0, 4.3, -2.2, -5.0)  // posterior thigh sweep
            ]
            for (i, band) in bandSpecs.enumerated() {
                let u = CGFloat(i) / CGFloat(bandSpecs.count - 1)
                let topPt = CGPoint(
                    x: poseX + band.dx + effectiveSpanBonus * 0.35 * u,
                    y: band.dy + spec.rumpDrop * (0.28 + 0.72 * u) - spec.ribBulge * (0.68 * (1.0 - abs(u - 0.45)))
                )
                let adjLen = max(24.0, band.len + (spec.ribBulge + spec.groinDrop) * 0.68)
                let botPt = CGPoint(x: topPt.x + band.endDX, y: topPt.y + adjLen)
                let midC1 = CGPoint(x: topPt.x + band.bow - band.thick * 0.46, y: topPt.y + adjLen * 0.48)
                let midC2 = CGPoint(x: topPt.x + band.bow + band.thick * 0.64, y: topPt.y + adjLen * 0.48)
                let sp = CGMutablePath()
                sp.move(to: CGPoint(x: topPt.x - band.thick * 0.44, y: topPt.y - 4.0))
                sp.addQuadCurve(to: botPt, control: midC1)
                sp.addQuadCurve(to: CGPoint(x: topPt.x + band.thick * 0.56, y: topPt.y - 4.0), control: midC2)
                sp.closeSubpath()
                ctx.addPath(sp)
                ctx.fillPath()
            }

            // Horizontal-curved thigh/shin tabby bands above the white hind sock (matching reference photo!)
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(3.0)
            ctx.setLineCap(.round)
            for frac: CGFloat in [0.46, 0.68, 0.85] {
                let fy = rumpBack.y + (nearHockBack.y - rumpBack.y) * frac
                let fx = rumpBack.x + (nearHockBack.x - rumpBack.x) * frac
                ctx.move(to: CGPoint(x: fx + 4.0, y: fy - 1.2))
                ctx.addQuadCurve(
                    to: CGPoint(x: fx - 24.0, y: fy + 4.2),
                    control: CGPoint(x: fx - 10.0, y: fy - 1.2)
                )
            }
            ctx.strokePath()

            // Natural side-profile forehead & 2 sweeping cheek tabby "pencil" ribbons (visible in photo!)
            stripeCol.withAlpha(0.75).setStroke(in: ctx)
            ctx.setLineWidth(1.85)
            // Forehead crown wisp
            ctx.move(to: CGPoint(x: crownTop.x - 9.0, y: crownTop.y + 8.0))
            ctx.addQuadCurve(
                to: CGPoint(x: crownTop.x + 2.0, y: crownTop.y + 4.5),
                control: CGPoint(x: crownTop.x - 3.5, y: crownTop.y + 5.2)
            )
            // Upper cheek pencil ribbon sweeping backward from outer eye corner
            ctx.move(to: CGPoint(x: crownTop.x - 4.0, y: crownTop.y + 15.2))
            ctx.addQuadCurve(
                to: CGPoint(x: occiputBack.x + 4.5, y: crownTop.y + 18.5),
                control: CGPoint(x: crownTop.x + 6.0, y: crownTop.y + 15.8)
            )
            // Lower cheek tabby ribbon sweeping toward neck/jaw
            ctx.move(to: CGPoint(x: crownTop.x - 5.5, y: crownTop.y + 19.6))
            ctx.addQuadCurve(
                to: CGPoint(x: occiputBack.x + 3.0, y: crownTop.y + 23.0),
                control: CGPoint(x: crownTop.x + 5.0, y: crownTop.y + 20.6)
            )
            ctx.strokePath()
        }

        // Crisp angled white digitigrade hind sock up to the raised hock (matching reference photo!)
        drawHindSockClipped(
            in: ctx,
            ankleFront: nearAnkleFront,
            hockBack: nearHockBack,
            pawToeTip: nearPawToeTip,
            groundY: groundY,
            coat: coat
        )

        // 3D Volumetric Ambient-Occlusion (AO) Shading — vital for pure-white Yige & all coats!
        if !isDarkRim {
            let bellyAOGrad = spec.useCoolAO ? stretchCoolLightAOGrad : stretchWarmLightAOGrad
            let groinAOGrad = spec.useCoolAO ? stretchCoolGroinAOGrad : stretchWarmGroinAOGrad

            // (a) Ventral belly & low chest underside AO shading
            if let vAO = bellyAOGrad {
                ctx.saveGState()
                let aoBand = CGMutablePath()
                aoBand.move(to: CGPoint(x: poseX - 44.0, y: chestLow.y + 4.0))
                aoBand.addCurve(
                    to: CGPoint(x: groinStifle.x + 8.0, y: groinStifle.y + 4.0),
                    control1: CGPoint(x: poseX - 16.0, y: chestLow.y + 2.0),
                    control2: CGPoint(x: poseX - 2.0, y: groinStifle.y + 9.0)
                )
                aoBand.addLine(to: CGPoint(x: groinStifle.x + 4.0, y: groinStifle.y - 16.0))
                aoBand.addCurve(
                    to: CGPoint(x: poseX - 44.0, y: chestLow.y - 16.0),
                    control1: CGPoint(x: poseX - 4.0, y: groinStifle.y - 4.0),
                    control2: CGPoint(x: poseX - 18.0, y: chestLow.y - 12.0)
                )
                aoBand.closeSubpath()
                ctx.addPath(aoBand)
                ctx.clip()
                ctx.drawLinearGradient(
                    vAO,
                    start: CGPoint(x: poseX - 12.0, y: chestLow.y + 2.0),
                    end: CGPoint(x: poseX - 16.0, y: chestLow.y - 20.0),
                    options: [.drawsBeforeStartLocation]
                )
                ctx.restoreGState()
            }

            // (b) Inner thigh / stifle radial AO separating muscular pear haunch from flank
            if let gAO = groinAOGrad {
                let gCenter = CGPoint(x: groinStifle.x + 6.0, y: groinStifle.y + 2.0)
                ctx.drawRadialGradient(
                    gAO,
                    startCenter: gCenter,
                    startRadius: 2.0,
                    endCenter: gCenter,
                    endRadius: spec.isLightCoat ? 28.0 : 22.0,
                    options: [.drawsBeforeStartLocation]
                )
            }

            // (c) Soft under-jaw / neck crease AO so side-profile head reads with clean 3D depth
            if let nAO = groinAOGrad {
                let nCenter = CGPoint(x: occiputBack.x + 2.0, y: crownTop.y + 24.0)
                ctx.drawRadialGradient(
                    nAO,
                    startCenter: nCenter,
                    startRadius: 2.0,
                    endCenter: nCenter,
                    endRadius: 20.0,
                    options: [.drawsBeforeStartLocation]
                )
            }

            // (d) Luminous dorsal rim highlight tracking the steep convex spine & rounded rump dome
            RGBA(1.0, 0.99, 0.96, spec.isLightCoat ? 0.34 : 0.24).setStroke(in: ctx)
            ctx.setLineWidth(3.4)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: thoracicRise.x + 3.0, y: thoracicRise.y + 2.0))
            ctx.addCurve(
                to: CGPoint(x: rumpPeak.x + 8.0, y: rumpPeak.y + 4.5),
                control1: CGPoint(x: thoracicRise.x + 12.0, y: thoracicRise.y - 16.0),
                control2: CGPoint(x: poseX + 10.0, y: rumpPeak.y + 3.5)
            )
            ctx.strokePath()
        } else {
            // Glossy slate-blue dorsal sheen along classic black cat's convex back
            RGBA(0.45, 0.52, 0.62, 0.18).setStroke(in: ctx)
            ctx.setLineWidth(3.2)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: thoracicRise.x + 4.0, y: thoracicRise.y + 2.0))
            ctx.addCurve(
                to: CGPoint(x: rumpPeak.x + 7.0, y: rumpPeak.y + 4.5),
                control1: CGPoint(x: thoracicRise.x + 12.0, y: thoracicRise.y - 15.0),
                control2: CGPoint(x: poseX + 10.0, y: rumpPeak.y + 4.0)
            )
            ctx.strokePath()
        }
        ctx.restoreGState()

        // Delicate organic anterior thigh crease defining pear haunch separation from flank
        let thighCrease = isDarkRim
            ? contourMintRGBA.withAlpha(0.56)
            : creaseRGBA(coat).withAlpha(spec.isLightCoat ? 0.48 : 0.36)
        thighCrease.setStroke(in: ctx)
        ctx.setLineWidth(isDarkRim ? 1.15 : 1.05)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: groinStifle.x + 3.0, y: groinStifle.y - 3.0))
        ctx.addQuadCurve(
            to: CGPoint(x: groinStifle.x + 13.0, y: groinStifle.y - 19.0),
            control: CGPoint(x: groinStifle.x + 11.5, y: groinStifle.y - 8.0)
        )
        // Subtle squishy primordial-pouch fold contour on mega-chonk `大头` only (medium-chubby Mimi/Yige stay smoothly rounded!)
        if spec.bellySag >= 5.5 {
            ctx.move(to: CGPoint(x: groinStifle.x + 1.5, y: groinStifle.y - 1.5))
            ctx.addQuadCurve(
                to: CGPoint(x: groinStifle.x - 14.5, y: groinStifle.y + 6.0),
                control: CGPoint(x: groinStifle.x - 5.5, y: groinStifle.y + 5.8)
            )
        }
        ctx.strokePath()

        // Longhair plush chest ruff, cheek tufts & subtle rear-haunch feathering on Yige & Tagore
        if isYige || isTagore {
            let ruffCol: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.99) : RGBA.hex(0xF6F1E8, 0.98)
            let ruffRim: RGBA = isYige ? RGBA.hex(0xB4BECC, 0.54) : RGBA.hex(0xCBBBA8, 0.44)
            let ruff = CGMutablePath()
            ruff.move(to: CGPoint(x: chinTuck.x + 8.0, y: chinTuck.y - 4.0))
            ruff.addQuadCurve(to: CGPoint(x: poseX - 36.0, y: chestLow.y + 1.0), control: CGPoint(x: poseX - 48.0, y: chestLow.y - 1.5))
            ruff.addQuadCurve(to: CGPoint(x: poseX - 22.0, y: chestLow.y + 1.5), control: CGPoint(x: poseX - 29.0, y: chestLow.y + 6.5))
            ruff.addQuadCurve(to: CGPoint(x: poseX - 12.0, y: chestLow.y - 7.0), control: CGPoint(x: poseX - 15.0, y: chestLow.y + 1.5))
            ruff.addQuadCurve(to: CGPoint(x: occiputBack.x + 6.0, y: crownTop.y + 12.0), control: CGPoint(x: poseX - 18.0, y: crownTop.y + 20.0))
            ruff.closeSubpath()
            ruffCol.setFill(in: ctx)
            ctx.addPath(ruff)
            ctx.fillPath()
            ruffRim.setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            ctx.addPath(ruff)
            ctx.strokePath()

            // Feathery crown loft tuft on Yige
            if isYige && physics.assignedHat == .none {
                let loft = CGMutablePath()
                loft.move(to: CGPoint(x: crownTop.x - 5.0, y: crownTop.y + 1.0))
                loft.addQuadCurve(to: CGPoint(x: crownTop.x + 1.0, y: crownTop.y - 4.2), control: CGPoint(x: crownTop.x - 2.8, y: crownTop.y - 3.2))
                loft.addQuadCurve(to: CGPoint(x: crownTop.x + 6.5, y: crownTop.y + 1.2), control: CGPoint(x: crownTop.x + 4.4, y: crownTop.y - 2.6))
                loft.closeSubpath()
                ruffCol.setFill(in: ctx)
                ctx.addPath(loft)
                ctx.fillPath()
            }
        }

        // Near hind foot sculpted 3 toes planted cleanly at `nearPawToeTip`
        drawHindFootToes(
            in: ctx,
            pawToeTip: nearPawToeTip,
            groundY: groundY,
            coat: coat,
            isFar: false
        )

        // Pass 2c: Near Straight Taut Sloping Front Arm (passing directly beneath low-tucked chin!)
        drawTautStretchArm(
            in: ctx,
            shoulder: nearShoulder,
            wrist: nearFrontWrist,
            groundY: groundY,
            shoulderW: frontShoulderW,
            midW: frontMidW,
            wristW: frontWristW,
            coat: coat,
            spec: spec,
            isFar: false,
            drawOutline: false
        )

        // 5. Wearable Neck Accessory tucked naturally at the neck/shoulder collar
        if physics.assignedAccessory != .none {
            drawAccessoryGraphic(
                in: ctx,
                accessory: physics.assignedAccessory,
                center: CGPoint(x: crownTop.x + 17.0, y: crownTop.y + 20.5),
                neckHalfW: 18.0,
                tilt: -0.44,
                sway: 0,
                jiggleY: 0,
                tailScaleY: 0.62,
                isFlipped: isFlipped != mirrorOutward
            )
        }

        // 6. Near Side-Profile Ear (drawn above skull join with inner concha facing forward-left!)
        drawStretchProfileEar(
            in: ctx,
            baseFront: nearEarBaseFront,
            baseBack: nearEarBaseBack,
            tip: nearEarTip,
            coat: coat,
            spec: spec,
            isFar: false
        )

        // 7. Serene Non-Smiling Side-Profile Face (single calm closed eye slit, profile nose,
        //    quiet closed lip tuck, forward whiskers — ZERO sideways smile or laugh!)
        drawStretchProfileFace(
            in: ctx,
            crownTop: crownTop,
            noseTip: noseTip,
            muzzleLow: muzzleLow,
            headScale: hs,
            coat: coat,
            eyeTheme: eyeTheme
        )

        // 8. Wearable Hat anchored cleanly on the profile crown
        if physics.assignedHat != .none {
            ctx.saveGState()
            ctx.translateBy(x: crownTop.x - 1.5, y: crownTop.y + 15.0)
            ctx.rotate(by: -0.22)
            ctx.scaleBy(x: 0.68, y: 0.68)
            drawHatGraphic(
                in: ctx,
                hat: physics.assignedHat,
                coat: coat,
                yawRad: -0.75,
                pitchRad: 0.14,
                centerOffset: .zero,
                bounceY: 0,
                scale: 0.94
            )
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }
}

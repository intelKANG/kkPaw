import Foundation
import CoreGraphics

// MARK: - 5 Bespoke Feline Sleeping Postures (Overhauled v3)
//
// 1. `.loaf`          -> `drawLoafTuckedChest`        (揣手趴睡 / 农民揣猫猫吐司)
// 2. `.pawOverFace`   -> `drawFaceHugSleepingPaw`     (小爪捂脸睡 — furry dorsal paw, zero 3rd paw)
// 3. `.curledBall`    -> `drawCurledBallSleepBuddy`   (团成毛球睡 — asymmetric spiral croissant)
// 4. `.bellyUpSprawl` -> `drawBellyUpSprawlSleepBuddy`(四仰八叉露肚皮睡 — true 2.5D diagonal supine)
// 5. `.sideSleeper`   -> `drawSideSleeperBuddy`       (侧躺伸腿睡 — pillow-arm cheek rest & staggered hind legs)

extension CatRenderer {

    // MARK: - Shared Private Sleep-Pose Geometry & Fur Helpers

    /// Canonical 15-coat girth proportions calibrated to `drawScruffDragBuddy` (Big Chonk -> Chubby -> Medium-Chubby -> Standard -> Skinny).
    private static func sleepGirthSpec(_ coat: CatCoatTheme) -> (bodyScale: CGFloat, limbScale: CGFloat, tailWidth: CGFloat) {
        switch coat {
        case .goldenDatou:     return (1.15, 1.16, 14.4) // 大胖
        case .silverShaded:    return (1.09, 1.10, 13.0) // 胖
        case .exoticMimi:      return (1.03, 1.04, 12.8) // 清爽中胖
        case .chinchillaYige:  return (1.05, 1.06, 15.2) // 中胖 + 长毛
        case .ragdollTagore:   return (1.03, 1.04, 14.4) // 微胖长身
        case .munchkinDobby:   return (1.02, 0.98, 11.0) // 微圆矮脚
        case .silverWuhua:     return (1.01, 1.00, 11.4)
        case .tabbyNaonao:     return (0.98, 0.92,  9.8)
        case .blueWhiteGougou: return (0.96, 0.96, 12.0)
        case .siamese:         return (0.91, 0.88,  9.2) // 偏瘦
        case .devonRex:        return (0.85, 0.82,  8.8) // 极瘦
        case .tabbyMittens:    return (0.84, 0.83,  8.8) // 极瘦
        case .orangeWhite, .shorthair, .classicBlack:
            return (1.00, 1.00, 11.4)
        }
    }

    /// Returns whether the coat features pale/white feathered mitten toes over darker/patterned forearms.
    private static func sleepCoatHasWhiteMittens(_ coat: CatCoatTheme) -> Bool {
        switch coat {
        case .orangeWhite, .tabbyMittens, .tabbyNaonao, .ragdollTagore,
             .silverShaded, .silverWuhua, .munchkinDobby, .shorthair,
             .blueWhiteGougou, .chinchillaYige, .devonRex:
            return true
        case .classicBlack, .siamese, .exoticMimi, .goldenDatou:
            return false
        }
    }

    /// Cached coat-accurate limb gradient across all 15 coats.
    private static func sleepLimbGradient(_ coat: CatCoatTheme) -> CGGradient? {
        switch coat {
        case .ragdollTagore:   return ragdollTagoreLimbGradient
        case .orangeWhite:     return orangeWhiteStretchGradient
        case .siamese:         return siameseLimbGradient
        case .goldenDatou:     return goldenDatouLimbGradient
        case .chinchillaYige:  return chinchillaYigeLimbGradient
        case .silverShaded:    return silverShadedLimbGradient
        case .silverWuhua:     return silverWuhuaLimbGradient
        case .tabbyMittens:    return tabbyMittensLimbGradient
        case .tabbyNaonao:     return tabbyNaonaoLimbGradient
        case .exoticMimi:      return exoticMimiLimbGradient
        case .munchkinDobby:   return munchkinDobbyLimbGradient
        case .blueWhiteGougou: return blueWhiteGougouLimbGradient
        case .devonRex:        return devonRexLimbGradient
        case .classicBlack, .shorthair:
            return nil
        }
    }

    /// Fills a clipped limb or torso region with coat-accurate 15-coat gradient or base fur fill.
    private static func fillSleepCoatRegion(
        in ctx: CGContext,
        coat: CatCoatTheme,
        bounds: CGRect,
        start: CGPoint,
        end: CGPoint,
        isLimb: Bool
    ) {
        if isLimb {
            if let lGrad = sleepLimbGradient(coat) {
                ctx.drawLinearGradient(
                    lGrad,
                    start: start,
                    end: end,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                let col: RGBA = (coat == .blueWhiteGougou) ? RGBA.hex(0xF8F8F6) : limbRGBA(coat)
                col.setFill(in: ctx)
                ctx.fill(bounds)
            }
        } else {
            if coat == .orangeWhite, let oGrad = orangeWhiteStretchGradient {
                ctx.drawLinearGradient(
                    oGrad,
                    start: start,
                    end: end,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else if let bGrad = poseBodyGradient(coat) {
                ctx.drawLinearGradient(
                    bGrad,
                    start: start,
                    end: end,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                poseCoatBaseFillRGBA(coat).setFill(in: ctx)
                ctx.fill(bounds)
            }
        }
    }

    /// Direction-agnostic tapered curved limb path (`p0 -> p1 -> p2`) with mid-belly width control
    /// and a tangent-aligned rounded distal cap (works cleanly at any angle).
    private static func makeSleepTaperedLimbPath(
        p0: CGPoint,
        p1: CGPoint,
        p2: CGPoint,
        w0: CGFloat,
        wMid: CGFloat,
        w1: CGFloat
    ) -> CGPath {
        let steps = 14
        var upper: [CGPoint] = []
        var lower: [CGPoint] = []
        upper.reserveCapacity(steps + 1)
        lower.reserveCapacity(steps + 1)

        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let mt = 1.0 - t
            let p = quadPoint(p0, p1, p2, t: t)
            let tan = quadTangent(p0, p1, p2, t: t)
            let len = max(0.001, hypot(tan.x, tan.y))
            let nx = -tan.y / len
            let ny = tan.x / len
            let w = mt * mt * w0 + 2.0 * mt * t * wMid + t * t * w1
            let hw = w * 0.5
            upper.append(CGPoint(x: p.x + nx * hw, y: p.y + ny * hw))
            lower.append(CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
        }

        let endTan = quadTangent(p0, p1, p2, t: 1.0)
        let endLen = max(0.001, hypot(endTan.x, endTan.y))
        let capCtrl = CGPoint(
            x: p2.x + (endTan.x / endLen) * (w1 * 0.58),
            y: p2.y + (endTan.y / endLen) * (w1 * 0.58)
        )

        let path = CGMutablePath()
        path.move(to: upper[0])
        for i in 1...steps { path.addLine(to: upper[i]) }
        path.addQuadCurve(to: lower[steps], control: capCtrl)
        for i in stride(from: steps - 1, through: 0, by: -1) { path.addLine(to: lower[i]) }
        path.closeSubpath()
        return path
    }

    /// Open-shoulder outer rim path matching `makeSleepTaperedLimbPath` (never strokes across the base seam!).
    private static func makeSleepTaperedLimbRimPath(
        p0: CGPoint,
        p1: CGPoint,
        p2: CGPoint,
        w0: CGFloat,
        wMid: CGFloat,
        w1: CGFloat,
        startIdx: Int = 2
    ) -> CGPath {
        let steps = 14
        var upper: [CGPoint] = []
        var lower: [CGPoint] = []
        upper.reserveCapacity(steps + 1)
        lower.reserveCapacity(steps + 1)

        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let mt = 1.0 - t
            let p = quadPoint(p0, p1, p2, t: t)
            let tan = quadTangent(p0, p1, p2, t: t)
            let len = max(0.001, hypot(tan.x, tan.y))
            let nx = -tan.y / len
            let ny = tan.x / len
            let w = mt * mt * w0 + 2.0 * mt * t * wMid + t * t * w1
            let hw = w * 0.5
            upper.append(CGPoint(x: p.x + nx * hw, y: p.y + ny * hw))
            lower.append(CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
        }

        let endTan = quadTangent(p0, p1, p2, t: 1.0)
        let endLen = max(0.001, hypot(endTan.x, endTan.y))
        let capCtrl = CGPoint(
            x: p2.x + (endTan.x / endLen) * (w1 * 0.58),
            y: p2.y + (endTan.y / endLen) * (w1 * 0.58)
        )

        let idx = max(0, min(steps - 1, startIdx))
        let path = CGMutablePath()
        path.move(to: upper[idx])
        for i in (idx + 1)...steps { path.addLine(to: upper[i]) }
        path.addQuadCurve(to: lower[steps], control: capCtrl)
        for i in stride(from: steps - 1, through: idx, by: -1) { path.addLine(to: lower[i]) }
        return path
    }

    /// Soft swept rounded longhair cloud billow for Chinchilla Yige & Ragdoll Tagore (ZERO sharp triangles!).
    private static func drawSleepLonghairCloud(
        in ctx: CGContext,
        cx: CGFloat,
        cy: CGFloat,
        rx: CGFloat,
        ry: CGFloat,
        arcStart: CGFloat,
        arcEnd: CGFloat,
        coat: CatCoatTheme,
        fillOverride: RGBA? = nil
    ) {
        let isYige = (coat == .chinchillaYige)
        let rect = CGRect(x: cx - rx, y: cy - ry, width: rx * 2.0, height: ry * 2.0)
        let fillC: RGBA = fillOverride ?? (isYige ? RGBA.hex(0xFFFFFF, 0.99) : RGBA.hex(0x6E5645, 0.96))
        fillC.setFill(in: ctx)
        ctx.fillEllipse(in: rect)

        let rimC: RGBA = isYige ? RGBA.hex(0xB4BECC, 0.44) : RGBA.hex(0x9A8470, 0.36)
        rimC.setStroke(in: ctx)
        ctx.setLineWidth(0.90)
        ctx.setLineCap(.round)
        ctx.saveGState()
        ctx.translateBy(x: cx, y: cy)
        ctx.scaleBy(x: rx, y: ry)
        ctx.addArc(center: .zero, radius: 1.0, startAngle: arcStart, endAngle: arcEnd, clockwise: false)
        ctx.restoreGState()
        ctx.strokePath()
    }

    /// Furry dorsal/outer feline paw silhouette (palm faces INWARD toward the face or desk —
    /// NEVER an outward-facing 3-bean palm stamp!). Features plush coat fur, feathered white mitten toes
    /// on mitted coats, 2 delicate curved toe-knuckle lines, and an optional tiny 1.4pt inner pad sliver.
    private static func drawSleepDorsalPaw(
        in ctx: CGContext,
        at pt: CGPoint,
        angle: CGFloat,
        rx: CGFloat,
        ry: CGFloat,
        coat: CatCoatTheme,
        showInnerPadSliver: Bool,
        flattenBottom: Bool = false
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)
        let hasMitten = sleepCoatHasWhiteMittens(coat)
        let baseFill: RGBA = isDarkRim ? catBlackRGBA : (hasMitten ? pawRGBA(coat) : limbRGBA(coat))
        let wristFur: RGBA = isDarkRim ? catBlackRGBA : ((coat == .orangeWhite) ? RGBA.hex(0xDC944B) : limbRGBA(coat))
        let rimCol: RGBA = isDarkRim ? blackOutlineRGBA : (isYige ? RGBA.hex(0xB4BECC, 0.54) : poseOuterRimRGBA(coat))

        ctx.saveGState()
        ctx.translateBy(x: pt.x, y: pt.y)
        ctx.rotate(by: angle)

        // Asymmetric plush paw-back contour: fuller rounded knuckle dome on the left (-X = toes),
        // smoothly tapering toward wrist on the right (+X), softly flattened sole when resting on desk.
        let p = CGMutablePath()
        let botY: CGFloat = flattenBottom ? ry * 0.84 : ry * 0.98
        p.move(to: CGPoint(x: rx * 0.96, y: -ry * 0.42))
        p.addCurve(
            to: CGPoint(x: -rx * 0.94, y: -ry * 0.06),
            control1: CGPoint(x: rx * 0.42, y: -ry * 1.12),
            control2: CGPoint(x: -rx * 0.62, y: -ry * 1.06)
        )
        p.addCurve(
            to: CGPoint(x: -rx * 0.52, y: botY),
            control1: CGPoint(x: -rx * 1.10, y: ry * 0.46),
            control2: CGPoint(x: -rx * 0.88, y: botY * 1.04)
        )
        p.addCurve(
            to: CGPoint(x: rx * 0.92, y: ry * 0.46),
            control1: CGPoint(x: 0.0, y: botY * (flattenBottom ? 0.98 : 1.05)),
            control2: CGPoint(x: rx * 0.62, y: botY * 0.92)
        )
        p.addQuadCurve(
            to: CGPoint(x: rx * 0.96, y: -ry * 0.42),
            control: CGPoint(x: rx * 1.12, y: 0.0)
        )
        p.closeSubpath()

        // Outer rim pass for dark cat (classic black pops crisply on dark wallpapers)
        if isDarkRim {
            rimCol.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.addPath(p)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(p)
        ctx.clip()

        let clipBounds = CGRect(x: -rx * 1.3, y: -ry * 1.3, width: rx * 2.6, height: ry * 2.6)
        baseFill.setFill(in: ctx)
        ctx.fill(clipBounds)

        // Feathered fur transition from wrist (+X) into soft white/pale mitten toes (-X)
        if hasMitten && coat != .chinchillaYige && coat != .blueWhiteGougou && coat != .devonRex {
            if let mittenGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [
                    wristFur.withAlpha(0.92).cgColor,
                    wristFur.withAlpha(0.32).cgColor,
                    baseFill.withAlpha(0.0).cgColor
                ] as CFArray,
                locations: [0.0, 0.48, 1.0]
            ) {
                ctx.drawLinearGradient(
                    mittenGrad,
                    start: CGPoint(x: rx * 1.05, y: 0),
                    end: CGPoint(x: -rx * 0.18, y: 0),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }

        // Subtle cool-silver plush AO on underside for pure-white Yige & light coats
        if isYige {
            if let aoGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [RGBA.hex(0xD2DCE8, 0.56).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(
                    aoGrad,
                    start: CGPoint(x: 0, y: botY + 1.0),
                    end: CGPoint(x: 0, y: -ry * 0.15),
                    options: [.drawsBeforeStartLocation]
                )
            }
        } else if !isDarkRim {
            RGBA(0.14, 0.10, 0.12, 0.10).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -rx * 0.85, y: botY * 0.32, width: rx * 1.70, height: ry * 0.90))
        }

        // Soft dorsal top highlight sheen
        RGBA(1.0, 1.0, 1.0, isDarkRim ? 0.10 : 0.24).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -rx * 0.54, y: -ry * 0.78, width: rx * 1.06, height: ry * 0.54))

        // Optional tiny 1.4pt sliver of inner pink/coat pad peeking along the bottom inner curled edge
        if showInnerPadSliver {
            let beans = posePawBeanColors(coat)
            beans.fill.withAlpha(0.86).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -rx * 0.42, y: botY - 1.9, width: rx * 0.74, height: 2.8))
        }

        ctx.restoreGState()

        // Delicate outer silhouette stroke (skip on classicBlack which already has Pass 1 rim)
        if !isDarkRim {
            rimCol.setStroke(in: ctx)
            ctx.setLineWidth(1.08)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.addPath(p)
            ctx.strokePath()
        }

        // 2 delicate curved toe-knuckle crease arcs defining 3 plump curled dorsal toes
        creaseRGBA(coat).withAlpha(isDarkRim ? 0.78 : 0.62).setStroke(in: ctx)
        ctx.setLineWidth(1.02)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: -rx * 0.86, y: -ry * 0.24))
        ctx.addQuadCurve(
            to: CGPoint(x: -rx * 0.36, y: -ry * 0.14),
            control: CGPoint(x: -rx * 0.62, y: -ry * 0.34)
        )
        ctx.move(to: CGPoint(x: -rx * 0.84, y: ry * 0.32))
        ctx.addQuadCurve(
            to: CGPoint(x: -rx * 0.30, y: ry * 0.34),
            control: CGPoint(x: -rx * 0.56, y: ry * 0.44)
        )
        ctx.strokePath()

        ctx.restoreGState()
    }

    // MARK: - #1 揣手趴睡 (`.loaf` / 农民揣猫猫吐司)

    /// Sleeping Pose #1 overlay (`.loaf` — 揣手趴睡 / 农民揣):
    /// Draws a grounded lower-chest shadow + two plump inward-folded front wrist/forearm cushions
    /// nestled symmetrically beneath the chin/chest, with coat-accurate fur, tabby wrist rings,
    /// Ragdoll gradient, inward fold creases, and soft fluffy chest-fur overlap!
    static func drawLoafTuckedChest(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        headCenter: CGPoint,
        lieS: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme
    ) {
        let tuckRaw = max(0, min(1, (lieS - 0.54) / 0.28))
        let tuck = tuckRaw * tuckRaw * (3.0 - 2.0 * tuckRaw)
        guard tuck > 0.01 else { return }

        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)
        let isTagore = (coat == .ragdollTagore)
        let isDevon = (coat == .devonRex)
        let isGougou = (coat == .blueWhiteGougou)
        let isOrange = (coat == .orangeWhite)

        let girth = sleepGirthSpec(coat)
        let wScale: CGFloat = girth.bodyScale
        let breathY: CGFloat = physics.breathingOffset * 0.28
        let popY: CGFloat = (1.0 - tuck) * 5.0
        let baseY: CGFloat = seatY - 5.5 + breathY + popY

        ctx.saveGState()
        ctx.setAlpha(tuck)

        // 1. Soft grounding contact shadow under the lower chest & tucked forearms (cleanly above keyboard bezel!)
        RGBA(0.05, 0.05, 0.08, 0.22).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(
            x: seatX - 42.0 * wScale,
            y: seatY + 0.5 + popY * 0.5,
            width: 84.0 * wScale,
            height: 7.5
        ))
        RGBA(0.04, 0.04, 0.07, 0.16).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(
            x: seatX - 31.0 * wScale,
            y: seatY + 2.0 + popY * 0.5,
            width: 62.0 * wScale,
            height: 4.8
        ))

        // 2. Two plump, inward-folded front wrist/forearm cushions ("农民揣") nestled symmetrically
        //    at `x = seatX ± 22..26, y = seatY + 4..10`, tapering inward toward center chest!
        for side: CGFloat in [-1.0, 1.0] {
            let outerX = seatX + side * (25.5 * wScale)
            let midX = seatX + side * (16.5 * wScale)
            let innerX = seatX + side * (3.2 * wScale)

            let cushion = CGMutablePath()
            // Start at upper-outer elbow shoulder nestle
            cushion.move(to: CGPoint(x: outerX + side * 4.5, y: baseY - 2.6))
            // Rounded outer elbow/wrist bulge sweeping down to desk
            cushion.addCurve(
                to: CGPoint(x: outerX - side * 2.0, y: baseY + 8.2),
                control1: CGPoint(x: outerX + side * 9.8, y: baseY + 1.2),
                control2: CGPoint(x: outerX + side * 6.8, y: baseY + 8.6)
            )
            // Flat-settled lower wrist cushion tapering smoothly inward toward center chest tuck
            cushion.addCurve(
                to: CGPoint(x: innerX, y: baseY + 6.8),
                control1: CGPoint(x: midX + side * 2.5, y: baseY + 8.8),
                control2: CGPoint(x: innerX + side * 6.5, y: baseY + 8.4)
            )
            // Rounded inward-tucked paw-knuckle tip tucked snugly beneath chest center
            cushion.addCurve(
                to: CGPoint(x: innerX + side * 3.6, y: baseY - 0.6),
                control1: CGPoint(x: innerX - side * 2.4, y: baseY + 4.4),
                control2: CGPoint(x: innerX - side * 1.2, y: baseY + 0.4)
            )
            // Upper forearm edge sloping gently under the chin/chest fluff
            cushion.addQuadCurve(
                to: CGPoint(x: outerX + side * 4.5, y: baseY - 2.6),
                control: CGPoint(x: midX + side * 2.0, y: baseY - 3.6)
            )
            cushion.closeSubpath()

            // Crisp outer outline for Classic Black Cat
            if isDarkRim {
                blackOutlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(blackOutlineWidth * 2.0)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.addPath(cushion)
                ctx.strokePath()
            }

            // Coat-accurate forearm pillow fill
            ctx.saveGState()
            ctx.addPath(cushion)
            ctx.clip()

            let gradStart = CGPoint(x: outerX + side * 6.0, y: baseY - 2.0)
            let gradEnd = CGPoint(x: innerX, y: baseY + 6.0)
            let cBounds = cushion.boundingBox.insetBy(dx: -4, dy: -4)

            if isTagore, let tGrad = ragdollTagoreLimbGradient {
                ctx.drawLinearGradient(tGrad, start: gradStart, end: gradEnd, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            } else if isOrange, let oGrad = orangeWhiteStretchGradient {
                ctx.drawLinearGradient(oGrad, start: gradStart, end: gradEnd, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            } else if isGougou {
                RGBA.hex(0xFAFBFD).setFill(in: ctx)
                ctx.fill(cBounds)
            } else {
                fillSleepCoatRegion(in: ctx, coat: coat, bounds: cBounds, start: gradStart, end: gradEnd, isLimb: true)
            }

            // Feathered pale/white mitten wrist tip near center chest on mitted coats
            if sleepCoatHasWhiteMittens(coat) && !isYige && !isGougou && !isDevon {
                let mitCol = pawRGBA(coat)
                if let mGrad = CGGradient(
                    colorsSpace: sharedRGBSpace,
                    colors: [mitCol.withAlpha(0.95).cgColor, mitCol.withAlpha(0.0).cgColor] as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.drawLinearGradient(
                        mGrad,
                        start: CGPoint(x: innerX - side * 1.0, y: baseY + 3.0),
                        end: CGPoint(x: midX + side * 3.0, y: baseY + 2.0),
                        options: [.drawsBeforeStartLocation]
                    )
                }
            }

            // Tabby wrist rings wrapping across outer forearm elbow
            if let stripeCol = poseStripeColor(coat) {
                stripeCol.setStroke(in: ctx)
                ctx.setLineWidth(2.6)
                ctx.setLineCap(.round)
                for frac: CGFloat in [0.22, 0.46] {
                    let rx = outerX + (innerX - outerX) * frac
                    ctx.move(to: CGPoint(x: rx + side * 2.2, y: baseY - 3.2))
                    ctx.addQuadCurve(
                        to: CGPoint(x: rx - side * 1.4, y: baseY + 7.2),
                        control: CGPoint(x: rx + side * 3.8, y: baseY + 2.2)
                    )
                }
                ctx.strokePath()
            }

            // Subtle underside contact AO shading for plush 3D pillow weight
            if isYige {
                if let yAo = CGGradient(
                    colorsSpace: sharedRGBSpace,
                    colors: [RGBA.hex(0xCED8E6, 0.56).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.drawLinearGradient(
                        yAo,
                        start: CGPoint(x: midX, y: baseY + 9.2),
                        end: CGPoint(x: midX, y: baseY + 1.0),
                        options: [.drawsBeforeStartLocation]
                    )
                }
            } else if !isDarkRim {
                RGBA(0.10, 0.08, 0.10, 0.14).setFill(in: ctx)
                ctx.fill(CGRect(x: cBounds.minX, y: baseY + 5.2, width: cBounds.width, height: 5.5))
            }

            ctx.restoreGState()

            // Soft open-top rim stroke (highlights the outer elbow, flat bottom, and inward tucked knuckle)
            if !isDarkRim {
                let rimPath = CGMutablePath()
                rimPath.move(to: CGPoint(x: outerX + side * 6.0, y: baseY - 0.6))
                rimPath.addCurve(
                    to: CGPoint(x: outerX - side * 2.0, y: baseY + 8.2),
                    control1: CGPoint(x: outerX + side * 9.8, y: baseY + 2.0),
                    control2: CGPoint(x: outerX + side * 6.8, y: baseY + 8.6)
                )
                rimPath.addCurve(
                    to: CGPoint(x: innerX, y: baseY + 6.8),
                    control1: CGPoint(x: midX + side * 2.5, y: baseY + 8.8),
                    control2: CGPoint(x: innerX + side * 6.5, y: baseY + 8.4)
                )
                rimPath.addCurve(
                    to: CGPoint(x: innerX + side * 3.6, y: baseY - 0.6),
                    control1: CGPoint(x: innerX - side * 2.4, y: baseY + 4.4),
                    control2: CGPoint(x: innerX - side * 1.2, y: baseY + 0.4)
                )
                let loafRim = poseOuterRimRGBA(coat)
                loafRim.withAlpha(min(0.95, loafRim.a + 0.14)).setStroke(in: ctx)
                ctx.setLineWidth(1.26)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.addPath(rimPath)
                ctx.strokePath()
            }

            // Soft curved inward fold crease arcs (`creaseRGBA`) defining the folded wrist tuck!
            creaseRGBA(coat).withAlpha(isDarkRim ? 0.82 : 0.74).setStroke(in: ctx)
            ctx.setLineWidth(1.28)
            ctx.setLineCap(.round)
            // Outer-to-inner forearm tuck arc
            ctx.move(to: CGPoint(x: midX + side * 3.2, y: baseY + 0.8))
            ctx.addQuadCurve(
                to: CGPoint(x: innerX + side * 5.2, y: baseY + 6.8),
                control: CGPoint(x: midX - side * 2.2, y: baseY + 3.6)
            )
            // Delicate inner tucked toe-crease tick
            ctx.move(to: CGPoint(x: innerX + side * 2.6, y: baseY + 3.2))
            ctx.addQuadCurve(
                to: CGPoint(x: innerX + side * 0.4, y: baseY + 5.8),
                control: CGPoint(x: innerX + side * 0.6, y: baseY + 4.2)
            )
            ctx.strokePath()
        }

        // 3. Subtle fluffy chest-fur overlap bridging chin/chest down over the top inner edges of both tucked wrists
        let chinGuardY = max(baseY - 4.8, headCenter.y + 19.5)
        let chestFill: RGBA = isDarkRim ? catBlackRGBA : (poseCoatBellyRGBA(coat) ?? bodyRGBA(coat))
        let ruffW: CGFloat = (isYige || isTagore) ? (22.0 * wScale) : (16.0 * wScale)
        let ruffH: CGFloat = (isYige || isTagore) ? 6.8 : 4.8

        let ruff = CGMutablePath()
        ruff.move(to: CGPoint(x: seatX - ruffW, y: chinGuardY - 1.5))
        ruff.addQuadCurve(
            to: CGPoint(x: seatX - ruffW * 0.44, y: chinGuardY + ruffH * 0.72),
            control: CGPoint(x: seatX - ruffW * 0.82, y: chinGuardY + ruffH * 0.65)
        )
        ruff.addQuadCurve(
            to: CGPoint(x: seatX, y: chinGuardY + ruffH),
            control: CGPoint(x: seatX - ruffW * 0.18, y: chinGuardY + ruffH * 1.12)
        )
        ruff.addQuadCurve(
            to: CGPoint(x: seatX + ruffW * 0.44, y: chinGuardY + ruffH * 0.72),
            control: CGPoint(x: seatX + ruffW * 0.18, y: chinGuardY + ruffH * 1.12)
        )
        ruff.addQuadCurve(
            to: CGPoint(x: seatX + ruffW, y: chinGuardY - 1.5),
            control: CGPoint(x: seatX + ruffW * 0.82, y: chinGuardY + ruffH * 0.65)
        )
        ruff.closeSubpath()

        chestFill.withAlpha(0.96).setFill(in: ctx)
        ctx.addPath(ruff)
        ctx.fillPath()

        // Delicate chest-fur scallop line so the chest overlaps the tucked arms naturally
        creaseRGBA(coat).withAlpha(isDarkRim ? 0.48 : 0.36).setStroke(in: ctx)
        ctx.setLineWidth(0.95)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: seatX - ruffW * 0.52, y: chinGuardY + ruffH * 0.56))
        ctx.addQuadCurve(
            to: CGPoint(x: seatX, y: chinGuardY + ruffH * 0.96),
            control: CGPoint(x: seatX - ruffW * 0.22, y: chinGuardY + ruffH * 1.02)
        )
        ctx.addQuadCurve(
            to: CGPoint(x: seatX + ruffW * 0.52, y: chinGuardY + ruffH * 0.56),
            control: CGPoint(x: seatX + ruffW * 0.22, y: chinGuardY + ruffH * 1.02)
        )
        ctx.strokePath()

        ctx.restoreGState()
    }

    // MARK: - #2 小爪捂脸睡 (`.pawOverFace`)

    /// Sleeping Pose #2 overlay (`.pawOverFace` — 小爪捂脸睡):
    /// Both normal desk/mouse paws are hidden by `core-scaffold` (ZERO 3rd paw!).
    /// Draws: (1) a cozy supporting opposite front paw folded under the lower chin/chest,
    /// and (2) an anatomically natural raised shoulder -> outer bent elbow -> curved plush forearm
    /// & FURRY DORSAL/OUTER PAW draped gently across the tilted brow, closed eye, and nose bridge
    /// (palm faces INWARD toward the face — NEVER an outward-facing 3-bean palm stamp!).
    static func drawFaceHugSleepingPaw(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        headCenter: CGPoint,
        coat: CatCoatTheme,
        blend: CGFloat,
        mirrorOutward: Bool = false
    ) {
        let b = max(0, min(1, blend))
        let bs = b * b * (3.0 - 2.0 * b)
        guard bs > 0.01 else { return }

        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)
        let isDevon = (coat == .devonRex)
        let isTagore = (coat == .ragdollTagore)
        let armScale: CGFloat = sleepGirthSpec(coat).limbScale

        ctx.saveGState()
        ctx.setAlpha(bs)
        if mirrorOutward {
            ctx.translateBy(x: seatX, y: 0)
            ctx.scaleBy(x: -1.0, y: 1.0)
            ctx.translateBy(x: -seatX, y: 0)
        }

        // 1. Supporting opposite front paw folded cozily under lower chin/chest (`(seatX - 18, seatY + 7)`)
        let supCenter = CGPoint(x: seatX - 18.0, y: seatY + 7.0)
        RGBA(0.05, 0.05, 0.08, 0.18).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: supCenter.x - 18.0, y: supCenter.y + 2.5, width: 36.0, height: 8.2))

        let supStart = CGPoint(x: seatX - 31.0, y: seatY + 2.5)
        let supCtrl = CGPoint(x: seatX - 22.0, y: seatY + 9.2)
        let supEnd = CGPoint(x: seatX - 6.5, y: seatY + 7.8)
        let supPath = makeSleepTaperedLimbPath(
            p0: supStart, p1: supCtrl, p2: supEnd,
            w0: 13.8 * armScale, wMid: 13.0 * armScale, w1: 10.6 * armScale
        )
        let supRim = makeSleepTaperedLimbRimPath(
            p0: supStart, p1: supCtrl, p2: supEnd,
            w0: 13.8 * armScale, wMid: 13.0 * armScale, w1: 10.6 * armScale,
            startIdx: 2
        )
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.addPath(supRim)
            ctx.strokePath()
        }
        ctx.saveGState()
        ctx.addPath(supPath)
        ctx.clip()
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: supPath.boundingBox.insetBy(dx: -4, dy: -4),
            start: supStart,
            end: supEnd,
            isLimb: true
        )
        if sleepCoatHasWhiteMittens(coat) && !isYige && coat != .blueWhiteGougou && !isDevon {
            let mit = pawRGBA(coat)
            if let mGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [mit.withAlpha(0.95).cgColor, mit.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(mGrad, start: supEnd, end: supCtrl, options: [.drawsBeforeStartLocation])
            }
        }
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.4)
            ctx.setLineCap(.round)
            for rt: CGFloat in [0.28, 0.52] {
                let p = quadPoint(supStart, supCtrl, supEnd, t: rt)
                let t = quadTangent(supStart, supCtrl, supEnd, t: rt)
                let len = max(0.001, hypot(t.x, t.y))
                let nx = -t.y / len * 8.0, ny = t.x / len * 8.0
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
            }
            ctx.strokePath()
        }
        ctx.restoreGState()
        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.08)
            ctx.setLineCap(.round)
            ctx.addPath(supRim)
            ctx.strokePath()
        }
        creaseRGBA(coat).withAlpha(0.55).setStroke(in: ctx)
        ctx.setLineWidth(1.0)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: supCenter.x + 2.5, y: supCenter.y - 1.5))
        ctx.addQuadCurve(
            to: CGPoint(x: supCenter.x + 7.2, y: supCenter.y + 3.0),
            control: CGPoint(x: supCenter.x + 6.5, y: supCenter.y + 0.2)
        )
        ctx.strokePath()

        // 2. Anatomically natural raised shoulder -> outer bent elbow -> curved plush forearm & dorsal paw
        let shoulder = CGPoint(x: seatX + 24.0, y: seatY + 3.0)
        let elbow = CGPoint(
            x: headCenter.x + 30.0,
            y: headCenter.y + 18.0 + (1.0 - bs) * 14.0
        )
        let wrist = CGPoint(
            x: headCenter.x + 8.5 + (1.0 - bs) * 12.0,
            y: headCenter.y + 4.8 + (1.0 - bs) * 14.0
        )
        let pawTip = CGPoint(
            x: headCenter.x - 8.0 + (1.0 - bs) * 18.0,
            y: headCenter.y + 1.0 + (1.0 - bs) * 15.0
        )
        let pawCenter = CGPoint(
            x: (wrist.x + pawTip.x) * 0.5 - 1.5,
            y: (wrist.y + pawTip.y) * 0.5 - 0.6
        )

        // 2a. Soft warm cast shadow onto cheek, closed eye & nose bridge
        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        RGBA(0.11, 0.06, 0.08, isDarkRim ? 0.14 : 0.20).setStroke(in: ctx)
        ctx.setLineWidth(15.2 * armScale)
        ctx.move(to: CGPoint(x: elbow.x - 1.5, y: elbow.y + 2.5))
        ctx.addQuadCurve(
            to: CGPoint(x: pawTip.x - 1.0, y: pawTip.y + 4.2),
            control: CGPoint(x: wrist.x + 4.0, y: wrist.y + 4.0)
        )
        ctx.strokePath()
        ctx.restoreGState()

        // 2b. Unified sculpted bent-arm ribbon: shoulder -> rounded outer bent elbow -> plush forearm to wrist
        let armPath = makeSleepTaperedLimbPath(
            p0: shoulder,
            p1: CGPoint(x: elbow.x + 9.0, y: elbow.y + 4.0),
            p2: wrist,
            w0: 16.5 * armScale,
            wMid: 15.6 * armScale,
            w1: 13.4 * armScale
        )
        let armRim = makeSleepTaperedLimbRimPath(
            p0: shoulder,
            p1: CGPoint(x: elbow.x + 9.0, y: elbow.y + 4.0),
            p2: wrist,
            w0: 16.5 * armScale,
            wMid: 15.6 * armScale,
            w1: 13.4 * armScale,
            startIdx: 2
        )

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.addPath(armRim)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(armPath)
        ctx.clip()

        let aBounds = armPath.boundingBox.insetBy(dx: -5, dy: -5)
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: aBounds,
            start: shoulder,
            end: wrist,
            isLimb: true
        )

        // Tabby forearm rings wrapping naturally around the raised bent arm
        if let stripeCol = poseStripeColor(coat) {
            let elbowCtrl = CGPoint(x: elbow.x + 9.0, y: elbow.y + 4.0)
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.9)
            ctx.setLineCap(.round)
            for rt: CGFloat in [0.34, 0.56, 0.76] {
                let p = quadPoint(shoulder, elbowCtrl, wrist, t: rt)
                let t = quadTangent(shoulder, elbowCtrl, wrist, t: rt)
                let len = max(0.001, hypot(t.x, t.y))
                let nx = -t.y / len * (9.5 * armScale), ny = t.x / len * (9.5 * armScale)
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
            }
            ctx.strokePath()
        }

        // Soft cool-silver underside AO on Yige's bent forearm so it pops cleanly over white cheek
        if isYige {
            if let yAo = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [RGBA.hex(0xD0DBE8, 0.58).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(
                    yAo,
                    start: CGPoint(x: elbow.x - 4.0, y: elbow.y + 10.0),
                    end: CGPoint(x: elbow.x + 6.0, y: elbow.y - 8.0),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }

        // Soft open-shoulder fur blend into chest so ZERO blunt sleeve seam appears at the root!
        if !isDarkRim {
            let chestCol = (isTagore ? RGBA.hex(0xEFE8DE) : (poseCoatBellyRGBA(coat) ?? bodyRGBA(coat)))
            if let shFade = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [chestCol.withAlpha(0.84).cgColor, chestCol.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                let fadeEnd = quadPoint(shoulder, CGPoint(x: elbow.x + 9.0, y: elbow.y + 4.0), wrist, t: 0.28)
                ctx.drawLinearGradient(shFade, start: shoulder, end: fadeEnd, options: [.drawsBeforeStartLocation])
            }
        }

        ctx.restoreGState()

        // Outer arm contour rim
        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.14)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.addPath(armRim)
            ctx.strokePath()
        }

        // Soft inner-elbow bend crease arc where forearm folds up toward the brow
        creaseRGBA(coat).withAlpha(isDarkRim ? 0.72 : 0.56).setStroke(in: ctx)
        ctx.setLineWidth(1.05)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: elbow.x - 4.5, y: elbow.y - 2.0))
        ctx.addQuadCurve(
            to: CGPoint(x: elbow.x - 2.0, y: elbow.y + 6.5),
            control: CGPoint(x: elbow.x + 1.0, y: elbow.y + 2.0)
        )
        ctx.strokePath()

        // 2c. Furry dorsal/outer paw silhouette draped gently across brow, closed eye & nose bridge
        //     (Palm faces INWARD toward the face — NEVER a 3-bean palm stamp!)
        drawSleepDorsalPaw(
            in: ctx,
            at: pawCenter,
            angle: 0.22,
            rx: 12.2 * armScale,
            ry: 8.6 * armScale,
            coat: coat,
            showInnerPadSliver: true,
            flattenBottom: false
        )

        ctx.restoreGState()
    }

    // MARK: - #3 团成毛球睡 (`.curledBall`)

    /// Sleeping Pose #3 (`.curledBall` — 团成毛球睡):
    /// Asymmetric spiral croissant/donut C1 Bezier body (NOT an ellipse!), higher arched dorsal spine,
    /// rounded haunch, concave sleeping pocket, internal spiral crease shading, longhair cloud billows
    /// on Yige/Tagore, deeply nestled sleeping head with shoulder-fur overlap (no sticker seam!),
    /// cute peeking tucked paw tip, and thick lush tapering front-wrapped tail!
    static func drawCurledBallSleepBuddy(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        blend: CGFloat,
        isFlipped: Bool = false
    ) {
        _ = seatY
        _ = isFlipped
        let b = max(0, min(1, blend))
        let fadeAlpha: CGFloat = b < 0.25 ? {
            let u = max(0, (b - 0.02) / 0.23)
            return u * u * (3.0 - 2.0 * u)
        }() : 1.0
        guard fadeAlpha > 0.01 else { return }

        let bs = b * b * (3.0 - 2.0 * b)
        let sleepStill = physics.sleepiness >= 0.98
        let breathS: CGFloat = sleepStill ? 1.0 : (1.0 + sin(physics.time * 1.45) * 0.011)
        let isDarkRim = (coat == .classicBlack)
        let isDevon = (coat == .devonRex)
        let isGougou = (coat == .blueWhiteGougou)
        let isYige = (coat == .chinchillaYige)
        let isTagore = (coat == .ragdollTagore)

        let girth = sleepGirthSpec(coat)
        let isDuo = (physics.duoRole != .solo)
        let mirrorOutward = (physics.duoRole == .right)
        let center = CGPoint(x: seatX - (isDuo ? 6.0 : 0.0), y: 204.0)
        let rx: CGFloat = 52.5 * girth.bodyScale * breathS
        let ry: CGFloat = 34.4 * girth.bodyScale * breathS

        ctx.saveGState()
        ctx.setAlpha(fadeAlpha)
        if mirrorOutward {
            ctx.translateBy(x: seatX, y: 0)
            ctx.scaleBy(x: -1.0, y: 1.0)
            ctx.translateBy(x: -seatX, y: 0)
        }
        let pop = 0.93 + 0.07 * bs
        ctx.translateBy(x: center.x, y: center.y)
        ctx.scaleBy(x: pop, y: pop)
        ctx.translateBy(x: -center.x, y: -center.y)

        // 1. Soft cozy grounding shadow beneath asymmetric croissant ball
        RGBA(0.05, 0.05, 0.07, 0.17).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(
            x: center.x - rx * 0.98,
            y: center.y + ry * 0.62,
            width: rx * 2.02,
            height: 16.5
        ))

        // 2. Asymmetric Spiral Croissant / Donut C1 Bezier Body:
        //    - Higher arched dorsal spine along top-right
        //    - Full plush rounded haunch on the right
        //    - Warm flat-settled desk flank along bottom
        //    - Tucked concave sleeping pocket on lower-left cradling the head!
        let cx = center.x
        let cy = center.y
        let bodyPath = CGMutablePath()
        // Start at top-right dorsal spine peak
        bodyPath.move(to: CGPoint(x: cx + rx * 0.14, y: cy - ry * 1.07))
        // Arched spine sweeping down into full rounded right haunch/rump
        bodyPath.addCurve(
            to: CGPoint(x: cx + rx * 1.03, y: cy + ry * 0.04),
            control1: CGPoint(x: cx + rx * 0.72, y: cy - ry * 1.06),
            control2: CGPoint(x: cx + rx * 1.08, y: cy - ry * 0.56)
        )
        // Full plush right haunch rounding down into grounded lower flank
        bodyPath.addCurve(
            to: CGPoint(x: cx + rx * 0.12, y: cy + ry * 0.96),
            control1: CGPoint(x: cx + rx * 0.98, y: cy + ry * 0.68),
            control2: CGPoint(x: cx + rx * 0.64, y: cy + ry * 0.98)
        )
        // Lower belly sweeping left toward tucked lower-left sleeping pocket
        bodyPath.addCurve(
            to: CGPoint(x: cx - rx * 0.92, y: cy + ry * 0.34),
            control1: CGPoint(x: cx - rx * 0.40, y: cy + ry * 0.94),
            control2: CGPoint(x: cx - rx * 0.86, y: cy + ry * 0.76)
        )
        // Subtle concave sleeping pocket along left side cradling the forehead & cheek
        bodyPath.addCurve(
            to: CGPoint(x: cx - rx * 0.66, y: cy - ry * 0.62),
            control1: CGPoint(x: cx - rx * 0.98, y: cy - ry * 0.04),
            control2: CGPoint(x: cx - rx * 0.84, y: cy - ry * 0.38)
        )
        // Rounded shoulder crest climbing back up to the arched dorsal spine peak
        bodyPath.addCurve(
            to: CGPoint(x: cx + rx * 0.14, y: cy - ry * 1.07),
            control1: CGPoint(x: cx - rx * 0.46, y: cy - ry * 0.92),
            control2: CGPoint(x: cx - rx * 0.22, y: cy - ry * 1.07)
        )
        bodyPath.closeSubpath()

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineJoin(.round)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(bodyPath)
        ctx.clip()

        let bBounds = CGRect(x: cx - rx * 1.15, y: cy - ry * 1.15, width: rx * 2.3, height: ry * 2.3)
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: bBounds,
            start: CGPoint(x: cx + rx * 0.12, y: cy - ry * 1.05),
            end: CGPoint(x: cx - rx * 0.20, y: cy + ry * 0.95),
            isLimb: false
        )

        if isGougou {
            // Organic curved charcoal-slate dorsal saddle hugging arched top-right spine & haunch
            let gSaddle = CGMutablePath()
            gSaddle.move(to: CGPoint(x: cx - rx * 0.72, y: cy - ry * 1.15))
            gSaddle.addLine(to: CGPoint(x: cx + rx * 1.15, y: cy - ry * 1.15))
            gSaddle.addLine(to: CGPoint(x: cx + rx * 1.15, y: cy + ry * 0.46))
            gSaddle.addQuadCurve(
                to: CGPoint(x: cx + rx * 0.12, y: cy + ry * 0.16),
                control: CGPoint(x: cx + rx * 0.66, y: cy + ry * 0.44)
            )
            gSaddle.addQuadCurve(
                to: CGPoint(x: cx - rx * 0.72, y: cy - ry * 0.18),
                control: CGPoint(x: cx - rx * 0.30, y: cy - ry * 0.02)
            )
            gSaddle.closeSubpath()
            RGBA.hex(0x424750, 0.96).setFill(in: ctx)
            ctx.addPath(gSaddle)
            ctx.fillPath()
        } else if isDevon {
            RGBA.hex(0x4E3624, 0.90).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: cx - 6.0, y: cy - ry * 0.96, width: rx * 1.04, height: ry * 1.14))
            RGBA.hex(0xCFC3B6, 0.46).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.setLineCap(.round)
            for dy: CGFloat in [-8.0, 6.0] {
                ctx.move(to: CGPoint(x: cx - 18.0, y: cy + dy))
                ctx.addCurve(
                    to: CGPoint(x: cx + 30.0, y: cy + dy - 2.0),
                    control1: CGPoint(x: cx - 4.0, y: cy + dy - 4.0),
                    control2: CGPoint(x: cx + 12.0, y: cy + dy + 3.5)
                )
            }
            ctx.strokePath()
        } else if isTagore {
            // Warm seal-brown shaded upper spine & right haunch fading into creamy inner pocket
            if let tShade = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [
                    RGBA.hex(0x5A4335, 0.72).cgColor,
                    RGBA.hex(0x8C735F, 0.34).cgColor,
                    RGBA.hex(0xF6F1EA, 0.0).cgColor
                ] as CFArray,
                locations: [0.0, 0.48, 1.0]
            ) {
                ctx.drawRadialGradient(
                    tShade,
                    startCenter: CGPoint(x: cx + rx * 0.46, y: cy - ry * 0.36),
                    startRadius: 4.0,
                    endCenter: CGPoint(x: cx + rx * 0.25, y: cy - ry * 0.15),
                    endRadius: rx * 0.95,
                    options: [.drawsBeforeStartLocation]
                )
            }
        } else if let bellyCol = poseCoatBellyRGBA(coat) {
            bellyCol.withAlpha(0.76).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: cx - rx * 0.74, y: cy - ry * 0.10, width: rx * 1.24, height: ry * 0.96))
        }

        // Flowing curved tabby stripes radiating naturally from the arched dorsal spine toward the spiral center
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(4.1)
            ctx.setLineCap(.round)
            for ang: CGFloat in [-1.05, -0.60, -0.14, 0.32, 0.78] {
                let p0 = CGPoint(x: cx + cos(ang - .pi * 0.46) * rx * 0.98, y: cy + sin(ang - .pi * 0.46) * ry * 1.02)
                let p1 = CGPoint(x: cx + cos(ang - .pi * 0.46) * rx * 0.42, y: cy + sin(ang - .pi * 0.46) * ry * 0.38)
                ctx.move(to: p0)
                ctx.addQuadCurve(
                    to: p1,
                    control: CGPoint(x: (p0.x + p1.x) * 0.5 + 5.0, y: (p0.y + p1.y) * 0.5 - 2.0)
                )
            }
            ctx.strokePath()
        }

        // Subtle internal spiral crease shading separating the arched shoulder/spine from the tucked lower thigh!
        let spiralShadeCol: RGBA = isYige
            ? RGBA.hex(0xC6D2E2, 0.46)
            : (isDarkRim ? RGBA(0.03, 0.03, 0.04, 0.55) : RGBA(0.16, 0.12, 0.10, 0.13))
        spiralShadeCol.setStroke(in: ctx)
        ctx.setLineWidth(5.5)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: cx + rx * 0.46, y: cy + ry * 0.44))
        ctx.addCurve(
            to: CGPoint(x: cx - rx * 0.12, y: cy - ry * 0.24),
            control1: CGPoint(x: cx + rx * 0.40, y: cy - ry * 0.10),
            control2: CGPoint(x: cx + rx * 0.14, y: cy - ry * 0.30)
        )
        ctx.strokePath()

        creaseRGBA(coat).withAlpha(isDarkRim ? 0.54 : 0.48).setStroke(in: ctx)
        ctx.setLineWidth(1.25)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: cx + rx * 0.44, y: cy + ry * 0.40))
        ctx.addCurve(
            to: CGPoint(x: cx - rx * 0.08, y: cy - ry * 0.22),
            control1: CGPoint(x: cx + rx * 0.38, y: cy - ry * 0.08),
            control2: CGPoint(x: cx + rx * 0.14, y: cy - ry * 0.28)
        )
        ctx.strokePath()

        // Pure-white Yige lower-rim & dorsal ambient volume shading so Yige reads richly on dark & light bgs
        if isYige {
            if let yAo = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [RGBA.hex(0xD2DCE9, 0.52).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(
                    yAo,
                    start: CGPoint(x: cx, y: cy + ry * 0.98),
                    end: CGPoint(x: cx, y: cy + ry * 0.12),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }

        // Soft warm dorsal highlight along upper-right arched spine
        RGBA(1.0, 1.0, 1.0, isDarkRim ? 0.07 : 0.18).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: cx - rx * 0.26, y: cy - ry * 0.96, width: rx * 0.88, height: ry * 0.44))

        ctx.restoreGState()

        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.18)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        // 2b. Soft rounded cloud fur billows along upper-back & haunch rim for longhair Yige & Tagore!
        if isYige || isTagore {
            let cloudSpecs: [(x: CGFloat, y: CGFloat, crx: CGFloat, cry: CGFloat, a0: CGFloat, a1: CGFloat)] = [
                (cx - rx * 0.34, cy - ry * 0.84, 14.5, 6.2, .pi * 1.06, .pi * 1.88),
                (cx + rx * 0.10, cy - ry * 0.98, 17.0, 6.8, .pi * 1.08, .pi * 1.92),
                (cx + rx * 0.56, cy - ry * 0.78, 15.5, 6.6, .pi * 1.24, .pi * 2.12),
                (cx + rx * 0.88, cy - ry * 0.26, 11.5, 11.0, .pi * 1.56, .pi * 2.38),
                (cx + rx * 0.84, cy + ry * 0.30, 11.5, 10.2, .pi * 1.76, .pi * 2.52)
            ]
            for (idx, cl) in cloudSpecs.enumerated() {
                let tagFill: RGBA? = isTagore
                    ? (idx == 0 ? RGBA.hex(0x9C8370, 0.96) : RGBA.hex(0x634B3C, 0.96))
                    : nil
                drawSleepLonghairCloud(
                    in: ctx,
                    cx: cl.x, cy: cl.y,
                    rx: cl.crx, ry: cl.cry,
                    arcStart: cl.a0, arcEnd: cl.a1,
                    coat: coat,
                    fillOverride: tagFill
                )
            }
        }

        // 3. Tucked full-detail 15-coat 2.5D sleeping head nestled deeply inside the lower-left pocket!
        let headPos = CGPoint(x: cx - rx * 0.35, y: cy + 4.5)
        drawBespokePoseHead(
            in: ctx,
            center: headPos,
            angle: 0.25,
            scale: 0.70,
            yawRad: -0.06,
            pitchRad: 0.08,
            earFold: 0.60,
            expression: .peacefulSleep(showTinyBlep: false),
            physics: physics,
            coat: coat,
            eyeTheme: eyeTheme
        )

        // 3b. Soft curved shoulder-fur overlap gently cradling the upper-back crown of the head
        //     (eliminates any "cut-out head sticker" seam!)
        let furOverlap = CGMutablePath()
        furOverlap.move(to: CGPoint(x: headPos.x + 8.0, y: headPos.y - 23.0))
        furOverlap.addCurve(
            to: CGPoint(x: headPos.x + 28.0, y: headPos.y - 3.0),
            control1: CGPoint(x: headPos.x + 20.0, y: headPos.y - 22.0),
            control2: CGPoint(x: headPos.x + 28.5, y: headPos.y - 13.0)
        )
        furOverlap.addQuadCurve(
            to: CGPoint(x: headPos.x + 36.0, y: headPos.y - 11.0),
            control: CGPoint(x: headPos.x + 34.5, y: headPos.y - 4.0)
        )
        furOverlap.addCurve(
            to: CGPoint(x: headPos.x + 8.0, y: headPos.y - 23.0),
            control1: CGPoint(x: headPos.x + 31.0, y: headPos.y - 24.5),
            control2: CGPoint(x: headPos.x + 18.0, y: headPos.y - 28.0)
        )
        furOverlap.closeSubpath()

        let shoulderFurCol: RGBA = isDarkRim ? catBlackRGBA : (isGougou ? RGBA.hex(0x424750) : (isTagore ? RGBA.hex(0xCFC3B4) : poseCoatBaseFillRGBA(coat)))
        shoulderFurCol.withAlpha(0.95).setFill(in: ctx)
        ctx.addPath(furOverlap)
        ctx.fillPath()
        creaseRGBA(coat).withAlpha(isDarkRim ? 0.55 : 0.40).setStroke(in: ctx)
        ctx.setLineWidth(1.0)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: headPos.x + 11.0, y: headPos.y - 21.8))
        ctx.addQuadCurve(
            to: CGPoint(x: headPos.x + 27.5, y: headPos.y - 4.5),
            control: CGPoint(x: headPos.x + 23.0, y: headPos.y - 17.0)
        )
        ctx.strokePath()

        // 4. Tiny cute tucked front paw tip peeking right beside the lower cheek!
        drawSleepDorsalPaw(
            in: ctx,
            at: CGPoint(x: headPos.x - 16.0, y: headPos.y + 16.0),
            angle: 0.42,
            rx: 8.8,
            ry: 6.4,
            coat: coat,
            showInnerPadSliver: true,
            flattenBottom: true
        )

        // 5. Thick, lush, tapering tail (`width: 14.5`, cloud plume on Yige/Tagore) wrapping smoothly
        //    around the front rim to rest cleanly beside the lower-left cheek (well clear of pink nose & `ω` mouth!)
        drawPoseCurvedTail(
            in: ctx,
            root: CGPoint(x: cx + rx * 0.78, y: cy + 6.0),
            c1: CGPoint(x: cx + rx * 0.72, y: cy + ry * 1.12),
            c2: CGPoint(x: cx - rx * 0.24, y: cy + ry * 1.15),
            tip: CGPoint(x: cx - rx * 0.68, y: cy + ry * 0.48),
            width: girth.tailWidth * 1.14,
            coat: coat
        )

        ctx.restoreGState()
    }

    // MARK: - #4 四仰八叉露肚皮睡 (`.bellyUpSprawl`)

    /// Jointed bent-elbow "surrender" front arm for `四仰八叉` ("投降式弯肘翻腕前手"):
    /// open-shoulder feathered rim (`makeStretchForearmRimPath` + soft shoulder blend — ZERO cutoff seam!)
    /// + upturned 3-bean mitten paw!
    private static func drawSleepSprawlFrontArm(
        in ctx: CGContext,
        shoulder: CGPoint,
        elbow: CGPoint,
        wrist: CGPoint,
        pawAngle: CGFloat,
        armWidth: CGFloat,
        coat: CatCoatTheme
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)
        let armPath = makeStretchForearmPath(
            shoulder: shoulder,
            control: elbow,
            wrist: wrist,
            startW: armWidth * 1.14,
            endW: armWidth * 0.86
        )
        let armRimPath = makeStretchForearmRimPath(
            shoulder: shoulder,
            control: elbow,
            wrist: wrist,
            startW: armWidth * 1.14,
            endW: armWidth * 0.86
        )

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
        } else {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(2.0)
        }
        ctx.addPath(armRimPath)
        ctx.strokePath()

        ctx.saveGState()
        ctx.addPath(armPath)
        ctx.clip()

        let b = armPath.boundingBox.insetBy(dx: -4, dy: -4)
        fillSleepCoatRegion(in: ctx, coat: coat, bounds: b, start: shoulder, end: wrist, isLimb: true)

        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.9)
            for rt: CGFloat in [0.30, 0.56] {
                let p = quadPoint(shoulder, elbow, wrist, t: rt)
                let tan = quadTangent(shoulder, elbow, wrist, t: rt)
                let len = max(0.001, hypot(tan.x, tan.y))
                let nx = -tan.y / len * (armWidth * 0.64)
                let ny = tan.x / len * (armWidth * 0.64)
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
            }
            ctx.strokePath()
        }

        if isYige {
            if let yAo = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [RGBA.hex(0xD2DCE8, 0.44).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(
                    yAo,
                    start: CGPoint(x: elbow.x, y: elbow.y + 8.0),
                    end: CGPoint(x: elbow.x, y: elbow.y - 8.0),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }

        // Soft feathered shoulder blend into torso/belly so ZERO straight sleeve cutoff shows!
        if !isDarkRim {
            let blendCol = poseCoatBellyRGBA(coat) ?? bodyRGBA(coat)
            if let shGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [blendCol.withAlpha(0.88).cgColor, blendCol.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                let fadeEnd = quadPoint(shoulder, elbow, wrist, t: 0.30)
                ctx.drawLinearGradient(shGrad, start: shoulder, end: fadeEnd, options: [.drawsBeforeStartLocation])
            }
        }
        ctx.restoreGState()

        // Floppy upturned 3-bean mitten paw!
        drawPoseMittenPaw(in: ctx, at: wrist, angle: pawAngle, scale: 0.96, coat: coat)
        ctx.restoreGState()
    }

    /// Chubby plush drumstick thigh + visible bent shin/calf + upturned 4-bean bunny hind foot
    /// for bottom wide-V splayed hind legs in `四仰八叉`!
    private static func drawSleepSprawlDrumstickHindLeg(
        in ctx: CGContext,
        thighCenter: CGPoint,
        thighAngle: CGFloat,
        thighRx: CGFloat,
        thighRy: CGFloat,
        shinCtrl: CGPoint,
        footPos: CGPoint,
        footAngle: CGFloat,
        footScale: CGFloat,
        coat: CatCoatTheme,
        openArcStart: CGFloat,
        openArcEnd: CGFloat
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)

        // 1. Connecting plush bent shin/calf shaft from thigh into bunny hind foot
        let shinW: CGFloat = thighRy * 1.12
        let shinPath = makeSleepTaperedLimbPath(
            p0: thighCenter,
            p1: shinCtrl,
            p2: footPos,
            w0: shinW,
            wMid: shinW * 0.92,
            w1: shinW * 0.74
        )
        let shinRim = makeSleepTaperedLimbRimPath(
            p0: thighCenter,
            p1: shinCtrl,
            p2: footPos,
            w0: shinW,
            wMid: shinW * 0.92,
            w1: shinW * 0.74,
            startIdx: 2
        )

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
        } else {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.9)
        }
        ctx.addPath(shinRim)
        ctx.strokePath()

        ctx.saveGState()
        ctx.addPath(shinPath)
        ctx.clip()
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: shinPath.boundingBox.insetBy(dx: -4, dy: -4),
            start: thighCenter,
            end: footPos,
            isLimb: true
        )
        ctx.restoreGState()
        ctx.restoreGState()

        // 2. Plush rounded drumstick thigh haunch (open inner hip arc so it melts seamlessly out of pelvis!)
        ctx.saveGState()
        ctx.translateBy(x: thighCenter.x, y: thighCenter.y)
        ctx.rotate(by: thighAngle)
        let thighRect = CGRect(x: -thighRx, y: -thighRy, width: thighRx * 2.0, height: thighRy * 2.0)
        let thighPath = CGPath(ellipseIn: thighRect, transform: nil)

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.addPath(thighPath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(thighPath)
        ctx.clip()
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: thighRect.insetBy(dx: -4, dy: -4),
            start: CGPoint(x: -thighRx, y: -thighRy),
            end: CGPoint(x: thighRx, y: thighRy),
            isLimb: true
        )
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(3.0)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-thighRx * 0.34, thighRx * 0.16] {
                ctx.move(to: CGPoint(x: dx, y: -thighRy - 1.0))
                ctx.addQuadCurve(
                    to: CGPoint(x: dx + 2.5, y: thighRy * 0.68),
                    control: CGPoint(x: dx - 2.5, y: 0)
                )
            }
            ctx.strokePath()
        }
        if isYige {
            if let yAo = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [RGBA.hex(0xD2DCE8, 0.48).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(
                    yAo,
                    start: CGPoint(x: 0, y: thighRy),
                    end: CGPoint(x: 0, y: -thighRy * 0.25),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }
        ctx.restoreGState()

        // Outer-only hip rim arc (open inner hip edge melts cleanly into supine belly/pelvis!)
        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.18)
            ctx.setLineCap(.round)
            ctx.saveGState()
            ctx.scaleBy(x: thighRx, y: thighRy)
            ctx.addArc(center: .zero, radius: 1.0, startAngle: openArcStart, endAngle: openArcEnd, clockwise: false)
            ctx.restoreGState()
            ctx.strokePath()
        }
        ctx.restoreGState()

        // 3. Upturned 4-bean elongated bunny hind foot (`后jiojio`)!
        drawPoseHindBunnyFoot(in: ctx, at: footPos, angle: footAngle, scale: footScale, coat: coat)
    }

    /// Sleeping Pose #4 (`.bellyUpSprawl` — 四仰八叉露肚皮睡):
    /// True 2.5D diagonal supine pancake (~36° across desk, `y ≈ 148..236`):
    /// wide snow-white/cream mochi belly midline facing UPWARD/FORWARD framed on BOTH flanks by plush coat fur,
    /// lolled supine head on upper-left pillow with rosy blep & Datou mole,
    /// left & right asymmetric "surrender" front arms emerging from BOTH left & right shoulders,
    /// and wide V-splayed bottom drumstick hind legs ("下方左右大八字鸡腿后jio")!
    static func drawBellyUpSprawlSleepBuddy(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        blend: CGFloat,
        isFlipped: Bool = false
    ) {
        _ = seatY
        let b = max(0, min(1, blend))
        let fadeAlpha: CGFloat = b < 0.25 ? {
            let u = max(0, (b - 0.02) / 0.23)
            return u * u * (3.0 - 2.0 * u)
        }() : 1.0
        guard fadeAlpha > 0.01 else { return }

        let bs = b * b * (3.0 - 2.0 * b)
        let sleepStill = physics.sleepiness >= 0.98
        let breathS: CGFloat = sleepStill ? 1.0 : (1.0 + sin(physics.time * 1.4) * 0.012)
        let isDarkRim = (coat == .classicBlack)
        let isDatou = (coat == .goldenDatou)
        let isDevon = (coat == .devonRex)
        let isDobby = (coat == .munchkinDobby)
        let isGougou = (coat == .blueWhiteGougou)
        let isTagore = (coat == .ragdollTagore)
        let isYige = (coat == .chinchillaYige)
        let isNaonao = (coat == .tabbyNaonao)
        let isExotic = (coat == .exoticMimi)

        let girth = sleepGirthSpec(coat)
        let isDuo = (physics.duoRole != .solo)
        let mirrorOutward = (physics.duoRole == .right)
        let poseX: CGFloat = isDuo ? (seatX - 10.0) : seatX
        let legS: CGFloat = isDobby ? 0.78 : 1.0
        let armW: CGFloat = 13.4 * girth.limbScale

        ctx.saveGState()
        ctx.setAlpha(fadeAlpha)
        if mirrorOutward {
            ctx.translateBy(x: seatX, y: 0)
            ctx.scaleBy(x: -1.0, y: 1.0)
            ctx.translateBy(x: -seatX, y: 0)
        }
        let pop = 0.93 + 0.07 * bs
        ctx.translateBy(x: poseX, y: 196.0 - 3.0)
        ctx.scaleBy(x: pop, y: pop)
        ctx.translateBy(x: -poseX, y: -196.0)

        // 1. Wide grounded diagonal desk shadow anchoring head pillow, melted supine back & splayed limbs
        RGBA(0.05, 0.05, 0.07, 0.14).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(
            x: poseX - (isDuo ? 60.0 : 66.0),
            y: 212.0,
            width: isDuo ? 114.0 : 134.0,
            height: 22.0
        ))
        RGBA(0.05, 0.05, 0.07, 0.09).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: poseX - 58.0, y: 168.0, width: 88.0, height: 48.0))

        // 2. Lazy tail emerging behind/between pelvis `(poseX + 20, 219)`
        //    (Duo curves inward-left to `(poseX + 2, 226)` so it stays cleanly above keyboard bezel & clear of partner!)
        if isDuo {
            drawPoseCurvedTail(
                in: ctx,
                root: CGPoint(x: poseX + 20.0, y: 219.0),
                c1: CGPoint(x: poseX + 21.0, y: 226.0),
                c2: CGPoint(x: poseX + 11.0, y: 228.0),
                tip: CGPoint(x: poseX + 2.0, y: 226.0),
                width: girth.tailWidth * 0.96,
                coat: coat
            )
        } else {
            drawPoseCurvedTail(
                in: ctx,
                root: CGPoint(x: poseX + 20.0, y: 219.0),
                c1: CGPoint(x: poseX + 34.0, y: 230.0),
                c2: CGPoint(x: poseX + 54.0, y: 234.0),
                tip: CGPoint(x: poseX + 64.0, y: 222.0),
                width: girth.tailWidth,
                coat: coat
            )
        }

        // 3. Supine Melted Pear/Mochi Torso & Huge Upward-Facing Belly Midline
        //    Reclined diagonally at ~36° from upper-left shoulders `(poseX - 16, 174)`
        //    down-right to wide plush pelvis `(poseX + 14, 212)` (`~86–96pt` wide across hips/belly)!
        let torsoCenter = CGPoint(x: poseX - 1.0, y: 193.0)
        let torsoAngle: CGFloat = -0.64 // -36.7°: local -Y -> upper-left shoulders, local +Y -> lower-right pelvis!
        let pelHW: CGFloat = 43.5 * girth.bodyScale * breathS
        let shHW: CGFloat = pelHW * 0.76
        let halfLen: CGFloat = 37.2 * (0.94 + 0.06 * girth.bodyScale) * breathS

        ctx.saveGState()
        ctx.translateBy(x: torsoCenter.x, y: torsoCenter.y)
        ctx.rotate(by: torsoAngle)

        // Organic supine melted pear/mochi torso silhouette (narrower shoulders at -Y -> wide squishy belly & pelvis at +Y)
        let bodyPath = CGMutablePath()
        bodyPath.move(to: CGPoint(x: 0.0, y: -halfLen))
        // Right shoulder -> right upper ribcage -> wide plush right hip
        bodyPath.addCurve(
            to: CGPoint(x: pelHW, y: halfLen * 0.24),
            control1: CGPoint(x: shHW * 0.92, y: -halfLen * 0.98),
            control2: CGPoint(x: pelHW * 1.04, y: -halfLen * 0.36)
        )
        // Wide right hip -> rounded lower pelvis midline
        bodyPath.addCurve(
            to: CGPoint(x: 0.0, y: halfLen * 1.04),
            control1: CGPoint(x: pelHW * 0.96, y: halfLen * 0.84),
            control2: CGPoint(x: pelHW * 0.56, y: halfLen * 1.06)
        )
        // Lower pelvis midline -> wide plush left hip
        bodyPath.addCurve(
            to: CGPoint(x: -pelHW, y: halfLen * 0.24),
            control1: CGPoint(x: -pelHW * 0.56, y: halfLen * 1.06),
            control2: CGPoint(x: -pelHW * 0.96, y: halfLen * 0.84)
        )
        // Wide left hip -> left upper ribcage -> left shoulder
        bodyPath.addCurve(
            to: CGPoint(x: 0.0, y: -halfLen),
            control1: CGPoint(x: -pelHW * 1.04, y: -halfLen * 0.36),
            control2: CGPoint(x: -shHW * 0.92, y: -halfLen * 0.98)
        )
        bodyPath.closeSubpath()

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(bodyPath)
        ctx.clip()

        let bRect = CGRect(x: -pelHW - 6.0, y: -halfLen - 6.0, width: pelHW * 2.0 + 12.0, height: halfLen * 2.0 + 12.0)
        if isGougou {
            // Charcoal-slate plush flanks wrapping BOTH left and right sides around bright white belly!
            RGBA.hex(0x424750, 0.97).setFill(in: ctx)
            ctx.fill(bRect)
            RGBA.hex(0x31363F, 0.58).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -pelHW - 6.0, y: -halfLen * 0.65, width: 20.0, height: halfLen * 1.55))
            ctx.fillEllipse(in: CGRect(x: pelHW - 14.0, y: -halfLen * 0.65, width: 20.0, height: halfLen * 1.55))
        } else {
            fillSleepCoatRegion(
                in: ctx,
                coat: coat,
                bounds: bRect,
                start: CGPoint(x: -pelHW, y: 0),
                end: CGPoint(x: pelHW, y: 0),
                isLimb: false
            )
        }

        // Coat-specific bilateral flank shading framing the central upward-facing belly!
        if isTagore {
            for sign: CGFloat in [-1.0, 1.0] {
                RGBA.hex(0x5E4738, 0.64).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(
                    x: sign < 0 ? (-pelHW - 8.0) : (pelHW * 0.42),
                    y: -halfLen * 0.55,
                    width: pelHW * 0.66,
                    height: halfLen * 1.65
                ))
            }
        } else if isDevon {
            for sign: CGFloat in [-1.0, 1.0] {
                RGBA.hex(0x4E3624, 0.78).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(
                    x: sign < 0 ? (-pelHW - 8.0) : (pelHW * 0.58),
                    y: -halfLen * 0.42,
                    width: pelHW * 0.50,
                    height: halfLen * 1.18
                ))
            }
        } else if let stripeCol = poseStripeColor(coat) {
            // Curved tabby flank bars hugging BOTH left and right outer flanks (framing the white tummy!)
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(3.6)
            ctx.setLineCap(.round)
            for dy: CGFloat in [-halfLen * 0.42, -halfLen * 0.08, halfLen * 0.26, halfLen * 0.58] {
                for sign: CGFloat in [-1.0, 1.0] {
                    ctx.move(to: CGPoint(x: sign * (pelHW + 2.0), y: dy))
                    ctx.addQuadCurve(
                        to: CGPoint(x: sign * (pelHW * 0.54), y: dy + 4.5),
                        control: CGPoint(x: sign * (pelHW * 0.78), y: dy - 2.0)
                    )
                }
            }
            ctx.strokePath()
        }

        // Huge luminous snow-white / cream exposed mochi tummy midline facing UPWARD/FORWARD!
        let bellyRx = pelHW * 0.74
        let bellyRy = halfLen * 0.86
        if isDarkRim {
            // Deep soft charcoal velvet tummy glow + mint-gray chest tuft so Classic Black reads unmistakably belly-up!
            RGBA(0.16, 0.17, 0.20, 0.68).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyRx * 0.90, y: -bellyRy * 0.84, width: bellyRx * 1.80, height: bellyRy * 1.72))
            creaseRGBA(coat).withAlpha(0.54).setStroke(in: ctx)
            ctx.setLineWidth(1.2)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -6.5, y: -halfLen * 0.40))
            ctx.addQuadCurve(to: CGPoint(x: 0.0, y: -halfLen * 0.30), control: CGPoint(x: -3.5, y: -halfLen * 0.32))
            ctx.addQuadCurve(to: CGPoint(x: 6.5, y: -halfLen * 0.40), control: CGPoint(x: 3.5, y: -halfLen * 0.32))
            ctx.strokePath()
        } else {
            let haloCol: RGBA = isNaonao
                ? RGBA.hex(0xD89A58, 0.52)
                : (isExotic ? RGBA.hex(0xC9B499, 0.50)
                   : (isDatou ? RGBA.hex(0xE7BF8E, 0.56)
                      : (isYige ? RGBA.hex(0xE4ECF6, 0.85)
                         : (isDevon ? RGBA.hex(0xF2E6E4, 0.74) : RGBA.hex(0xF3F2EE, 0.74)))))
            haloCol.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyRx * 1.07, y: -bellyRy * 1.03, width: bellyRx * 2.14, height: bellyRy * 2.08))

            let bellyFill: RGBA = isYige
                ? RGBA.hex(0xFFFFFF, 0.99)
                : (isDatou ? RGBA.hex(0xFBF8F1, 0.98)
                   : (isExotic ? RGBA.hex(0xEFE8DC, 0.94)
                      : (isDevon ? RGBA.hex(0xF8F5EF, 0.98) : RGBA.hex(0xFAF9F6, 0.98))))
            bellyFill.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyRx, y: -bellyRy * 0.95, width: bellyRx * 2.0, height: bellyRy * 1.94))

            if isYige {
                // Soft cool-silver flank rim shading so pure-white Yige has plump 3D supine volume!
                for sign: CGFloat in [-1.0, 1.0] {
                    if let rimAo = CGGradient(
                        colorsSpace: sharedRGBSpace,
                        colors: [RGBA.hex(0xCFD9E8, 0.54).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                        locations: [0.0, 1.0]
                    ) {
                        ctx.drawLinearGradient(
                            rimAo,
                            start: CGPoint(x: sign * pelHW, y: 0),
                            end: CGPoint(x: sign * pelHW * 0.55, y: 0),
                            options: [.drawsBeforeStartLocation]
                        )
                    }
                }
            }

            if isDevon {
                // Soft baby-pink kitten tummy glow under 3 delicate curved Marcel-wave arcs!
                RGBA.hex(0xF2D4D6, 0.50).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -bellyRx * 0.72, y: -bellyRy * 0.62, width: bellyRx * 1.44, height: bellyRy * 1.28))
                ctx.setLineWidth(1.12)
                ctx.setLineCap(.round)
                for (rowY, halfX, phase): (CGFloat, CGFloat, CGFloat) in [(-12.0, 15.0, 0.0), (2.0, 18.0, .pi), (15.0, 14.0, 0.55)] {
                    for pass in 0..<2 {
                        let yOff: CGFloat = (pass == 0) ? 0.0 : 1.1
                        (pass == 0 ? RGBA.hex(0xFFFFFF, 0.52) : RGBA.hex(0xCFC3B6, 0.44)).setStroke(in: ctx)
                        for sIdx in 0...10 {
                            let frac = CGFloat(sIdx) / 10.0
                            let wx = -halfX + frac * halfX * 2.0
                            let wy = rowY + yOff + sin(frac * .pi * 3.5 + phase) * 1.6
                            if sIdx == 0 { ctx.move(to: CGPoint(x: wx, y: wy)) }
                            else { ctx.addLine(to: CGPoint(x: wx, y: wy)) }
                        }
                        ctx.strokePath()
                    }
                }
            } else {
                // Cute chest `W` fluff tuft + delicate bilateral belly-rim fur wisps + soft tummy dimple
                (isYige ? RGBA.hex(0xC0CAD8, 0.50) : RGBA.hex(0xAEB4BE, 0.44)).setStroke(in: ctx)
                ctx.setLineWidth(1.22)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.move(to: CGPoint(x: -6.5, y: -halfLen * 0.36))
                ctx.addQuadCurve(to: CGPoint(x: 0.0, y: -halfLen * 0.25), control: CGPoint(x: -3.2, y: -halfLen * 0.26))
                ctx.addQuadCurve(to: CGPoint(x: 6.5, y: -halfLen * 0.36), control: CGPoint(x: 3.2, y: -halfLen * 0.26))
                for sign: CGFloat in [-1.0, 1.0] {
                    ctx.move(to: CGPoint(x: sign * (bellyRx - 1.5), y: -6.0))
                    ctx.addQuadCurve(
                        to: CGPoint(x: sign * (bellyRx + 3.2), y: 1.0),
                        control: CGPoint(x: sign * (bellyRx + 2.2), y: -2.0)
                    )
                    ctx.move(to: CGPoint(x: sign * (bellyRx - 2.0), y: 11.0))
                    ctx.addQuadCurve(
                        to: CGPoint(x: sign * (bellyRx + 2.6), y: 18.0),
                        control: CGPoint(x: sign * (bellyRx + 1.8), y: 14.5)
                    )
                }
                ctx.strokePath()

                // Tiny soft warm navel dimple glow in mid-lower mochi tummy
                RGBA.hex(0xE8B8BE, 0.26).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -3.2, y: halfLen * 0.24, width: 6.4, height: 4.0))
            }
        }
        ctx.restoreGState()

        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.18)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        // 4b. Soft rounded cloud-fluff flank billows & chest ruff on Yige & Tagore (ZERO sharp triangles!)
        if isYige || isTagore {
            for sign: CGFloat in [-1.0, 1.0] {
                let cloudSpecs: [(cy: CGFloat, rx: CGFloat, ry: CGFloat)] = isYige
                    ? [(-14.0, 6.2, 12.5), (6.0, 6.8, 14.5), (24.0, 5.8, 11.5)]
                    : [(-13.0, 4.6, 11.5), (6.0, 5.0, 13.5), (23.0, 4.4, 10.5)]
                for (fIdx, cl) in cloudSpecs.enumerated() {
                    let cxPos = sign * (pelHW - cl.rx * 0.42)
                    let tagFill: RGBA? = isTagore
                        ? (fIdx == 0 ? RGBA.hex(0x8C735F, 0.96) : RGBA.hex(0x5E4738, 0.96))
                        : nil
                    drawSleepLonghairCloud(
                        in: ctx,
                        cx: cxPos, cy: cl.cy,
                        rx: cl.rx, ry: cl.ry,
                        arcStart: sign < 0 ? (.pi * 0.62) : (-.pi * 0.38),
                        arcEnd: sign < 0 ? (.pi * 1.38) : (.pi * 0.38),
                        coat: coat,
                        fillOverride: tagFill
                    )
                }
            }
            // Fluffy chest ruff nestled under the supine chin
            let ruff = CGMutablePath()
            ruff.move(to: CGPoint(x: -18.0, y: -halfLen + 4.0))
            ruff.addLine(to: CGPoint(x: 18.0, y: -halfLen + 4.0))
            ruff.addQuadCurve(to: CGPoint(x: 11.0, y: -halfLen + 15.0), control: CGPoint(x: 18.0, y: -halfLen + 12.5))
            ruff.addQuadCurve(to: CGPoint(x: 0.0, y: -halfLen + 20.5), control: CGPoint(x: 6.0, y: -halfLen + 20.0))
            ruff.addQuadCurve(to: CGPoint(x: -11.0, y: -halfLen + 15.0), control: CGPoint(x: -6.0, y: -halfLen + 20.0))
            ruff.addQuadCurve(to: CGPoint(x: -18.0, y: -halfLen + 4.0), control: CGPoint(x: -18.0, y: -halfLen + 12.5))
            ruff.closeSubpath()
            (isYige ? RGBA.hex(0xFFFFFF, 0.98) : RGBA.hex(0xF6F1E8, 0.98)).setFill(in: ctx)
            ctx.addPath(ruff)
            ctx.fillPath()
            (isYige ? RGBA.hex(0xC5CEDB, 0.48) : RGBA.hex(0xCBBBA8, 0.38)).setStroke(in: ctx)
            ctx.setLineWidth(0.92)
            ctx.addPath(ruff)
            ctx.strokePath()
        }
        ctx.restoreGState()

        // 5. Left & Right Asymmetric "Surrender" Front Arms Emerging from BOTH Left and Right Shoulder Sockets
        //    (Both use open-shoulder feathered rim + soft shoulder blend — ZERO blunt cutoff seam!)
        let leftSh = CGPoint(x: poseX - 33.0, y: 182.0)
        let leftElb = CGPoint(x: poseX - 33.0 - 22.0 * legS, y: 193.0)
        let leftWrist = CGPoint(x: poseX - 33.0 - 18.0 * legS, y: 210.0)
        drawSleepSprawlFrontArm(
            in: ctx,
            shoulder: leftSh,
            elbow: leftElb,
            wrist: leftWrist,
            pawAngle: -2.25,
            armWidth: armW,
            coat: coat
        )

        let rightSh = CGPoint(x: poseX + 10.0, y: 168.0)
        let rightElb = CGPoint(x: poseX + 10.0 + 15.0 * legS, y: 154.0)
        let rightWrist = CGPoint(x: poseX + 10.0 + 25.0 * legS, y: 162.0)
        drawSleepSprawlFrontArm(
            in: ctx,
            shoulder: rightSh,
            elbow: rightElb,
            wrist: rightWrist,
            pawAngle: 0.78,
            armWidth: armW,
            coat: coat
        )

        // 6. Bottom Left & Right Wide V-Splayed Chubby Drumstick Hind Legs ("下方左右大八字鸡腿后jio")!
        let thighRx: CGFloat = 14.8 * girth.bodyScale * breathS
        let thighRy: CGFloat = 11.0 * girth.bodyScale * breathS
        let hindFootScale: CGFloat = 0.92 * (0.94 + 0.06 * girth.limbScale)

        // Viewer-Left Hind Leg: thigh opening down-left from `(poseX - 14, 212)` -> upturned 4-bean foot at `(poseX - 36, 227)`
        let leftHindFoot = CGPoint(x: poseX - 14.0 - 22.0 * legS, y: 227.0)
        drawSleepSprawlDrumstickHindLeg(
            in: ctx,
            thighCenter: CGPoint(x: poseX - 14.0, y: 212.0),
            thighAngle: -0.58,
            thighRx: thighRx,
            thighRy: thighRy,
            shinCtrl: CGPoint(x: poseX - 27.0, y: 222.0),
            footPos: leftHindFoot,
            footAngle: -0.88,
            footScale: hindFootScale,
            coat: coat,
            openArcStart: .pi * 0.25,
            openArcEnd: .pi * 1.48
        )

        // Viewer-Right Hind Leg: thigh opening wide right from `(poseX + 30, 208)` -> upturned 4-bean foot at `(poseX + (isDuo ? 44 : 52), 221)`
        let rightHindFoot = CGPoint(x: poseX + 30.0 + (isDuo ? 14.0 : 22.0) * legS, y: 221.0)
        drawSleepSprawlDrumstickHindLeg(
            in: ctx,
            thighCenter: CGPoint(x: poseX + 30.0, y: 208.0),
            thighAngle: 0.34,
            thighRx: thighRx,
            thighRy: thighRy,
            shinCtrl: CGPoint(x: poseX + 38.0 + (isDuo ? 3.0 : 6.0), y: 216.0),
            footPos: rightHindFoot,
            footAngle: 1.04,
            footScale: hindFootScale,
            coat: coat,
            openArcStart: -.pi * 0.42,
            openArcEnd: .pi * 0.78
        )

        // 7. Wearable Neck Accessory tucked neatly under the lolled supine chin
        if physics.assignedAccessory != .none {
            drawAccessoryGraphic(
                in: ctx,
                accessory: physics.assignedAccessory,
                center: CGPoint(x: poseX - 19.0, y: 175.0),
                neckHalfW: 24.5,
                tilt: -0.34,
                sway: 0,
                jiggleY: 0,
                tailScaleY: 0.72,
                isFlipped: isFlipped != mirrorOutward
            )
        }

        // 8. Lolled Supine Head on upper-left shoulder pillow `(poseX - 24, 162)` with rosy sleeping blep & Datou mole!
        drawBespokePoseHead(
            in: ctx,
            center: CGPoint(x: poseX - 24.0, y: 162.0),
            angle: -0.28,
            scale: 0.76,
            yawRad: 0.04,
            pitchRad: -0.06,
            earFold: 0.72,
            expression: .peacefulSleep(showTinyBlep: true),
            physics: physics,
            coat: coat,
            eyeTheme: eyeTheme
        )

        ctx.restoreGState()
    }

    // MARK: - #5 侧躺伸腿睡 (`.sideSleeper`)

    /// Anatomical bent-knee & hock relaxed side-sleeping hind leg (far or near):
    /// wide rounded haunch -> bent knee -> subtle hock -> elongated side-resting hind foot with white sock!
    private static func drawSideSleeperHindLeg(
        in ctx: CGContext,
        haunchCenter: CGPoint,
        knee: CGPoint,
        hock: CGPoint,
        footPos: CGPoint,
        haunchRx: CGFloat,
        haunchRy: CGFloat,
        shinW: CGFloat,
        coat: CatCoatTheme,
        isFar: Bool
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)

        // 1. Sleek tapered lower leg: bent knee -> relaxed hock -> elongated resting hind foot
        let lowerPath = makeSleepTaperedLimbPath(
            p0: knee,
            p1: hock,
            p2: footPos,
            w0: shinW * 1.12,
            wMid: shinW * 0.94,
            w1: shinW * 0.76
        )
        let lowerRim = makeSleepTaperedLimbRimPath(
            p0: knee,
            p1: hock,
            p2: footPos,
            w0: shinW * 1.12,
            wMid: shinW * 0.94,
            w1: shinW * 0.76,
            startIdx: 1
        )

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.addPath(lowerRim)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(lowerPath)
        ctx.clip()
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: lowerPath.boundingBox.insetBy(dx: -4, dy: -4),
            start: knee,
            end: footPos,
            isLimb: true
        )
        if sleepCoatHasWhiteMittens(coat) && !isYige && coat != .blueWhiteGougou && coat != .devonRex {
            let sock = pawRGBA(coat)
            if let sGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [sock.withAlpha(0.96).cgColor, sock.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(sGrad, start: footPos, end: hock, options: [.drawsBeforeStartLocation])
            }
        }
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            for rt: CGFloat in [0.25, 0.50] {
                let p = quadPoint(knee, hock, footPos, t: rt)
                let t = quadTangent(knee, hock, footPos, t: rt)
                let len = max(0.001, hypot(t.x, t.y))
                let nx = -t.y / len * (shinW * 0.68), ny = t.x / len * (shinW * 0.68)
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
            }
            ctx.strokePath()
        }
        if isFar {
            RGBA(0.08, 0.06, 0.10, isDarkRim ? 0.18 : 0.16).setFill(in: ctx)
            ctx.fill(lowerPath.boundingBox.insetBy(dx: -4, dy: -4))
        }
        ctx.restoreGState()

        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.12)
            ctx.addPath(lowerRim)
            ctx.strokePath()
        }

        // 2. Plush rounded upper thigh/haunch melting seamlessly out of the rear hip (near leg only — far thigh is behind torso!)
        if !isFar {
            ctx.saveGState()
            ctx.translateBy(x: haunchCenter.x, y: haunchCenter.y)
            ctx.rotate(by: -0.26)
            let hRect = CGRect(x: -haunchRx, y: -haunchRy, width: haunchRx * 2.0, height: haunchRy * 2.0)
            let hPath = CGPath(ellipseIn: hRect, transform: nil)
            ctx.saveGState()
            ctx.addPath(hPath)
            ctx.clip()
            fillSleepCoatRegion(
                in: ctx,
                coat: coat,
                bounds: hRect.insetBy(dx: -4, dy: -4),
                start: CGPoint(x: 0, y: -haunchRy),
                end: CGPoint(x: -haunchRx * 0.6, y: haunchRy),
                isLimb: true
            )
            if let stripeCol = poseStripeColor(coat) {
                stripeCol.setStroke(in: ctx)
                ctx.setLineWidth(3.2)
                ctx.setLineCap(.round)
                for dx: CGFloat in [-haunchRx * 0.30, haunchRx * 0.14] {
                    ctx.move(to: CGPoint(x: dx, y: -haunchRy))
                    ctx.addQuadCurve(
                        to: CGPoint(x: dx - 2.0, y: haunchRy * 0.62),
                        control: CGPoint(x: dx + 3.0, y: 0)
                    )
                }
                ctx.strokePath()
            }
            if isYige {
                if let yAo = CGGradient(
                    colorsSpace: sharedRGBSpace,
                    colors: [RGBA.hex(0xD2DCE8, 0.50).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.drawLinearGradient(
                        yAo,
                        start: CGPoint(x: 0, y: haunchRy),
                        end: CGPoint(x: 0, y: -haunchRy * 0.2),
                        options: [.drawsBeforeStartLocation]
                    )
                }
            }
            ctx.restoreGState()

            // Delicate inner thigh/groin fold arc ONLY along the front-lower haunch edge (melts cleanly into back!)
            creaseRGBA(coat).withAlpha(isDarkRim ? 0.62 : 0.50).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.setLineCap(.round)
            ctx.saveGState()
            ctx.scaleBy(x: haunchRx, y: haunchRy)
            ctx.addArc(center: .zero, radius: 1.0, startAngle: .pi * 0.42, endAngle: .pi * 1.14, clockwise: false)
            ctx.restoreGState()
            ctx.strokePath()
            ctx.restoreGState()
        }

        // 3. Relaxed elongated side-profile hind foot resting flat along the desk!
        drawSleepDorsalPaw(
            in: ctx,
            at: footPos,
            angle: -0.05,
            rx: isFar ? 10.6 : 12.2,
            ry: isFar ? 6.2 : 6.9,
            coat: coat,
            showInnerPadSliver: !isFar,
            flattenBottom: true
        )
        if isFar && !isDarkRim {
            ctx.saveGState()
            ctx.translateBy(x: footPos.x, y: footPos.y)
            ctx.rotate(by: -0.05)
            RGBA(0.08, 0.06, 0.10, 0.14).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -10.4, y: -6.0, width: 20.8, height: 12.0))
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

    /// Sleeping Pose #5 (`.sideSleeper` — 侧躺伸腿睡):
    /// Sculpted undulating lateral sleeping body (NOT an ellipse!): raised shoulder blade,
    /// gravity-settled waist, full rounded plush hip/rump, flat-settled warm lower belly,
    /// outstretched lower "pillow arm" with side-tilted sleeping cheek resting directly on top,
    /// curled upper front arm in front of chest, anatomical staggered bent-knee/hock hind legs
    /// (ZERO straight parallel sausages!), and Duo-safe tail tucked above keyboard bezel!
    static func drawSideSleeperBuddy(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        blend: CGFloat,
        isFlipped: Bool = false
    ) {
        _ = seatY
        let b = max(0, min(1, blend))
        let fadeAlpha: CGFloat = b < 0.25 ? {
            let u = max(0, (b - 0.02) / 0.23)
            return u * u * (3.0 - 2.0 * u)
        }() : 1.0
        guard fadeAlpha > 0.01 else { return }

        let bs = b * b * (3.0 - 2.0 * b)
        let sleepStill = physics.sleepiness >= 0.98
        let breathS: CGFloat = sleepStill ? 1.0 : (1.0 + sin(physics.time * 1.45) * 0.011)
        let isDarkRim = (coat == .classicBlack)
        let isDevon = (coat == .devonRex)
        let isDobby = (coat == .munchkinDobby)
        let isGougou = (coat == .blueWhiteGougou)
        let isYige = (coat == .chinchillaYige)
        let isTagore = (coat == .ragdollTagore)
        let isLongPlume = (isYige || isTagore)

        let girth = sleepGirthSpec(coat)
        let isDuo = (physics.duoRole != .solo)
        let mirrorOutward = (physics.duoRole == .right)
        let poseX: CGFloat = isDuo ? (seatX - 14.0) : seatX
        let legLenScale: CGFloat = isDobby ? 0.72 : 1.0
        let bodyScaleY: CGFloat = girth.bodyScale * breathS
        let armW: CGFloat = 12.8 * girth.limbScale

        ctx.saveGState()
        ctx.setAlpha(fadeAlpha)
        if mirrorOutward {
            ctx.translateBy(x: seatX, y: 0)
            ctx.scaleBy(x: -1.0, y: 1.0)
            ctx.translateBy(x: -seatX, y: 0)
        }
        let pop = 0.93 + 0.07 * bs
        ctx.translateBy(x: poseX, y: 214.0)
        ctx.scaleBy(x: pop, y: pop)
        ctx.translateBy(x: -poseX, y: -214.0)

        // 1. Soft horizontal desk grounding shadow
        RGBA(0.05, 0.05, 0.07, 0.16).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(
            x: poseX - (isDuo ? 74.0 : 80.0),
            y: 222.0,
            width: isDuo ? 138.0 : 158.0,
            height: 15.0
        ))

        // 2. Relaxed trailing tail (Duo inner tail tucked cleanly `y <= 223` and well inside `seatX + 48pt`!)
        if isDuo {
            drawPoseCurvedTail(
                in: ctx,
                root: CGPoint(x: poseX + (isLongPlume ? 40.0 : 46.0), y: 206.0),
                c1: CGPoint(x: poseX + (isLongPlume ? 48.0 : 54.0), y: 215.0),
                c2: CGPoint(x: poseX + (isLongPlume ? 38.0 : 45.0), y: 222.0),
                tip: CGPoint(x: poseX + (isLongPlume ? 24.0 : 32.0), y: 222.0),
                width: girth.tailWidth * 0.96,
                coat: coat
            )
        } else {
            drawPoseCurvedTail(
                in: ctx,
                root: CGPoint(x: poseX + 52.0, y: 205.0),
                c1: CGPoint(x: poseX + 70.0, y: 217.0),
                c2: CGPoint(x: poseX + 76.0, y: 228.0),
                tip: CGPoint(x: poseX + 60.0, y: 230.0),
                width: girth.tailWidth,
                coat: coat
            )
        }

        // 3. Far Hind Leg (tucked slightly higher/behind with darker AO for natural depth!)
        let farHindFoot = CGPoint(x: poseX - 6.0 + (1.0 - legLenScale) * 16.0, y: 224.0)
        drawSideSleeperHindLeg(
            in: ctx,
            haunchCenter: CGPoint(x: poseX + 30.0, y: 208.0),
            knee: CGPoint(x: poseX + 18.0, y: 215.0),
            hock: CGPoint(x: poseX + 20.0, y: 223.5),
            footPos: farHindFoot,
            haunchRx: 18.0,
            haunchRy: 14.0,
            shinW: armW * 0.96,
            coat: coat,
            isFar: true
        )

        // 4. Lower/Far Front Arm ("Pillow Arm" stretched forward-left along desk from shoulder `(poseX - 24, 213)`
        //    to wrist `(poseX - 72 * legLenScale, 224)` so the head rests directly on top of it!)
        let pillowSh = CGPoint(x: poseX - 24.0, y: 213.0)
        let pillowCtrl = CGPoint(x: poseX - 48.0 * legLenScale, y: 220.5)
        let pillowWrist = CGPoint(x: poseX - 72.0 * legLenScale, y: 224.0)
        let pillowPath = makeSleepTaperedLimbPath(
            p0: pillowSh, p1: pillowCtrl, p2: pillowWrist,
            w0: armW * 1.12, wMid: armW * 0.96, w1: armW * 0.80
        )
        let pillowRim = makeSleepTaperedLimbRimPath(
            p0: pillowSh, p1: pillowCtrl, p2: pillowWrist,
            w0: armW * 1.12, wMid: armW * 0.96, w1: armW * 0.80,
            startIdx: 1
        )

        ctx.saveGState()
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.addPath(pillowRim)
            ctx.strokePath()
        }
        ctx.saveGState()
        ctx.addPath(pillowPath)
        ctx.clip()
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: pillowPath.boundingBox.insetBy(dx: -4, dy: -4),
            start: pillowSh,
            end: pillowWrist,
            isLimb: true
        )
        if sleepCoatHasWhiteMittens(coat) && !isYige && !isGougou && !isDevon {
            let mit = pawRGBA(coat)
            if let mGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [mit.withAlpha(0.95).cgColor, mit.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(mGrad, start: pillowWrist, end: pillowCtrl, options: [.drawsBeforeStartLocation])
            }
        }
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            ctx.setLineCap(.round)
            for rt: CGFloat in [0.28, 0.52] {
                let p = quadPoint(pillowSh, pillowCtrl, pillowWrist, t: rt)
                let t = quadTangent(pillowSh, pillowCtrl, pillowWrist, t: rt)
                let len = max(0.001, hypot(t.x, t.y))
                let nx = -t.y / len * (armW * 0.65), ny = t.x / len * (armW * 0.65)
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
            }
            ctx.strokePath()
        }
        // Soft warm cheek-pillow AO shadow right where the head cheek squishes onto the forearm!
        RGBA(0.09, 0.06, 0.10, isDarkRim ? 0.18 : 0.16).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: poseX - 54.0, y: 211.0, width: 26.0, height: 14.0))
        ctx.restoreGState()

        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.10)
            ctx.setLineCap(.round)
            ctx.addPath(pillowRim)
            ctx.strokePath()
        }

        // Relaxed side-profile mitten paw at the end of the pillow arm
        drawSleepDorsalPaw(
            in: ctx,
            at: pillowWrist,
            angle: -0.08,
            rx: 10.6,
            ry: 6.4,
            coat: coat,
            showInnerPadSliver: false,
            flattenBottom: true
        )
        ctx.restoreGState()

        // 5. Sculpted Undulating Lateral Sleeping Body (NOT an ellipse!):
        //    - Gently raised shoulder blade at `(poseX - 18, 177)`
        //    - Soft gravity-settled waist/back around `(poseX + 8, 181.5)`
        //    - Full rounded plush hip/rump at `(poseX + 38, 178.5)` sweeping down to `(poseX + 56, 202)`
        //    - Flat-settled warm lower belly along desk (`y ≈ 223..226`)!
        let shTopY: CGFloat = 204.0 - 27.0 * bodyScaleY       // ≈ 177.0
        let waistTopY: CGFloat = 204.0 - 22.5 * bodyScaleY    // ≈ 181.5
        let rumpTopY: CGFloat = 204.0 - 25.5 * bodyScaleY     // ≈ 178.5
        let rumpBackX: CGFloat = poseX + 55.5 * (0.94 + 0.06 * girth.bodyScale) * breathS
        let bellyBotY: CGFloat = min(226.5, 224.8 + (girth.bodyScale - 1.0) * 10.0)

        let bodyPath = CGMutablePath()
        // Start at raised shoulder blade crest
        bodyPath.move(to: CGPoint(x: poseX - 18.0, y: shTopY))
        // Shoulder -> soft gravity-settled waist dip
        bodyPath.addCurve(
            to: CGPoint(x: poseX + 8.0, y: waistTopY),
            control1: CGPoint(x: poseX - 6.0, y: shTopY - 1.5),
            control2: CGPoint(x: poseX - 1.0, y: waistTopY + 0.5)
        )
        // Waist -> full rounded plush hip/rump crest
        bodyPath.addCurve(
            to: CGPoint(x: poseX + 38.0, y: rumpTopY),
            control1: CGPoint(x: poseX + 18.0, y: waistTopY - 0.8),
            control2: CGPoint(x: poseX + 27.0, y: rumpTopY - 1.2)
        )
        // Full plush hip curving generously down rear rump
        bodyPath.addCurve(
            to: CGPoint(x: rumpBackX, y: 204.0),
            control1: CGPoint(x: poseX + 49.0, y: rumpTopY + 1.5),
            control2: CGPoint(x: rumpBackX + 1.5, y: 189.0)
        )
        // Rear rump curving down into flat-settled lower belly along the desk
        bodyPath.addCurve(
            to: CGPoint(x: poseX + 34.0, y: bellyBotY),
            control1: CGPoint(x: rumpBackX - 1.5, y: 218.5),
            control2: CGPoint(x: poseX + 46.0, y: bellyBotY + 0.5)
        )
        // Warm flat-settled lower belly stretching forward to lower chest
        bodyPath.addCurve(
            to: CGPoint(x: poseX - 24.0, y: 221.5),
            control1: CGPoint(x: poseX + 12.0, y: bellyBotY + 1.8),
            control2: CGPoint(x: poseX - 10.0, y: bellyBotY + 0.2)
        )
        // Cozy chest curve sweeping up into neck & raised shoulder blade
        bodyPath.addCurve(
            to: CGPoint(x: poseX - 18.0, y: shTopY),
            control1: CGPoint(x: poseX - 40.0, y: 216.0),
            control2: CGPoint(x: poseX - 36.0, y: shTopY + 4.0)
        )
        bodyPath.closeSubpath()

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineJoin(.round)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(bodyPath)
        ctx.clip()

        let bBounds = bodyPath.boundingBox.insetBy(dx: -5, dy: -5)
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: bBounds,
            start: CGPoint(x: poseX + 8.0, y: shTopY),
            end: CGPoint(x: poseX + 8.0, y: bellyBotY),
            isLimb: false
        )

        if isGougou {
            // Organic curved charcoal-slate dorsal saddle cape flowing over undulating shoulder-waist-rump!
            let gSaddle = CGMutablePath()
            gSaddle.move(to: CGPoint(x: poseX - 44.0, y: shTopY - 8.0))
            gSaddle.addLine(to: CGPoint(x: rumpBackX + 6.0, y: shTopY - 8.0))
            gSaddle.addLine(to: CGPoint(x: rumpBackX + 6.0, y: 205.0))
            gSaddle.addQuadCurve(
                to: CGPoint(x: poseX + 10.0, y: 208.0),
                control: CGPoint(x: poseX + 34.0, y: 213.0)
            )
            gSaddle.addQuadCurve(
                to: CGPoint(x: poseX - 44.0, y: 203.0),
                control: CGPoint(x: poseX - 16.0, y: 199.0)
            )
            gSaddle.closeSubpath()
            RGBA.hex(0x424750, 0.96).setFill(in: ctx)
            ctx.addPath(gSaddle)
            ctx.fillPath()
        } else if isDevon {
            RGBA.hex(0x4E3624, 0.90).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: poseX - 10.0, y: shTopY - 4.0, width: 58.0, height: 30.0))
            RGBA.hex(0xCFC3B6, 0.45).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.setLineCap(.round)
            for dy: CGFloat in [198.0, 210.0] {
                ctx.move(to: CGPoint(x: poseX - 24.0, y: dy))
                ctx.addCurve(
                    to: CGPoint(x: poseX + 34.0, y: dy),
                    control1: CGPoint(x: poseX - 4.0, y: dy - 3.5),
                    control2: CGPoint(x: poseX + 16.0, y: dy + 3.5)
                )
            }
            ctx.strokePath()
        } else if isTagore {
            // Warm seal-brown dorsal back & rump shading fading softly into creamy lower belly & chest
            if let tGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [
                    RGBA.hex(0x5A4335, 0.72).cgColor,
                    RGBA.hex(0x8C735F, 0.34).cgColor,
                    RGBA.hex(0xF6F1EA, 0.0).cgColor
                ] as CFArray,
                locations: [0.0, 0.48, 1.0]
            ) {
                ctx.drawLinearGradient(
                    tGrad,
                    start: CGPoint(x: poseX + 20.0, y: shTopY),
                    end: CGPoint(x: poseX + 6.0, y: bellyBotY - 6.0),
                    options: [.drawsBeforeStartLocation]
                )
            }
        }

        // Warm lighter lower-belly contour hugging the flat-settled bottom flank
        if let bellyCol = poseCoatBellyRGBA(coat) {
            bellyCol.withAlpha(0.92).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: poseX - 32.0, y: 205.5, width: 74.0, height: 28.0))
        }

        // Flowing organic tabby stripes draping down from the undulating spine
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(4.0)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-16.0, 0.0, 16.0, 32.0] {
                ctx.move(to: CGPoint(x: poseX + dx, y: shTopY - 3.0))
                ctx.addQuadCurve(
                    to: CGPoint(x: poseX + dx - 3.5, y: 206.0),
                    control: CGPoint(x: poseX + dx + 4.5, y: 192.0)
                )
            }
            ctx.strokePath()
        }

        // Subtle dorsal spine highlight & soft lower-belly desk contact AO
        RGBA(1.0, 1.0, 1.0, isDarkRim ? 0.07 : 0.18).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: poseX - 20.0, y: shTopY + 1.5, width: 56.0, height: 11.0))

        if isYige {
            if let yAo = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [RGBA.hex(0xCED9E8, 0.56).cgColor, RGBA.hex(0xFFFFFF, 0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(
                    yAo,
                    start: CGPoint(x: poseX + 10.0, y: bellyBotY + 1.0),
                    end: CGPoint(x: poseX + 10.0, y: 202.0),
                    options: [.drawsBeforeStartLocation]
                )
            }
        } else if !isDarkRim {
            RGBA(0.10, 0.07, 0.09, 0.11).setFill(in: ctx)
            ctx.fill(CGRect(x: bBounds.minX, y: bellyBotY - 5.5, width: bBounds.width, height: 9.0))
        }
        ctx.restoreGState()

        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.16)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        // 5b. Soft rounded cloud fur billows & chest ruff for longhair Yige & Tagore!
        if isYige || isTagore {
            let dorsalClouds: [(x: CGFloat, y: CGFloat, rx: CGFloat, ry: CGFloat, a0: CGFloat, a1: CGFloat)] = [
                (poseX - 14.0, shTopY + 1.5, 13.5, 5.4, .pi * 1.08, .pi * 1.92),
                (poseX + 12.0, waistTopY + 1.2, 15.0, 5.4, .pi * 1.06, .pi * 1.94),
                (poseX + 37.0, rumpTopY + 2.0, 14.5, 5.8, .pi * 1.12, .pi * 2.02)
            ]
            for (idx, cl) in dorsalClouds.enumerated() {
                let tagFill: RGBA? = isTagore
                    ? (idx == 0 ? RGBA.hex(0x9A816E, 0.96) : RGBA.hex(0x634B3C, 0.96))
                    : nil
                drawSleepLonghairCloud(
                    in: ctx,
                    cx: cl.x, cy: cl.y,
                    rx: cl.rx, ry: cl.ry,
                    arcStart: cl.a0, arcEnd: cl.a1,
                    coat: coat,
                    fillOverride: tagFill
                )
            }
            // Soft chest ruff tucked below the neck/shoulder
            drawSleepLonghairCloud(
                in: ctx,
                cx: poseX - 24.0, cy: 212.0,
                rx: 10.5, ry: 7.5,
                arcStart: .pi * 0.20, arcEnd: .pi * 0.95,
                coat: coat,
                fillOverride: isYige ? RGBA.hex(0xFFFFFF, 0.98) : RGBA.hex(0xF6F1EA, 0.98)
            )
        }

        // 6. Anatomical Near Hind Leg: wide plush rounded upper haunch/thigh -> relaxed bent knee & hock
        //    -> elongated relaxed resting hind foot at `(poseX + 2, 231)` (NO straight parallel sausage!)
        let nearHindFoot = CGPoint(x: poseX + 2.0 + (1.0 - legLenScale) * 16.0, y: 231.0)
        drawSideSleeperHindLeg(
            in: ctx,
            haunchCenter: CGPoint(x: poseX + 36.0, y: 207.5),
            knee: CGPoint(x: poseX + 22.0, y: 217.0),
            hock: CGPoint(x: poseX + 28.0, y: 229.0),
            footPos: nearHindFoot,
            haunchRx: 19.0 * girth.bodyScale * breathS,
            haunchRy: 14.4 * girth.bodyScale * breathS,
            shinW: armW * 1.06,
            coat: coat,
            isFar: false
        )

        // 7. Wearable Neck Accessory nestled cleanly along the neck behind cheek
        if physics.assignedAccessory != .none {
            drawAccessoryGraphic(
                in: ctx,
                accessory: physics.assignedAccessory,
                center: CGPoint(x: poseX - 27.0, y: 203.0),
                neckHalfW: 23.0,
                tilt: -0.32,
                sway: 0,
                jiggleY: 0,
                tailScaleY: 0.72,
                isFlipped: isFlipped != mirrorOutward
            )
        }

        // 8. Side-tilted Sleeping Head resting cheek directly ON TOP of the outstretched pillow arm!
        drawBespokePoseHead(
            in: ctx,
            center: CGPoint(x: poseX - 42.0, y: 198.0),
            angle: -0.28,
            scale: 0.72,
            yawRad: -0.22,
            pitchRad: 0.08,
            earFold: 0.58,
            expression: .peacefulSleep(showTinyBlep: false),
            physics: physics,
            coat: coat,
            eyeTheme: eyeTheme
        )

        // 9. Upper/Near Front Arm curled with a natural bent elbow & relaxed resting paw in front of chest:
        //    shoulder `(poseX - 16, 214)` -> elbow `(poseX - 28, 227)` -> wrist `(poseX - 52 * legLenScale, 229)`!
        let nearSh = CGPoint(x: poseX - 16.0, y: 214.0)
        let nearElb = CGPoint(x: poseX - 28.0, y: 227.0)
        let nearWrist = CGPoint(x: poseX - 52.0 * legLenScale, y: 229.0)
        let nearPath = makeSleepTaperedLimbPath(
            p0: nearSh, p1: nearElb, p2: nearWrist,
            w0: armW * 1.14, wMid: armW * 1.02, w1: armW * 0.84
        )
        let nearRim = makeSleepTaperedLimbRimPath(
            p0: nearSh, p1: nearElb, p2: nearWrist,
            w0: armW * 1.14, wMid: armW * 1.02, w1: armW * 0.84,
            startIdx: 2
        )

        ctx.saveGState()
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.addPath(nearRim)
            ctx.strokePath()
        }
        ctx.saveGState()
        ctx.addPath(nearPath)
        ctx.clip()
        fillSleepCoatRegion(
            in: ctx,
            coat: coat,
            bounds: nearPath.boundingBox.insetBy(dx: -4, dy: -4),
            start: nearSh,
            end: nearWrist,
            isLimb: true
        )
        if sleepCoatHasWhiteMittens(coat) && !isYige && !isGougou && !isDevon {
            let mit = pawRGBA(coat)
            if let mGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [mit.withAlpha(0.96).cgColor, mit.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                ctx.drawLinearGradient(mGrad, start: nearWrist, end: nearElb, options: [.drawsBeforeStartLocation])
            }
        }
        if let stripeCol = poseStripeColor(coat) {
            stripeCol.setStroke(in: ctx)
            ctx.setLineWidth(2.7)
            ctx.setLineCap(.round)
            for rt: CGFloat in [0.30, 0.56] {
                let p = quadPoint(nearSh, nearElb, nearWrist, t: rt)
                let t = quadTangent(nearSh, nearElb, nearWrist, t: rt)
                let len = max(0.001, hypot(t.x, t.y))
                let nx = -t.y / len * (armW * 0.65), ny = t.x / len * (armW * 0.65)
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
            }
            ctx.strokePath()
        }
        // Open-shoulder feathered blend into chest/belly (ZERO blunt sleeve cutoff!)
        if !isDarkRim {
            let shCol = poseCoatBellyRGBA(coat) ?? bodyRGBA(coat)
            if let shFade = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [shCol.withAlpha(0.86).cgColor, shCol.withAlpha(0.0).cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                let fadeEnd = quadPoint(nearSh, nearElb, nearWrist, t: 0.30)
                ctx.drawLinearGradient(shFade, start: nearSh, end: fadeEnd, options: [.drawsBeforeStartLocation])
            }
        }
        ctx.restoreGState()

        if !isDarkRim {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(1.14)
            ctx.setLineCap(.round)
            ctx.addPath(nearRim)
            ctx.strokePath()
        }

        // Relaxed curled resting paw at wrist `(poseX - 52 * legLenScale, 229)`
        drawSleepDorsalPaw(
            in: ctx,
            at: nearWrist,
            angle: -0.06,
            rx: 10.8,
            ry: 6.8,
            coat: coat,
            showInnerPadSliver: true,
            flattenBottom: true
        )
        ctx.restoreGState()

        ctx.restoreGState()
    }
}

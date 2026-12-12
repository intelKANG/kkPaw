import AppKit
import CoreGraphics

extension CatRenderer {

    // MARK: - Wearable Wardrobe Gradients

    private static let goldBellGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFF6BF).cgColor,
            RGBA.hex(0xFFE066).cgColor,
            RGBA.hex(0xC98A18).cgColor,
            RGBA.hex(0x8E5B0B).cgColor
        ] as CFArray,
        locations: [0.0, 0.35, 0.78, 1.0]
    )
    private static let hollyBellGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFF8CC).cgColor,
            RGBA.hex(0xF7C948).cgColor,
            RGBA.hex(0xCC8A16).cgColor,
            RGBA.hex(0x875208).cgColor
        ] as CFArray,
        locations: [0.0, 0.36, 0.78, 1.0]
    )
    private static let santaVelvetGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xDF343F).cgColor,
            RGBA.hex(0xC9242E).cgColor,
            RGBA.hex(0x98161E).cgColor
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )
    private static let tangerineGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFD46B).cgColor,
            RGBA.hex(0xFF922B).cgColor,
            RGBA.hex(0xE8590C).cgColor
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )
    private static let crownGoldGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFF3B0).cgColor,
            RGBA.hex(0xFFD43B).cgColor,
            RGBA.hex(0xD49415).cgColor
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )
    private static let strawHatGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF7DF97).cgColor,
            RGBA.hex(0xE6C16A).cgColor,
            RGBA.hex(0xCFA349).cgColor
        ] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )
    private static let friedEggYolkGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFE26B).cgColor,
            RGBA.hex(0xFFB426).cgColor,
            RGBA.hex(0xED8A16).cgColor
        ] as CFArray,
        locations: [0.0, 0.54, 1.0]
    )

    // MARK: - Wearable Wardrobe: 5 Hats (`drawHat`) & 6 Scarves/Collars (`drawNeckAccessory`)

    static func drawHat(
        in ctx: CGContext,
        center: CGPoint,
        physics: CatPhysics,
        coat: CatCoatTheme
    ) {
        let hat = physics.assignedHat
        guard hat != .none else { return }

        let yawRad = physics.headYaw.value * 0.50
        let pitchRad = physics.headPitch.value * 0.16
        let jiggleAmp = min(1.0, physics.accessoryJigglePhase / 1.4)
        let jiggle = physics.accessoryJigglePhase > 0.001 ? sin(physics.accessoryJigglePhase) * jiggleAmp : 0.0
        let bounceY = (1.0 - physics.bodySquash.value) * -2.2 + jiggle * 1.2

        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: physics.headTilt.value)
        drawHatGraphic(
            in: ctx,
            hat: hat,
            coat: coat,
            yawRad: yawRad,
            pitchRad: pitchRad,
            centerOffset: .zero,
            bounceY: bounceY,
            scale: 1.0,
            time: physics.time,
            headTilt: physics.headTilt.value
        )
        ctx.restoreGState()
    }

    static func drawHatGraphic(
        in ctx: CGContext,
        hat: CatHat,
        coat: CatCoatTheme,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        centerOffset: CGPoint,
        bounceY: CGFloat,
        scale: CGFloat,
        time: CGFloat = 0,
        headTilt: CGFloat = 0
    ) {
        guard hat != .none else { return }
        let isExotic = (coat == .exoticMimi)
        let isChubby = (coat == .silverShaded)
        let isWuhua = (coat == .silverWuhua)
        let isNaonao = (coat == .tabbyNaonao)
        let isSlim = (coat == .tabbyMittens)
        let isSiamese = (coat == .siamese)
        let isYige = (coat == .chinchillaYige)
        let isDobby = (coat == .munchkinDobby)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isDevon = (coat == .devonRex)

        let crownBaseY: CGFloat = isDevon ? -26.4 : (isDatou ? -31.2 : (isExotic ? -27.6 : (isYige ? -28.0 : (isDobby ? -28.8 : (isTagore ? -29.6 : (isGougou ? -29.8 : (isNaonao ? -28.0 : (isChubby ? -30.5 : (isWuhua ? -30.2 : (isSiamese ? -29.5 : -30.0))))))))))
        let hatWidthScale: CGFloat = isDevon ? 0.84 : (isDatou ? 1.15 : (isExotic ? 1.03 : (isYige ? 1.10 : (isChubby ? 1.07 : (isTagore ? 1.06 : (isWuhua ? 1.03 : (isGougou ? 1.02 : (isDobby ? 1.01 : (isNaonao ? 0.88 : (isSlim ? 0.91 : (isSiamese ? 0.95 : 1.00)))))))))))
        let crownAnchor = projectHead3D(x: 0, y: crownBaseY - 0.6, z: 2.5, yawRad: yawRad, pitchRad: pitchRad).pt

        ctx.saveGState()
        ctx.translateBy(x: centerOffset.x + crownAnchor.x, y: centerOffset.y + crownAnchor.y + bounceY)
        ctx.rotate(by: yawRad * 0.12)
        if scale != 1.0 {
            ctx.scaleBy(x: scale, y: scale)
        }
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        switch hat {
        case .none:
            break

        case .tangerine:
            // 1. 大吉小橘子: Plump auspicious mandarin orange perched cozily on the crown + green stem & leaf!
            RGBA(0.10, 0.06, 0.03, 0.22).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -11.5, y: -0.6, width: 23.0, height: 5.2))

            let rx: CGFloat = 11.4
            let ry: CGFloat = 8.9
            let bodyRect = CGRect(x: -rx, y: -ry * 2.0 + 2.2, width: rx * 2.0, height: ry * 2.0)
            let midY = bodyRect.midY

            ctx.saveGState()
            ctx.addEllipse(in: bodyRect)
            ctx.clip()
            if let grad = tangerineGradient {
                ctx.drawRadialGradient(
                    grad,
                    startCenter: CGPoint(x: -3.8, y: midY - 3.2),
                    startRadius: 0.6,
                    endCenter: CGPoint(x: 1.5, y: midY + 1.5),
                    endRadius: rx * 1.22,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xFF922B).setFill(in: ctx)
                ctx.fill(bodyRect)
            }
            // Subtle warm citrus segment & peel dimple accents
            RGBA.hex(0xFFF3BF, 0.56).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -6.8, y: midY - 5.4, width: 5.2, height: 2.8))
            RGBA.hex(0xC94408, 0.36).setFill(in: ctx)
            for (dx, dy): (CGFloat, CGFloat) in [(4.2, 1.4), (6.8, -1.2), (2.2, 3.8), (-3.5, 3.6)] {
                ctx.fillEllipse(in: CGRect(x: dx - 0.65, y: midY + dy - 0.65, width: 1.3, height: 1.3))
            }
            ctx.restoreGState()

            RGBA.hex(0xA83805, 0.86).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            ctx.strokeEllipse(in: bodyRect)

            // Top dimple calyx + short woody-green stem + jaunty fresh emerald leaf!
            let topY = bodyRect.minY + 1.6
            RGBA.hex(0x3B6E22).setStroke(in: ctx)
            ctx.setLineWidth(1.8)
            ctx.move(to: CGPoint(x: 0, y: topY + 0.8))
            ctx.addQuadCurve(to: CGPoint(x: 1.2, y: topY - 4.2), control: CGPoint(x: 0.2, y: topY - 2.0))
            ctx.strokePath()

            let leaf = CGMutablePath()
            leaf.move(to: CGPoint(x: 0.8, y: topY - 2.6))
            leaf.addQuadCurve(to: CGPoint(x: 10.6, y: topY - 5.2), control: CGPoint(x: 5.2, y: topY - 8.0))
            leaf.addQuadCurve(to: CGPoint(x: 0.8, y: topY - 2.6), control: CGPoint(x: 6.4, y: topY - 0.4))
            leaf.closeSubpath()
            RGBA.hex(0x52B788).setFill(in: ctx)
            ctx.addPath(leaf)
            ctx.fillPath()
            RGBA.hex(0x2D6A4F, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            ctx.addPath(leaf)
            ctx.strokePath()
            ctx.move(to: CGPoint(x: 1.5, y: topY - 2.8))
            ctx.addLine(to: CGPoint(x: 8.6, y: topY - 4.6))
            ctx.strokePath()

        case .frogBeanie:
            // 2. 青蛙毛线帽: Cozy knitted sage-meadow green beanie + 2 cute big froggy eyes on top!
            let halfW: CGFloat = 24.5 * hatWidthScale
            let rimY: CGFloat = 11.2
            let domeTopY: CGFloat = -9.5

            let dome = CGMutablePath()
            dome.move(to: CGPoint(x: -halfW, y: rimY))
            dome.addCurve(
                to: CGPoint(x: 0, y: domeTopY),
                control1: CGPoint(x: -halfW * 1.02, y: -3.5),
                control2: CGPoint(x: -halfW * 0.56, y: domeTopY)
            )
            dome.addCurve(
                to: CGPoint(x: halfW, y: rimY),
                control1: CGPoint(x: halfW * 0.56, y: domeTopY),
                control2: CGPoint(x: halfW * 1.02, y: -3.5)
            )
            dome.addQuadCurve(to: CGPoint(x: -halfW, y: rimY), control: CGPoint(x: 0, y: rimY - 3.2))
            dome.closeSubpath()

            RGBA.hex(0x74B859).setFill(in: ctx)
            ctx.addPath(dome)
            ctx.fillPath()

            // Soft yarn stitch lines inside dome
            ctx.saveGState()
            ctx.addPath(dome)
            ctx.clip()
            RGBA.hex(0x94D178, 0.48).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -halfW * 0.65, y: domeTopY + 1.5, width: halfW * 1.3, height: 8.5))
            RGBA.hex(0x528E3B, 0.42).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            for frac: CGFloat in [-0.62, -0.30, 0.0, 0.30, 0.62] {
                ctx.move(to: CGPoint(x: halfW * frac * 0.72, y: domeTopY + 1.0))
                ctx.addQuadCurve(to: CGPoint(x: halfW * frac, y: rimY), control: CGPoint(x: halfW * frac * 0.94, y: 1.5))
            }
            ctx.strokePath()
            ctx.restoreGState()

            RGBA.hex(0x467D31, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(dome)
            ctx.strokePath()

            // Cozy ribbed green cuff band along brow
            let cuff = CGMutablePath()
            cuff.move(to: CGPoint(x: -(halfW + 1.4), y: rimY + 0.6))
            cuff.addQuadCurve(to: CGPoint(x: halfW + 1.4, y: rimY + 0.6), control: CGPoint(x: 0, y: rimY - 3.8))
            cuff.addQuadCurve(to: CGPoint(x: halfW + 0.8, y: rimY - 4.2), control: CGPoint(x: halfW + 2.2, y: rimY - 1.8))
            cuff.addQuadCurve(to: CGPoint(x: -(halfW + 0.8), y: rimY - 4.2), control: CGPoint(x: 0, y: rimY - 8.2))
            cuff.addQuadCurve(to: CGPoint(x: -(halfW + 1.4), y: rimY + 0.6), control: CGPoint(x: -(halfW + 2.2), y: rimY - 1.8))
            cuff.closeSubpath()

            RGBA.hex(0x63A649).setFill(in: ctx)
            ctx.addPath(cuff)
            ctx.fillPath()
            RGBA.hex(0x41752D, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(cuff)
            ctx.strokePath()

            for step in -4...4 {
                let rxTick = CGFloat(step) * (halfW * 0.21)
                let baseCurveY = rimY - 1.8 - (1.0 - pow(CGFloat(step) / 4.5, 2)) * 2.0
                ctx.move(to: CGPoint(x: rxTick, y: baseCurveY - 1.8))
                ctx.addLine(to: CGPoint(x: rxTick, y: baseCurveY + 1.9))
            }
            ctx.strokePath()

            // Two cute big froggy eyes on top + tiny frog blush & stitched smile!
            for sign: CGFloat in [-1, 1] {
                let fx = sign * (12.8 * hatWidthScale)
                let fy = domeTopY + 1.8
                let socketR: CGFloat = 7.2
                RGBA.hex(0x74B859).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: fx - socketR, y: fy - socketR, width: socketR * 2, height: socketR * 2))
                RGBA.hex(0x41752D, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(1.15)
                ctx.strokeEllipse(in: CGRect(x: fx - socketR, y: fy - socketR, width: socketR * 2, height: socketR * 2))

                let whiteR: CGFloat = 5.4
                RGBA.hex(0xFCFBF7).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: fx - whiteR, y: fy - whiteR + 0.4, width: whiteR * 2, height: whiteR * 2))

                let pupR: CGFloat = 3.3
                RGBA.hex(0x1B1F1A).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: fx - pupR - sign * 0.4, y: fy - pupR + 0.4, width: pupR * 2, height: pupR * 2))

                RGBA.white.setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: fx - 2.2, y: fy - 2.3, width: 2.1, height: 2.1))

                // Tiny rosy frog cheek blush on dome
                RGBA.hex(0xFF9EB5, 0.65).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: sign * 9.5 - 3.1, y: 0.4, width: 6.2, height: 3.4))
            }
            // Sweet stitched frog smile between frog cheeks
            RGBA.hex(0x356124, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: -4.2, y: 0.8))
            ctx.addQuadCurve(to: CGPoint(x: 4.2, y: 0.8), control: CGPoint(x: 0, y: 3.6))
            ctx.strokePath()

        case .pomBeanie:
            // 3. 毛球绒线帽: Warm winter cranberry-berry ribbed beanie + oatmeal cuff + fluffy round pom-pom!
            let halfW: CGFloat = 24.0 * hatWidthScale
            let rimY: CGFloat = 11.4
            let domeTopY: CGFloat = -10.8

            let dome = CGMutablePath()
            dome.move(to: CGPoint(x: -halfW, y: rimY - 2.0))
            dome.addCurve(
                to: CGPoint(x: 0, y: domeTopY),
                control1: CGPoint(x: -halfW * 0.98, y: -4.2),
                control2: CGPoint(x: -halfW * 0.50, y: domeTopY)
            )
            dome.addCurve(
                to: CGPoint(x: halfW, y: rimY - 2.0),
                control1: CGPoint(x: halfW * 0.50, y: domeTopY),
                control2: CGPoint(x: halfW * 0.98, y: -4.2)
            )
            dome.closeSubpath()

            RGBA.hex(0xC93B4B).setFill(in: ctx)
            ctx.addPath(dome)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(dome)
            ctx.clip()
            RGBA.hex(0xE66473, 0.42).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -halfW * 0.55, y: domeTopY + 1.5, width: halfW * 1.1, height: 8.0))
            // Crisp cable-knit vertical ribs + subtle cream fair-isle snow dots!
            RGBA.hex(0x96212F, 0.55).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            for frac: CGFloat in [-0.66, -0.33, 0.0, 0.33, 0.66] {
                ctx.move(to: CGPoint(x: halfW * frac * 0.45, y: domeTopY + 0.5))
                ctx.addQuadCurve(to: CGPoint(x: halfW * frac, y: rimY), control: CGPoint(x: halfW * frac * 0.88, y: -1.0))
            }
            ctx.strokePath()
            RGBA.hex(0xFAF5EB, 0.72).setFill(in: ctx)
            for dx: CGFloat in [-10.0, -3.4, 3.4, 10.0] {
                ctx.fillEllipse(in: CGRect(x: dx - 1.1, y: 0.2, width: 2.2, height: 2.2))
            }
            ctx.restoreGState()

            RGBA.hex(0x8A1C29, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(dome)
            ctx.strokePath()

            // Thick plush turned-up cream ribbed cuff
            let cuff = CGMutablePath()
            cuff.move(to: CGPoint(x: -(halfW + 1.8), y: rimY + 1.0))
            cuff.addQuadCurve(to: CGPoint(x: halfW + 1.8, y: rimY + 1.0), control: CGPoint(x: 0, y: rimY - 3.5))
            cuff.addQuadCurve(to: CGPoint(x: halfW + 1.0, y: rimY - 4.8), control: CGPoint(x: halfW + 2.8, y: rimY - 2.0))
            cuff.addQuadCurve(to: CGPoint(x: -(halfW + 1.0), y: rimY - 4.8), control: CGPoint(x: 0, y: rimY - 9.0))
            cuff.addQuadCurve(to: CGPoint(x: -(halfW + 1.8), y: rimY + 1.0), control: CGPoint(x: -(halfW + 2.8), y: rimY - 2.0))
            cuff.closeSubpath()

            RGBA.hex(0xF7F2E7).setFill(in: ctx)
            ctx.addPath(cuff)
            ctx.fillPath()
            RGBA.hex(0xC2B6A1, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(cuff)
            ctx.strokePath()

            for step in -5...5 {
                let rxTick = CGFloat(step) * (halfW * 0.18)
                let cyTick = rimY - 2.0 - (1.0 - pow(CGFloat(step) / 5.5, 2)) * 2.2
                ctx.move(to: CGPoint(x: rxTick, y: cyTick - 2.1))
                ctx.addLine(to: CGPoint(x: rxTick, y: cyTick + 2.1))
            }
            ctx.strokePath()

            // Fluffy cloud-scalloped round cream pom-pom on top!
            let pomCenter = CGPoint(x: 0, y: domeTopY - 4.8 + bounceY * 0.25)
            let pomR: CGFloat = 6.8
            let pom = CGMutablePath()
            let lobes = 10
            for k in 0..<lobes {
                let a0 = CGFloat(k) * (.pi * 2.0 / CGFloat(lobes))
                let a1 = CGFloat(k + 1) * (.pi * 2.0 / CGFloat(lobes))
                let aMid = (a0 + a1) * 0.5
                let p0 = CGPoint(x: pomCenter.x + cos(a0) * (pomR * 0.84), y: pomCenter.y + sin(a0) * (pomR * 0.84))
                let p1 = CGPoint(x: pomCenter.x + cos(a1) * (pomR * 0.84), y: pomCenter.y + sin(a1) * (pomR * 0.84))
                let ctrl = CGPoint(x: pomCenter.x + cos(aMid) * (pomR * 1.18), y: pomCenter.y + sin(aMid) * (pomR * 1.18))
                if k == 0 { pom.move(to: p0) }
                pom.addQuadCurve(to: p1, control: ctrl)
            }
            pom.closeSubpath()
            RGBA.hex(0xFAF6EE).setFill(in: ctx)
            ctx.addPath(pom)
            ctx.fillPath()
            RGBA.hex(0xC9BEAA, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.addPath(pom)
            ctx.strokePath()

        case .miniCrown:
            // 4. 迷你小皇冠: Gleaming gold royal crown with ruby & emerald jewels nestled between the ears!
            let baseW: CGFloat = 13.5
            let topW: CGFloat = 15.2
            let baseY: CGFloat = 2.4
            let peakY: CGFloat = -12.6

            RGBA(0.12, 0.08, 0.02, 0.22).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -baseW - 1.0, y: baseY - 1.2, width: (baseW + 1.0) * 2.0, height: 4.5))

            let crown = CGMutablePath()
            crown.move(to: CGPoint(x: -baseW, y: baseY))
            crown.addLine(to: CGPoint(x: -topW, y: peakY + 2.4))
            crown.addQuadCurve(to: CGPoint(x: -6.5, y: -4.2), control: CGPoint(x: -10.2, y: -3.2))
            crown.addLine(to: CGPoint(x: 0, y: peakY - 1.4))
            crown.addQuadCurve(to: CGPoint(x: 6.5, y: -4.2), control: CGPoint(x: 3.5, y: -3.5))
            crown.addLine(to: CGPoint(x: topW, y: peakY + 2.4))
            crown.addLine(to: CGPoint(x: baseW, y: baseY))
            crown.addQuadCurve(to: CGPoint(x: -baseW, y: baseY), control: CGPoint(x: 0, y: baseY + 2.4))
            crown.closeSubpath()

            ctx.saveGState()
            ctx.addPath(crown)
            ctx.clip()
            if let grad = crownGoldGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: -topW, y: peakY),
                    end: CGPoint(x: topW, y: baseY + 2.0),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xFFD43B).setFill(in: ctx)
                ctx.fill(CGRect(x: -20, y: -18, width: 40, height: 24))
            }
            ctx.restoreGState()

            RGBA.hex(0x8C5E08, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(crown)
            ctx.strokePath()

            // Raised royal base band rim
            ctx.move(to: CGPoint(x: -baseW + 0.6, y: baseY - 3.4))
            ctx.addQuadCurve(to: CGPoint(x: baseW - 0.6, y: baseY - 3.4), control: CGPoint(x: 0, y: baseY - 1.4))
            ctx.strokePath()

            // Golden pearl tips atop the 3 peaks
            for (px, py): (CGFloat, CGFloat) in [(-topW, peakY + 2.0), (0, peakY - 1.8), (topW, peakY + 2.0)] {
                let pr: CGFloat = (px == 0) ? 2.2 : 1.9
                RGBA.hex(0xFFE885).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2))
                RGBA.hex(0x8C5E08, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(0.9)
                ctx.strokeEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2))
                RGBA.white.withAlpha(0.90).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: px - 0.9, y: py - 1.0, width: 1.0, height: 1.0))
            }

            // Center crimson ruby + flanking emerald gems!
            let rubyRect = CGRect(x: -2.2, y: -3.2, width: 4.4, height: 4.8)
            RGBA.hex(0xE03131).setFill(in: ctx)
            ctx.fillEllipse(in: rubyRect)
            RGBA.hex(0x7A1212, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(0.8)
            ctx.strokeEllipse(in: rubyRect)
            RGBA.hex(0xFFA8A8, 0.90).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.1, y: -2.4, width: 1.4, height: 1.3))

            for sign: CGFloat in [-1, 1] {
                let gemRect = CGRect(x: sign * 7.8 - 1.6, y: -2.2, width: 3.2, height: 3.4)
                RGBA.hex(0x2F9E44).setFill(in: ctx)
                ctx.fillEllipse(in: gemRect)
                RGBA.hex(0x185925, 0.85).setStroke(in: ctx)
                ctx.strokeEllipse(in: gemRect)
                RGBA.hex(0xB2F2BB, 0.90).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: sign * 7.8 - 0.8, y: -1.6, width: 1.1, height: 1.0))
            }

        case .strawHat:
            // 5. 红丝带草帽: Sunny woven golden straw boater hat + crisp vermilion-red ribbon band & bow!
            let brimRx: CGFloat = 29.5 * hatWidthScale
            let brimRy: CGFloat = 7.4
            let brimCenterY: CGFloat = 4.6
            let domeW: CGFloat = 17.5 * hatWidthScale
            let domeTopY: CGFloat = -9.8

            // Soft brim shadow on crown fur
            RGBA(0.10, 0.07, 0.03, 0.20).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -brimRx * 0.92, y: brimCenterY - brimRy + 2.2, width: brimRx * 1.84, height: brimRy * 2.0))

            // Wide sunny woven straw brim
            let brimRect = CGRect(x: -brimRx, y: brimCenterY - brimRy, width: brimRx * 2.0, height: brimRy * 2.0)
            ctx.saveGState()
            ctx.addEllipse(in: brimRect)
            ctx.clip()
            if let grad = strawHatGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: 0, y: brimRect.minY),
                    end: CGPoint(x: 0, y: brimRect.maxY),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xE6C16A).setFill(in: ctx)
                ctx.fill(brimRect)
            }
            // Subtle concentric woven straw rings on brim
            RGBA.hex(0xB88B32, 0.42).setStroke(in: ctx)
            ctx.setLineWidth(0.85)
            ctx.strokeEllipse(in: brimRect.insetBy(dx: 3.8, dy: 1.5))
            ctx.restoreGState()

            RGBA.hex(0x966D1F, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            ctx.strokeEllipse(in: brimRect)

            // Rounded-flat boater straw dome
            let dome = CGMutablePath()
            dome.move(to: CGPoint(x: -domeW, y: brimCenterY - 0.5))
            dome.addQuadCurve(to: CGPoint(x: -domeW * 0.86, y: domeTopY + 1.6), control: CGPoint(x: -domeW * 1.02, y: -4.0))
            dome.addQuadCurve(to: CGPoint(x: domeW * 0.86, y: domeTopY + 1.6), control: CGPoint(x: 0, y: domeTopY - 2.2))
            dome.addQuadCurve(to: CGPoint(x: domeW, y: brimCenterY - 0.5), control: CGPoint(x: domeW * 1.02, y: -4.0))
            dome.addQuadCurve(to: CGPoint(x: -domeW, y: brimCenterY - 0.5), control: CGPoint(x: 0, y: brimCenterY + 3.4))
            dome.closeSubpath()

            ctx.saveGState()
            ctx.addPath(dome)
            ctx.clip()
            if let grad = strawHatGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: -domeW, y: domeTopY),
                    end: CGPoint(x: domeW, y: brimCenterY + 2.0),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xF0CE7A).setFill(in: ctx)
                ctx.fill(CGRect(x: -domeW - 2, y: domeTopY - 3, width: (domeW + 2) * 2, height: 22))
            }
            // Braided straw horizontal & diagonal texture ticks
            RGBA.hex(0xB88B32, 0.40).setStroke(in: ctx)
            ctx.setLineWidth(0.85)
            for sy: CGFloat in [domeTopY + 3.8, domeTopY + 7.2] {
                ctx.move(to: CGPoint(x: -domeW, y: sy))
                ctx.addQuadCurve(to: CGPoint(x: domeW, y: sy), control: CGPoint(x: 0, y: sy + 1.8))
            }
            ctx.strokePath()

            // Crisp vermilion-red satin ribbon band wrapping base of dome!
            let ribbon = CGMutablePath()
            ribbon.move(to: CGPoint(x: -domeW - 1.0, y: brimCenterY - 4.4))
            ribbon.addQuadCurve(to: CGPoint(x: domeW + 1.0, y: brimCenterY - 4.4), control: CGPoint(x: 0, y: brimCenterY - 1.2))
            ribbon.addLine(to: CGPoint(x: domeW + 1.0, y: brimCenterY + 1.8))
            ribbon.addQuadCurve(to: CGPoint(x: -domeW - 1.0, y: brimCenterY + 1.8), control: CGPoint(x: 0, y: brimCenterY + 4.4))
            ribbon.closeSubpath()
            RGBA.hex(0xD62828).setFill(in: ctx)
            ctx.addPath(ribbon)
            ctx.fillPath()
            RGBA.hex(0x8F1414, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(0.9)
            ctx.addPath(ribbon)
            ctx.strokePath()
            ctx.restoreGState()

            RGBA.hex(0x966D1F, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            ctx.addPath(dome)
            ctx.strokePath()

            // Cute side red ribbon bow & fluttering tails on viewer-right!
            let bowX = domeW * 0.72
            let bowY = brimCenterY - 0.6
            RGBA.hex(0xC92020).setFill(in: ctx)
            RGBA.hex(0x851010, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(0.85)
            for (tx, ty): (CGFloat, CGFloat) in [(3.5, 6.2), (7.6, 5.0)] {
                let tail = CGMutablePath()
                tail.move(to: CGPoint(x: bowX, y: bowY))
                tail.addLine(to: CGPoint(x: bowX + tx, y: bowY + ty))
                tail.addLine(to: CGPoint(x: bowX + tx + 2.4, y: bowY + ty - 1.4))
                tail.closeSubpath()
                ctx.addPath(tail)
                ctx.drawPath(using: .fillStroke)
            }
            for sgn: CGFloat in [-1, 1] {
                ctx.fillEllipse(in: CGRect(x: bowX + sgn * 3.0 - 2.8, y: bowY - 2.1, width: 5.6, height: 4.2))
                ctx.strokeEllipse(in: CGRect(x: bowX + sgn * 3.0 - 2.8, y: bowY - 2.1, width: 5.6, height: 4.2))
            }
            RGBA.hex(0xEB3B3B).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: bowX - 1.8, y: bowY - 1.8, width: 3.6, height: 3.6))

        case .santaHat:
            // 6. 圣诞红帽: Plush drooping crimson-velvet Santa cap + scalloped cloud-white shearling brim + bouncy pom-pom!
            let halfW: CGFloat = 24.8 * hatWidthScale
            let rimY: CGFloat = 10.8
            let pomBounce: CGFloat = bounceY * 0.55
            let tipPt = CGPoint(x: halfW * 1.24, y: -3.6 + pomBounce)

            // Soft drop shadow cast onto crown fur
            RGBA(0.08, 0.03, 0.03, 0.22).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -(halfW + 1.5), y: rimY - 2.6, width: (halfW + 1.5) * 2.0, height: 6.4))

            // Plush drooping crimson-velvet cap curving jauntily to viewer-right
            let cap = CGMutablePath()
            cap.move(to: CGPoint(x: -halfW * 0.92, y: rimY - 2.6))
            cap.addCurve(
                to: CGPoint(x: -1.5, y: -21.8),
                control1: CGPoint(x: -halfW * 1.04, y: -8.6),
                control2: CGPoint(x: -halfW * 0.56, y: -22.2)
            )
            cap.addCurve(
                to: tipPt,
                control1: CGPoint(x: halfW * 0.68, y: -21.4),
                control2: CGPoint(x: halfW * 1.26, y: -13.6 + pomBounce * 0.5)
            )
            cap.addCurve(
                to: CGPoint(x: halfW * 0.88, y: rimY - 2.8),
                control1: CGPoint(x: halfW * 0.96, y: -2.4 + pomBounce * 0.35),
                control2: CGPoint(x: halfW * 0.94, y: 3.4)
            )
            cap.addQuadCurve(
                to: CGPoint(x: -halfW * 0.92, y: rimY - 2.6),
                control: CGPoint(x: 0, y: rimY - 6.8)
            )
            cap.closeSubpath()

            ctx.saveGState()
            ctx.addPath(cap)
            ctx.clip()
            if let grad = santaVelvetGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: -halfW * 0.45, y: -22.0),
                    end: CGPoint(x: halfW * 0.85, y: rimY),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xC9242E).setFill(in: ctx)
                ctx.fill(cap.boundingBoxOfPath)
            }
            // Soft velvet upper-left sheen & natural drooping fold crease
            RGBA.hex(0xF56E76, 0.34).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -halfW * 0.68, y: -18.8, width: halfW * 0.95, height: 10.5))

            RGBA.hex(0x6E0D14, 0.34).setStroke(in: ctx)
            ctx.setLineWidth(2.4)
            ctx.move(to: CGPoint(x: halfW * 0.20, y: -8.8))
            ctx.addQuadCurve(
                to: CGPoint(x: halfW * 0.86, y: 1.4),
                control: CGPoint(x: halfW * 0.58, y: -5.8)
            )
            ctx.strokePath()
            ctx.restoreGState()

            RGBA.hex(0x730E16, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(cap)
            ctx.strokePath()

            // Fluffy scalloped cloud-white shearling brim (#FAF8F3 + soft taupe shading #D9D2C5) hugging crown
            let brimCount = 9
            let brimSpan = halfW + 1.8
            var brimCenters: [(pt: CGPoint, r: CGFloat)] = []
            brimCenters.reserveCapacity(brimCount)
            for i in 0..<brimCount {
                let u = CGFloat(i) / CGFloat(brimCount - 1)
                let bx = -brimSpan + u * (brimSpan * 2.0)
                let arch = 1.0 - pow((u - 0.5) * 2.0, 2)
                let by = rimY - 1.2 - arch * 4.4
                let r: CGFloat = 4.6 + arch * 1.15
                brimCenters.append((CGPoint(x: bx, y: by), r))
            }

            // Soft taupe underside rim shadow
            RGBA.hex(0xD9D2C5).setFill(in: ctx)
            for puff in brimCenters {
                ctx.fillEllipse(in: CGRect(x: puff.pt.x - puff.r, y: puff.pt.y - puff.r + 1.2, width: puff.r * 2.0, height: puff.r * 2.0))
            }
            // Delicate outer contour around shearling puffs
            RGBA.hex(0xB5ACA0, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            for puff in brimCenters {
                ctx.strokeEllipse(in: CGRect(x: puff.pt.x - puff.r, y: puff.pt.y - puff.r, width: puff.r * 2.0, height: puff.r * 2.0))
            }
            // Plush cloud-white shearling fill
            RGBA.hex(0xFAF8F3).setFill(in: ctx)
            for puff in brimCenters {
                ctx.fillEllipse(in: CGRect(x: puff.pt.x - puff.r * 0.96, y: puff.pt.y - puff.r * 0.96, width: puff.r * 1.92, height: puff.r * 1.92))
            }
            // Soft taupe lower-edge fleece shading + crisp snow-white top highlights
            RGBA.hex(0xD9D2C5, 0.58).setFill(in: ctx)
            for puff in brimCenters {
                ctx.fillEllipse(in: CGRect(x: puff.pt.x - puff.r * 0.68, y: puff.pt.y + puff.r * 0.14, width: puff.r * 1.36, height: puff.r * 0.76))
            }
            RGBA.white.withAlpha(0.84).setFill(in: ctx)
            for puff in brimCenters {
                ctx.fillEllipse(in: CGRect(x: puff.pt.x - puff.r * 0.52, y: puff.pt.y - puff.r * 0.66, width: puff.r * 0.84, height: puff.r * 0.58))
            }

            // Bouncy snow-white pom-pom at the drooping tip responding gently to bounceY
            let pomCenter = CGPoint(x: tipPt.x + 2.2, y: tipPt.y + 1.8)
            let pomR: CGFloat = 6.2
            RGBA(0.08, 0.04, 0.04, 0.20).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: pomCenter.x - pomR, y: pomCenter.y - pomR + 1.8, width: pomR * 2.0, height: pomR * 2.0))

            let pomRingCount = 7
            RGBA.hex(0xB5ACA0, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            for k in 0..<pomRingCount {
                let a = CGFloat(k) * (.pi * 2.0 / CGFloat(pomRingCount))
                let px = pomCenter.x + cos(a) * (pomR * 0.44)
                let py = pomCenter.y + sin(a) * (pomR * 0.44)
                let pr: CGFloat = 3.6
                ctx.strokeEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2.0, height: pr * 2.0))
            }
            RGBA.hex(0xFAF8F3).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: pomCenter.x - pomR * 0.88, y: pomCenter.y - pomR * 0.88, width: pomR * 1.76, height: pomR * 1.76))
            for k in 0..<pomRingCount {
                let a = CGFloat(k) * (.pi * 2.0 / CGFloat(pomRingCount))
                let px = pomCenter.x + cos(a) * (pomR * 0.44)
                let py = pomCenter.y + sin(a) * (pomR * 0.44)
                let pr: CGFloat = 3.45
                ctx.fillEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2.0, height: pr * 2.0))
            }
            RGBA.hex(0xD9D2C5, 0.56).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: pomCenter.x - pomR * 0.52, y: pomCenter.y + pomR * 0.14, width: pomR * 1.04, height: pomR * 0.62))
            RGBA.white.withAlpha(0.90).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: pomCenter.x - pomR * 0.44, y: pomCenter.y - pomR * 0.56, width: pomR * 0.72, height: pomR * 0.54))

        case .reindeerAntlers:
            // 7. 驯鹿鹿角发箍: Warm cocoa-plush headband + symmetrical branched velvety tan antlers + emerald holly & ruby berries!
            let halfW: CGFloat = 24.4 * hatWidthScale
            let rimY: CGFloat = 10.6

            // Subtle headband shadow onto forehead fur
            RGBA(0.08, 0.04, 0.02, 0.18).setStroke(in: ctx)
            ctx.setLineWidth(6.2)
            ctx.move(to: CGPoint(x: -halfW, y: rimY + 1.2))
            ctx.addQuadCurve(to: CGPoint(x: halfW, y: rimY + 1.2), control: CGPoint(x: 0, y: -1.6))
            ctx.strokePath()

            // Symmetrical branched velvety tan reindeer antlers (#9E6B42 fill, #6A4324 outline, lighter inner highlight)
            for sign: CGFloat in [-1, 1] {
                let ax = sign * 12.6 * hatWidthScale
                let ay: CGFloat = 4.2

                ctx.saveGState()
                ctx.translateBy(x: ax, y: ay)
                ctx.scaleBy(x: sign, y: 1.0)

                let antler = CGMutablePath()
                // Root left edge going up into the inner tine
                antler.move(to: CGPoint(x: -3.2, y: 0.4))
                antler.addQuadCurve(to: CGPoint(x: 2.2, y: -11.0), control: CGPoint(x: -0.6, y: -5.4))
                // Inner upper tine
                antler.addQuadCurve(to: CGPoint(x: -2.0, y: -20.0), control: CGPoint(x: -2.0, y: -15.4))
                antler.addCurve(
                    to: CGPoint(x: 2.0, y: -20.2),
                    control1: CGPoint(x: -1.8, y: -22.2),
                    control2: CGPoint(x: 1.4, y: -22.4)
                )
                antler.addQuadCurve(to: CGPoint(x: 5.8, y: -13.6), control: CGPoint(x: 3.4, y: -16.8))
                // Main tall sweeping tip
                antler.addQuadCurve(to: CGPoint(x: 11.4, y: -25.4), control: CGPoint(x: 7.4, y: -20.2))
                antler.addCurve(
                    to: CGPoint(x: 15.6, y: -24.2),
                    control1: CGPoint(x: 12.6, y: -27.8),
                    control2: CGPoint(x: 16.0, y: -26.8)
                )
                antler.addQuadCurve(to: CGPoint(x: 12.2, y: -14.2), control: CGPoint(x: 14.4, y: -19.0))
                // Outer mid tine branching outward
                antler.addQuadCurve(to: CGPoint(x: 19.6, y: -16.8), control: CGPoint(x: 16.0, y: -16.6))
                antler.addCurve(
                    to: CGPoint(x: 20.6, y: -12.8),
                    control1: CGPoint(x: 21.8, y: -16.6),
                    control2: CGPoint(x: 22.4, y: -14.0)
                )
                antler.addQuadCurve(to: CGPoint(x: 9.8, y: -8.6), control: CGPoint(x: 15.4, y: -10.8))
                // Sweeping outer beam back down to root
                antler.addQuadCurve(to: CGPoint(x: 3.6, y: 1.0), control: CGPoint(x: 7.4, y: -3.6))
                antler.closeSubpath()

                RGBA.hex(0x9E6B42).setFill(in: ctx)
                ctx.addPath(antler)
                ctx.fillPath()

                // Soft lighter velvety inner highlight along main curve & tines
                ctx.saveGState()
                ctx.addPath(antler)
                ctx.clip()
                RGBA.hex(0xC69367, 0.56).setStroke(in: ctx)
                ctx.setLineWidth(2.4)
                ctx.move(to: CGPoint(x: -0.4, y: -1.5))
                ctx.addQuadCurve(to: CGPoint(x: 12.4, y: -24.4), control: CGPoint(x: 5.8, y: -12.8))
                ctx.move(to: CGPoint(x: 2.8, y: -12.4))
                ctx.addLine(to: CGPoint(x: -0.2, y: -19.8))
                ctx.move(to: CGPoint(x: 10.6, y: -11.6))
                ctx.addLine(to: CGPoint(x: 18.8, y: -14.8))
                ctx.strokePath()
                ctx.restoreGState()

                RGBA.hex(0x6A4324, 0.94).setStroke(in: ctx)
                ctx.setLineWidth(1.2)
                ctx.addPath(antler)
                ctx.strokePath()

                // Tiny plush root collar cuff where antler joins headband
                RGBA.hex(0x7D4F2E).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -4.2, y: -1.4, width: 8.4, height: 3.8))
                RGBA.hex(0x52311A, 0.85).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.strokeEllipse(in: CGRect(x: -4.2, y: -1.4, width: 8.4, height: 3.8))

                ctx.restoreGState()
            }

            // Cozy warm cocoa-plush headband arc hugging the crown
            let band = CGMutablePath()
            band.move(to: CGPoint(x: -halfW, y: rimY))
            band.addQuadCurve(to: CGPoint(x: halfW, y: rimY), control: CGPoint(x: 0, y: -3.2))

            RGBA.hex(0x4D2E1A, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(7.2)
            ctx.addPath(band)
            ctx.strokePath()

            RGBA.hex(0x7B4E30).setStroke(in: ctx)
            ctx.setLineWidth(5.0)
            ctx.addPath(band)
            ctx.strokePath()

            RGBA.hex(0xAB7A56, 0.60).setStroke(in: ctx)
            ctx.setLineWidth(1.6)
            ctx.move(to: CGPoint(x: -halfW * 0.88, y: rimY - 1.2))
            ctx.addQuadCurve(to: CGPoint(x: halfW * 0.88, y: rimY - 1.2), control: CGPoint(x: 0, y: -4.2))
            ctx.strokePath()

            // Cute pair of emerald holly leaves (#2B7A4B) + twin ruby berries (#D92638) centered on forehead band!
            let hollyY: CGFloat = 3.2
            for sign: CGFloat in [-1, 1] {
                ctx.saveGState()
                ctx.translateBy(x: 0, y: hollyY)
                ctx.scaleBy(x: sign, y: 1.0)
                ctx.rotate(by: -0.18)

                let leaf = CGMutablePath()
                leaf.move(to: CGPoint(x: 0, y: 0))
                leaf.addQuadCurve(to: CGPoint(x: 5.2, y: -3.4), control: CGPoint(x: 2.4, y: -3.2))
                leaf.addQuadCurve(to: CGPoint(x: 11.4, y: -1.4), control: CGPoint(x: 8.2, y: -3.8))
                leaf.addQuadCurve(to: CGPoint(x: 7.4, y: 2.6), control: CGPoint(x: 10.0, y: 1.4))
                leaf.addQuadCurve(to: CGPoint(x: 0, y: 0), control: CGPoint(x: 4.0, y: 3.4))
                leaf.closeSubpath()

                RGBA.hex(0x2B7A4B).setFill(in: ctx)
                ctx.addPath(leaf)
                ctx.fillPath()
                RGBA.hex(0x164A2B, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.addPath(leaf)
                ctx.strokePath()

                RGBA.hex(0x63BD86, 0.72).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.move(to: CGPoint(x: 1.2, y: 0))
                ctx.addLine(to: CGPoint(x: 8.8, y: -0.8))
                ctx.strokePath()

                ctx.restoreGState()
            }

            // Twin glossy ruby holly berries
            for (bx, by): (CGFloat, CGFloat) in [(-2.3, hollyY + 0.6), (2.3, hollyY + 0.6)] {
                let br: CGFloat = 2.65
                let bRect = CGRect(x: bx - br, y: by - br, width: br * 2.0, height: br * 2.0)
                RGBA.hex(0xD92638).setFill(in: ctx)
                ctx.fillEllipse(in: bRect)
                RGBA.hex(0x82101B, 0.92).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.strokeEllipse(in: bRect)
                RGBA.white.withAlpha(0.88).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: bx - 1.1, y: by - 1.2, width: 1.4, height: 1.2))
            }

        case .friedEgg:
            // 8. 荷包蛋顶头: Soft organic wavy egg-white pancake draped over the crown + domed glossy golden yolk!
            let wx = hatWidthScale
            let eggWhite = CGMutablePath()
            eggWhite.move(to: CGPoint(x: -18.5 * wx, y: 3.4))
            // Upper-left wavy crest over head dome
            eggWhite.addCurve(
                to: CGPoint(x: -6.2 * wx, y: -5.8),
                control1: CGPoint(x: -20.5 * wx, y: -2.6),
                control2: CGPoint(x: -13.5 * wx, y: -6.2)
            )
            // Soft upper-right lobe
            eggWhite.addCurve(
                to: CGPoint(x: 9.8 * wx, y: -4.8),
                control1: CGPoint(x: -0.5 * wx, y: -6.4),
                control2: CGPoint(x: 4.8 * wx, y: -7.2)
            )
            // Outer-right draping wavy flap
            eggWhite.addCurve(
                to: CGPoint(x: 20.6 * wx, y: 4.8),
                control1: CGPoint(x: 16.5 * wx, y: -3.2),
                control2: CGPoint(x: 22.8 * wx, y: 0.4)
            )
            // Lower-right scalloped edge hugging the forehead dome
            eggWhite.addCurve(
                to: CGPoint(x: 9.2 * wx, y: 7.4),
                control1: CGPoint(x: 18.8 * wx, y: 8.8),
                control2: CGPoint(x: 13.6 * wx, y: 9.2)
            )
            // Center scalloped wave dipping gently onto forehead
            eggWhite.addCurve(
                to: CGPoint(x: -5.4 * wx, y: 6.4),
                control1: CGPoint(x: 4.4 * wx, y: 5.2),
                control2: CGPoint(x: -0.8 * wx, y: 8.6)
            )
            // Lower-left scalloped flap back to start
            eggWhite.addCurve(
                to: CGPoint(x: -18.5 * wx, y: 3.4),
                control1: CGPoint(x: -11.6 * wx, y: 8.2),
                control2: CGPoint(x: -17.2 * wx, y: 7.2)
            )
            eggWhite.closeSubpath()

            // Gentle crown contact shadow underneath the draped egg white
            ctx.saveGState()
            ctx.translateBy(x: 0.0, y: 1.8)
            RGBA(0.10, 0.06, 0.03, 0.18).setFill(in: ctx)
            ctx.addPath(eggWhite)
            ctx.fillPath()
            ctx.restoreGState()

            // Creamy snow-white egg pancake (#FFFDF7) with subtle warm toasted lower bevel
            RGBA.hex(0xFFFDF7).setFill(in: ctx)
            ctx.addPath(eggWhite)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(eggWhite)
            ctx.clip()
            RGBA.hex(0xF3E7D2, 0.48).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -22.0 * wx, y: 3.4, width: 44.0 * wx, height: 8.5))
            // Soft warm recess shadow right around the golden yolk base
            RGBA.hex(0xD9A96E, 0.28).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -9.8 * wx + 1.0, y: -7.8, width: 20.6 * wx, height: 14.2))
            ctx.restoreGState()

            // Subtle warm crispy rim (#D8C2A2)
            RGBA.hex(0xD8C2A2, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.addPath(eggWhite)
            ctx.strokePath()

            // Delicate golden-brown crispy accents on outer wavy edges
            RGBA.hex(0xC6A278, 0.56).setStroke(in: ctx)
            ctx.setLineWidth(1.10)
            ctx.move(to: CGPoint(x: 15.8 * wx, y: 6.4))
            ctx.addQuadCurve(to: CGPoint(x: 20.2 * wx, y: 3.0), control: CGPoint(x: 19.6 * wx, y: 5.8))
            ctx.move(to: CGPoint(x: -17.6 * wx, y: 4.8))
            ctx.addQuadCurve(to: CGPoint(x: -12.4 * wx, y: 6.8), control: CGPoint(x: -15.6 * wx, y: 6.8))
            ctx.strokePath()

            // Domed glossy sunny golden yolk (#FFB426 -> #ED8A16) slightly off-center for organic charm
            let yolkScale = min(1.06, max(0.92, wx))
            let yolkRx: CGFloat = 9.4 * yolkScale
            let yolkRy: CGFloat = 6.9 * yolkScale
            let yolkCenter = CGPoint(x: 0.9 * wx, y: -2.4)
            let yolkRect = CGRect(
                x: yolkCenter.x - yolkRx,
                y: yolkCenter.y - yolkRy,
                width: yolkRx * 2.0,
                height: yolkRy * 2.0
            )

            ctx.saveGState()
            ctx.addEllipse(in: yolkRect)
            ctx.clip()
            if let grad = friedEggYolkGradient {
                ctx.drawRadialGradient(
                    grad,
                    startCenter: CGPoint(x: yolkCenter.x - yolkRx * 0.30, y: yolkCenter.y - yolkRy * 0.36),
                    startRadius: 0.6,
                    endCenter: CGPoint(x: yolkCenter.x + yolkRx * 0.12, y: yolkCenter.y + yolkRy * 0.18),
                    endRadius: yolkRx * 1.18,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xFFB426).setFill(in: ctx)
                ctx.fill(yolkRect)
            }
            // Soft sunny bounce light along lower-right yolk rim
            RGBA.hex(0xFFE074, 0.38).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(
                x: yolkCenter.x - yolkRx * 0.18,
                y: yolkCenter.y + yolkRy * 0.24,
                width: yolkRx * 0.88,
                height: yolkRy * 0.56
            ))
            ctx.restoreGState()

            RGBA.hex(0xCC710E, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.strokeEllipse(in: yolkRect)

            // Crisp white glossy specular crescent + tiny secondary sparkle dot
            let sheen = CGMutablePath()
            sheen.move(to: CGPoint(x: yolkCenter.x - yolkRx * 0.58, y: yolkCenter.y - yolkRy * 0.10))
            sheen.addQuadCurve(
                to: CGPoint(x: yolkCenter.x - yolkRx * 0.04, y: yolkCenter.y - yolkRy * 0.62),
                control: CGPoint(x: yolkCenter.x - yolkRx * 0.52, y: yolkCenter.y - yolkRy * 0.60)
            )
            RGBA.white.withAlpha(0.92).setStroke(in: ctx)
            ctx.setLineWidth(2.05)
            ctx.addPath(sheen)
            ctx.strokePath()

            RGBA.white.withAlpha(0.86).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(
                x: yolkCenter.x + yolkRx * 0.10,
                y: yolkCenter.y - yolkRy * 0.64,
                width: 1.9,
                height: 1.5
            ))

        case .leafSprout:
            // 9. 头顶小嫩芽: Graceful slender curved spring-green stem + two plump asymmetrical swaying leaves!
            let rawSway = sin(time * 2.5) * 0.14 - headTilt * 0.28
            let sway = max(-0.42, min(0.42, rawSway))

            // Subtle crown contact shadow around stem root
            RGBA(0.08, 0.14, 0.05, 0.22).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -5.4, y: -0.4, width: 10.8, height: 3.4))

            let stemRoot = CGPoint(x: 0.0, y: 1.2)
            let stemCtrl = CGPoint(x: -1.4 + sway * 3.8, y: -6.4)
            let forkPt   = CGPoint(x: sway * 10.8, y: -13.2)

            // Crisp dark-leaf outer contour behind stem so it reads cleanly on both snow-white Yige and black coats
            let stemPath = CGMutablePath()
            stemPath.move(to: stemRoot)
            stemPath.addQuadCurve(to: forkPt, control: stemCtrl)

            RGBA.hex(0x366B24, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(3.5)
            ctx.addPath(stemPath)
            ctx.strokePath()

            RGBA.hex(0x589E42).setStroke(in: ctx)
            ctx.setLineWidth(2.2)
            ctx.addPath(stemPath)
            ctx.strokePath()

            // Helper to draw a plump spring-green sprout leaf anchored at `forkPt`
            func drawSproutLeaf(angle: CGFloat, length: CGFloat, width: CGFloat, flipY: CGFloat, fillHex: Int, shadeHex: Int) {
                ctx.saveGState()
                ctx.translateBy(x: forkPt.x, y: forkPt.y)
                ctx.rotate(by: angle)

                let leaf = CGMutablePath()
                leaf.move(to: .zero)
                leaf.addCurve(
                    to: CGPoint(x: length, y: 0),
                    control1: CGPoint(x: length * 0.26, y: -width * 0.82 * flipY),
                    control2: CGPoint(x: length * 0.76, y: -width * 0.72 * flipY)
                )
                leaf.addCurve(
                    to: .zero,
                    control1: CGPoint(x: length * 0.74, y: width * 0.62 * flipY),
                    control2: CGPoint(x: length * 0.24, y: width * 0.64 * flipY)
                )
                leaf.closeSubpath()

                RGBA.hex(fillHex).setFill(in: ctx)
                ctx.addPath(leaf)
                ctx.fillPath()

                // Soft lower-half leaf shading inside clip for plump 3D volume
                ctx.saveGState()
                ctx.addPath(leaf)
                ctx.clip()
                RGBA.hex(shadeHex, 0.45).setFill(in: ctx)
                ctx.fill(CGRect(
                    x: 0,
                    y: flipY > 0 ? 0.2 : -width,
                    width: length + 1.0,
                    height: width
                ))
                // Sunlit upper-edge specular glow
                RGBA.hex(0xB8EE8C, 0.48).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(
                    x: length * 0.22,
                    y: flipY > 0 ? -width * 0.56 : width * 0.16,
                    width: length * 0.48,
                    height: width * 0.36
                ))
                ctx.restoreGState()

                // Soft pale spring-green center vein
                RGBA.hex(0xDDF7C4, 0.84).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.move(to: CGPoint(x: 1.4, y: 0))
                ctx.addQuadCurve(
                    to: CGPoint(x: length * 0.74, y: -0.2 * flipY),
                    control: CGPoint(x: length * 0.42, y: -0.9 * flipY)
                )
                ctx.strokePath()

                // Crisp natural spring-leaf outline
                RGBA.hex(0x3A7426, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(1.05)
                ctx.addPath(leaf)
                ctx.strokePath()

                ctx.restoreGState()
            }

            // Left plump leaf (slightly larger, sweeping up-left)
            drawSproutLeaf(
                angle: -.pi + 0.58 + sway * 0.65,
                length: 14.2,
                width: 7.4,
                flipY: -1.0,
                fillHex: 0x7FD158,
                shadeHex: 0x5BA83C
            )
            // Right plump leaf (slightly smaller & perkier, sweeping up-right)
            drawSproutLeaf(
                angle: -0.46 + sway * 0.55,
                length: 11.8,
                width: 6.4,
                flipY: 1.0,
                fillHex: 0x64B844,
                shadeHex: 0x488E2E
            )

            // Tiny fresh bud node at stem fork
            RGBA.hex(0x9DE273).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: forkPt.x - 1.5, y: forkPt.y - 1.5, width: 3.0, height: 3.0))
        }

        ctx.restoreGState()
    }

    static func drawNeckAccessory(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        headCenter: CGPoint,
        breath: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        isFlipped: Bool
    ) {
        let acc = physics.assignedAccessory
        guard acc != .none else { return }
        _ = seatX
        _ = seatY

        let lie = max(0, min(1, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)

        let isExotic = (coat == .exoticMimi)
        let isDobby = (coat == .munchkinDobby)

        let neckHalfW: CGFloat
        switch coat {
        case .goldenDatou:    neckHalfW = 50.2
        case .chinchillaYige: neckHalfW = 47.8
        case .exoticMimi:     neckHalfW = 42.8
        case .silverShaded:   neckHalfW = 46.0
        case .ragdollTagore:  neckHalfW = 45.8
        case .munchkinDobby:   neckHalfW = 43.2
        case .silverWuhua:     neckHalfW = 42.2
        case .blueWhiteGougou: neckHalfW = 41.2
        case .siamese:         neckHalfW = 36.5
        case .tabbyNaonao:    neckHalfW = 35.2
        case .tabbyMittens:   neckHalfW = 34.8
        case .devonRex:       neckHalfW = 34.5
        default:              neckHalfW = 40.5
        }

        let jiggleAmp = min(1.0, physics.accessoryJigglePhase / 1.4)
        let jiggleVal = physics.accessoryJigglePhase > 0.001 ? sin(physics.accessoryJigglePhase) * jiggleAmp : 0.0
        let jiggleY = jiggleVal * 2.6 + (1.0 - physics.bodySquash.value) * 1.8
        let sway = sin(physics.time * 2.3) * (0.032 * (1.0 - lieS * 0.8))
            + jiggleVal * 0.14
            + physics.bodyTilt.value * 0.35
            + breath * 0.012
        let collarYOffset: CGFloat = isDobby ? 27.6 : (isExotic ? 28.8 : 30.5)
        let collarCenter = CGPoint(
            x: headCenter.x + physics.headYaw.value * 2.2,
            y: headCenter.y + collarYOffset - lieS * (isDobby ? 4.8 : 5.5) + max(-2.5, physics.headPitch.value * 3.2)
        )
        let tailScaleY = max(0.50, 1.0 - lieS * 0.46)
        let collarTilt = physics.headTilt.value * 0.55 + physics.bodyTilt.value * 0.45

        drawAccessoryGraphic(
            in: ctx,
            accessory: acc,
            center: collarCenter,
            neckHalfW: neckHalfW,
            tilt: collarTilt,
            sway: sway,
            jiggleY: jiggleY,
            tailScaleY: tailScaleY,
            isFlipped: isFlipped,
            lieS: lieS
        )
    }

    static func drawAccessoryGraphic(
        in ctx: CGContext,
        accessory: CatAccessory,
        center: CGPoint,
        neckHalfW: CGFloat,
        tilt: CGFloat,
        sway: CGFloat,
        jiggleY: CGFloat,
        tailScaleY: CGFloat,
        isFlipped: Bool,
        lieS: CGFloat = 0.0
    ) {
        guard accessory != .none else { return }

        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y + jiggleY * 0.45)
        ctx.rotate(by: tilt)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        switch accessory {
        case .none:
            break

        case .fuScarfCollar:
            // 福字云肩围脖: 5-petal scalloped crimson crochet cloud collar (#C81D25 + #9E131A knit arcs),
            // cream scalloped picot border (#F5EFE6), 3 gold `福` glyphs (#F0C54A / #C48F1B shadow) on front 3 petals,
            // and 5 golden-cream beads (#DFB448) + 5 crimson silk tassels with sleep anti-clipping tuck!
            let spreadScale = max(1.0, min(1.18, neckHalfW / 41.5))
            let cloudHalfW: CGFloat = 34.0 * spreadScale
            let dropScale = max(0.56, min(1.0, tailScaleY))
            let outerTuck: CGFloat = lieS > 0.5 ? (1.0 - 0.12 * min(1.0, (lieS - 0.5) / 0.5)) : 1.0
            let tasselLen: CGFloat = 7.5 * max(0.42, 1.0 - lieS * 0.54)

            // 5 petal specs along the curved neckline arc: (centerXFrac, topY, petalRx, petalRy, angle, hasFu)
            let petals: [(xFrac: CGFloat, baseY: CGFloat, rx: CGFloat, ry: CGFloat, rot: CGFloat, hasFu: Bool)] = [
                (-0.80, -3.2, 8.6 * spreadScale, 10.6 * dropScale,  0.38, false),
                (-0.42,  0.8, 9.2 * spreadScale, 12.2 * dropScale,  0.19, true),
                ( 0.00,  2.4, 9.8 * spreadScale, 13.0 * dropScale,  0.00, true),
                ( 0.42,  0.8, 9.2 * spreadScale, 12.2 * dropScale, -0.19, true),
                ( 0.80, -3.2, 8.6 * spreadScale, 10.6 * dropScale, -0.38, false)
            ]

            // 1. Soft chest shadow beneath the 5-petal cloud collar
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 2.0)
            RGBA(0.08, 0.02, 0.02, 0.22).setFill(in: ctx)
            for p in petals {
                let px = p.xFrac * cloudHalfW
                ctx.saveGState()
                ctx.translateBy(x: px, y: p.baseY + p.ry * 0.52)
                ctx.rotate(by: p.rot)
                ctx.fillEllipse(in: CGRect(x: -p.rx, y: -p.ry * 0.62, width: p.rx * 2.0, height: p.ry * 1.24))
                ctx.restoreGState()
            }
            ctx.restoreGState()

            // 2. Curved crimson crocheted neckband hugging the collar (adapts cleanly to wide necks!)
            let band = CGMutablePath()
            band.move(to: CGPoint(x: -neckHalfW * 0.96, y: -8.6))
            band.addQuadCurve(to: CGPoint(x: neckHalfW * 0.96, y: -8.6), control: CGPoint(x: 0, y: 3.4))
            band.addQuadCurve(to: CGPoint(x: neckHalfW * 0.94, y: -2.4), control: CGPoint(x: neckHalfW * 1.02, y: -5.6))
            band.addQuadCurve(to: CGPoint(x: -neckHalfW * 0.94, y: -2.4), control: CGPoint(x: 0, y: 10.2))
            band.addQuadCurve(to: CGPoint(x: -neckHalfW * 0.96, y: -8.6), control: CGPoint(x: -neckHalfW * 1.02, y: -5.6))
            band.closeSubpath()

            RGBA.hex(0xC81D25).setFill(in: ctx)
            ctx.addPath(band)
            ctx.fillPath()
            RGBA.hex(0x9E131A, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(1.10)
            ctx.addPath(band)
            ctx.strokePath()

            // Cream crochet edge piping along the upper collar neckline
            RGBA.hex(0xF5EFE6, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.move(to: CGPoint(x: -neckHalfW * 0.92, y: -8.2))
            ctx.addQuadCurve(to: CGPoint(x: neckHalfW * 0.92, y: -8.2), control: CGPoint(x: 0, y: 3.6))
            ctx.strokePath()

            // 3. Five overlapping scalloped crimson crochet cloud petals (outer -> mid -> center so front petals layer cleanly!)
            let drawOrder = [0, 4, 1, 3, 2]
            for idx in drawOrder {
                let p = petals[idx]
                let px = p.xFrac * cloudHalfW
                let py = p.baseY
                let prx = p.rx
                let pry = p.ry

                ctx.saveGState()
                ctx.translateBy(x: px, y: py)
                ctx.rotate(by: p.rot)

                // Scalloped cloud-petal silhouette
                let petal = CGMutablePath()
                petal.move(to: CGPoint(x: -prx * 0.94, y: -1.6))
                petal.addCurve(
                    to: CGPoint(x: -prx * 0.44, y: pry * 0.98),
                    control1: CGPoint(x: -prx * 1.12, y: pry * 0.45),
                    control2: CGPoint(x: -prx * 0.88, y: pry * 0.95)
                )
                petal.addQuadCurve(
                    to: CGPoint(x: prx * 0.44, y: pry * 0.98),
                    control: CGPoint(x: 0, y: pry * 1.24)
                )
                petal.addCurve(
                    to: CGPoint(x: prx * 0.94, y: -1.6),
                    control1: CGPoint(x: prx * 0.88, y: pry * 0.95),
                    control2: CGPoint(x: prx * 1.12, y: pry * 0.45)
                )
                petal.closeSubpath()

                // Cream scalloped picot border (#F5EFE6) peeking around the lower petal rim!
                ctx.saveGState()
                RGBA.hex(0xF5EFE6, 0.96).setStroke(in: ctx)
                ctx.setLineWidth(2.65)
                ctx.addPath(petal)
                ctx.strokePath()
                // Tiny picot lace dots along lower scallop rim
                RGBA.hex(0xF5EFE6, 0.96).setFill(in: ctx)
                for k in -2...2 {
                    let ang = CGFloat(k) * 0.34 + .pi * 0.5
                    let dotX = cos(ang) * prx * 0.98
                    let dotY = sin(ang) * pry * 1.06
                    ctx.fillEllipse(in: CGRect(x: dotX - 1.25, y: dotY - 1.25, width: 2.5, height: 2.5))
                }
                ctx.restoreGState()

                // Rich crimson crochet fill (#C81D25)
                RGBA.hex(0xC81D25).setFill(in: ctx)
                ctx.addPath(petal)
                ctx.fillPath()

                // Subtle #9E131A concentric crochet knit arc texture clipped inside petal
                ctx.saveGState()
                ctx.addPath(petal)
                ctx.clip()
                RGBA.hex(0x9E131A, 0.72).setStroke(in: ctx)
                ctx.setLineWidth(1.0)
                for row in 1...3 {
                    let rFrac = CGFloat(row) * 0.28
                    let arcY = pry * rFrac
                    ctx.move(to: CGPoint(x: -prx * 0.92, y: arcY - 2.0))
                    ctx.addQuadCurve(to: CGPoint(x: prx * 0.92, y: arcY - 2.0), control: CGPoint(x: 0, y: arcY + 3.0))
                }
                ctx.strokePath()
                ctx.restoreGState()

                // Subtle inner shadow outline so overlapping petals separate crisply
                RGBA.hex(0x9E131A, 0.82).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.addPath(petal)
                ctx.strokePath()

                // 4. Delicate gold `福` glyph (#F0C54A with #C48F1B soft shadow) centered on the front 3 petals!
                if p.hasFu {
                    ctx.saveGState()
                    ctx.translateBy(x: 0, y: pry * 0.52)
                    if isFlipped {
                        ctx.scaleBy(x: -1, y: 1)
                    }
                    let fuShadow = cachedTextLine("福", styleID: 9)
                    let fuGold = cachedTextLine("福", styleID: 8)
                    drawCenteredTextLine(fuShadow, in: ctx, centerX: 0.45, centerY: 0.55)
                    drawCenteredTextLine(fuGold, in: ctx, centerX: 0.0, centerY: 0.0)
                    ctx.restoreGState()
                }
                ctx.restoreGState()
            }

            // 5. Five golden-cream beads (#DFB448) + 5 crimson silk tassels hanging below petal tips
            //    (outer tassels tuck inward 12% when lieS > 0.5 so ZERO keyboard/desk clipping during sleep!)
            for (idx, p) in petals.enumerated() {
                let isOuter = (idx == 0 || idx == 4)
                let xTuck: CGFloat = isOuter ? outerTuck : (1.0 - (1.0 - outerTuck) * 0.35)
                let tipBaseX = p.xFrac * cloudHalfW * xTuck
                let tipBaseY = p.baseY + p.ry * 1.12
                let localSway = sway * (1.0 + abs(p.xFrac) * 0.35)

                ctx.saveGState()
                ctx.translateBy(x: tipBaseX, y: tipBaseY)
                ctx.rotate(by: localSway)

                // Golden-cream bead (#DFB448) with highlight
                let beadR: CGFloat = 1.95
                RGBA.hex(0xA87C1F, 0.85).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -beadR - 0.3, y: -0.2, width: (beadR + 0.3) * 2.0, height: (beadR + 0.3) * 2.0))
                RGBA.hex(0xDFB448).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -beadR, y: 0.0, width: beadR * 2.0, height: beadR * 2.0))
                RGBA.hex(0xFFF3BF, 0.85).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -0.9, y: 0.5, width: 1.2, height: 1.2))

                // Crimson silk tassel strands hanging cleanly below the bead
                let topY: CGFloat = beadR * 1.9
                let botY: CGFloat = topY + tasselLen
                let fanW: CGFloat = 2.15
                let tasselBody = CGMutablePath()
                tasselBody.move(to: CGPoint(x: -0.85, y: topY))
                tasselBody.addLine(to: CGPoint(x: 0.85, y: topY))
                tasselBody.addLine(to: CGPoint(x: fanW, y: botY))
                tasselBody.addQuadCurve(to: CGPoint(x: -fanW, y: botY), control: CGPoint(x: 0, y: botY + 1.1))
                tasselBody.closeSubpath()

                RGBA.hex(0xC81D25).setFill(in: ctx)
                ctx.addPath(tasselBody)
                ctx.fillPath()

                // Delicate dark crimson silk thread texture lines
                RGBA.hex(0x9E131A, 0.82).setStroke(in: ctx)
                ctx.setLineWidth(0.68)
                for sdx: CGFloat in [-1.1, 0.0, 1.1] {
                    ctx.move(to: CGPoint(x: sdx * 0.45, y: topY + 0.4))
                    ctx.addLine(to: CGPoint(x: sdx, y: botY + 0.2))
                }
                ctx.strokePath()
                ctx.restoreGState()
            }

        case .luckyRedScarf:
            // 1. 招财红围脖 (Photo 3 exact match!): Chunky crimson knitted wrap + viewer-left ribbed scarf tail + golden cloud-bordered vertical `招财` badge!
            let tailW: CGFloat = 21.6
            let tailH: CGFloat = 27.5 * tailScaleY

            // 1a. Hanging ribbed red scarf tail angled toward viewer-left (Photo 3!)
            ctx.saveGState()
            ctx.translateBy(x: -3.2, y: 5.2 + jiggleY * 0.25)
            ctx.rotate(by: 0.22 + sway) // Rotates bottom toward viewer-left (-x)!

            // Soft chest shadow under scarf tail
            RGBA(0.08, 0.02, 0.02, 0.24).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -tailW * 0.52 + 1.0, y: 2.0, width: tailW * 1.04, height: tailH + 2.5))

            let tailPath = CGMutablePath()
            tailPath.move(to: CGPoint(x: -tailW * 0.46, y: 0))
            tailPath.addLine(to: CGPoint(x: tailW * 0.46, y: 0))
            tailPath.addQuadCurve(to: CGPoint(x: tailW * 0.52, y: tailH - 2.6), control: CGPoint(x: tailW * 0.52, y: tailH * 0.52))
            // Cozy scalloped ribbed knit bottom hem (4 knit ribs!)
            let hemSegs = 4
            for k in 0..<hemSegs {
                let u0 = CGFloat(k) / CGFloat(hemSegs)
                let u1 = CGFloat(k + 1) / CGFloat(hemSegs)
                let x1 = tailW * 0.52 - u1 * (tailW * 1.04)
                let xm = tailW * 0.52 - (u0 + u1) * 0.5 * (tailW * 1.04)
                tailPath.addQuadCurve(to: CGPoint(x: x1, y: tailH - 2.6), control: CGPoint(x: xm, y: tailH + 1.6))
            }
            tailPath.addQuadCurve(to: CGPoint(x: -tailW * 0.46, y: 0), control: CGPoint(x: -tailW * 0.52, y: tailH * 0.52))
            tailPath.closeSubpath()

            RGBA.hex(0xBE1E26).setFill(in: ctx)
            ctx.addPath(tailPath)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(tailPath)
            ctx.clip()
            // Lengthwise knit rib valleys (#9B141C) & warm yarn ridge highlights (#D93840)
            for rxOff: CGFloat in [-7.6, -3.8, 0.0, 3.8, 7.6] {
                RGBA.hex(0x9B141C, 0.88).setStroke(in: ctx)
                ctx.setLineWidth(1.65)
                ctx.move(to: CGPoint(x: rxOff * 0.92, y: 1.5))
                ctx.addLine(to: CGPoint(x: rxOff, y: tailH - 1.2))
                ctx.strokePath()

                RGBA.hex(0xD93840, 0.52).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.move(to: CGPoint(x: (rxOff + 1.5) * 0.92, y: 1.5))
                ctx.addLine(to: CGPoint(x: rxOff + 1.5, y: tailH - 1.5))
                ctx.strokePath()
            }
            ctx.restoreGState()

            RGBA.hex(0x8C1118, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.addPath(tailPath)
            ctx.strokePath()
            ctx.restoreGState()

            // 1b. Chunky cozy crimson-red knitted neck wrap (#BE1E26 base, #8C1118 shadow rim)
            let wrap = CGMutablePath()
            wrap.move(to: CGPoint(x: -neckHalfW, y: -9.8))
            wrap.addQuadCurve(to: CGPoint(x: neckHalfW, y: -9.8), control: CGPoint(x: 0, y: 2.2))
            wrap.addQuadCurve(to: CGPoint(x: neckHalfW + 1.6, y: -0.2), control: CGPoint(x: neckHalfW + 3.4, y: -5.2))
            wrap.addQuadCurve(to: CGPoint(x: -(neckHalfW + 1.6), y: -0.2), control: CGPoint(x: 0, y: 16.5))
            wrap.addQuadCurve(to: CGPoint(x: -neckHalfW, y: -9.8), control: CGPoint(x: -(neckHalfW + 3.4), y: -5.2))
            wrap.closeSubpath()

            // Underside neck wrap shadow
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 2.0)
            RGBA(0.08, 0.02, 0.02, 0.22).setFill(in: ctx)
            ctx.addPath(wrap)
            ctx.fillPath()
            ctx.restoreGState()

            RGBA.hex(0xBE1E26).setFill(in: ctx)
            ctx.addPath(wrap)
            ctx.fillPath()

            // Vertical knit rib strokes (#9B141C + #D93840) spaced along the curved collar wrap
            ctx.saveGState()
            ctx.addPath(wrap)
            ctx.clip()
            let ribCount = 13
            for i in 0..<ribCount {
                let u = CGFloat(i) / CGFloat(ribCount - 1) // 0 .. 1
                let x = -neckHalfW + u * (neckHalfW * 2.0)
                let midFactor = 1.0 - pow((u - 0.5) * 2.0, 2)
                let yTop = -9.8 + midFactor * 6.0
                let yBot = -0.2 + midFactor * 8.4
                let tiltX = (0.5 - u) * 3.0

                RGBA.hex(0x9B141C, 0.86).setStroke(in: ctx)
                ctx.setLineWidth(1.75)
                ctx.move(to: CGPoint(x: x + tiltX, y: yTop - 1.5))
                ctx.addLine(to: CGPoint(x: x - tiltX, y: yBot + 1.5))
                ctx.strokePath()

                RGBA.hex(0xD93840, 0.48).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.move(to: CGPoint(x: x + 1.8 + tiltX, y: yTop - 1.5))
                ctx.addLine(to: CGPoint(x: x + 1.8 - tiltX, y: yBot + 1.5))
                ctx.strokePath()
            }
            ctx.restoreGState()

            RGBA.hex(0x8C1118, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.30)
            ctx.addPath(wrap)
            ctx.strokePath()

            // 1c. Vertical crimson-red badge with golden cloud-corner border (#ECC765) & upright gold `招` over `财` on overlap knot!
            ctx.saveGState()
            ctx.translateBy(x: 4.4, y: 7.4 + jiggleY * 0.20)
            ctx.rotate(by: -0.14 + sway * 0.35)

            let bw: CGFloat = 13.8
            let bh: CGFloat = 22.8
            let plaqueRect = CGRect(x: -bw * 0.5, y: -bh * 0.5, width: bw, height: bh)
            let plaqueOuter = CGPath(roundedRect: plaqueRect, cornerWidth: 3.6, cornerHeight: 3.6, transform: nil)

            RGBA.hex(0xB3161E).setFill(in: ctx)
            ctx.addPath(plaqueOuter)
            ctx.fillPath()
            RGBA.hex(0x780B11, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.addPath(plaqueOuter)
            ctx.strokePath()

            // Golden cloud-corner auspicious border (#ECC765) matching Photo 3!
            let ir = plaqueRect.insetBy(dx: 1.55, dy: 1.55)
            let cw: CGFloat = 2.3
            let cloudFrame = CGMutablePath()
            cloudFrame.move(to: CGPoint(x: ir.minX + cw, y: ir.minY))
            cloudFrame.addLine(to: CGPoint(x: ir.maxX - cw, y: ir.minY))
            cloudFrame.addQuadCurve(to: CGPoint(x: ir.maxX, y: ir.minY + cw), control: CGPoint(x: ir.maxX - cw * 0.25, y: ir.minY + cw * 0.25))
            cloudFrame.addLine(to: CGPoint(x: ir.maxX, y: ir.maxY - cw))
            cloudFrame.addQuadCurve(to: CGPoint(x: ir.maxX - cw, y: ir.maxY), control: CGPoint(x: ir.maxX - cw * 0.25, y: ir.maxY - cw * 0.25))
            cloudFrame.addLine(to: CGPoint(x: ir.minX + cw, y: ir.maxY))
            cloudFrame.addQuadCurve(to: CGPoint(x: ir.minX, y: ir.maxY - cw), control: CGPoint(x: ir.minX + cw * 0.25, y: ir.maxY - cw * 0.25))
            cloudFrame.addLine(to: CGPoint(x: ir.minX, y: ir.minY + cw))
            cloudFrame.addQuadCurve(to: CGPoint(x: ir.minX + cw, y: ir.minY), control: CGPoint(x: ir.minX + cw * 0.25, y: ir.minY + cw * 0.25))
            cloudFrame.closeSubpath()

            RGBA.hex(0xECC765).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(cloudFrame)
            ctx.strokePath()

            // Tiny golden ruyi cloud motif at bottom center of badge (Photo 3 detail!)
            RGBA.hex(0xECC765).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.8, y: ir.maxY - 2.3, width: 3.6, height: 1.8))

            // Crisp upright gold vertical text `招` over `财` (counter-mirrored if isFlipped so glyphs are NEVER backwards!)
            ctx.saveGState()
            if isFlipped {
                ctx.scaleBy(x: -1, y: 1)
            }
            let zhaoShadow = cachedTextLine("招", styleID: 7)
            let caiShadow  = cachedTextLine("财", styleID: 7)
            let zhaoGold   = cachedTextLine("招", styleID: 6)
            let caiGold    = cachedTextLine("财", styleID: 6)

            drawCenteredTextLine(zhaoShadow, in: ctx, centerX: 0.3, centerY: -4.5 + 0.5)
            drawCenteredTextLine(caiShadow,  in: ctx, centerX: 0.3, centerY:  3.8 + 0.5)
            drawCenteredTextLine(zhaoGold,   in: ctx, centerX: 0.0, centerY: -4.5)
            drawCenteredTextLine(caiGold,    in: ctx, centerX: 0.0, centerY:  3.8)
            ctx.restoreGState()

            ctx.restoreGState()

        case .plaidScarf:
            // 2. 英伦格纹围巾: Warm camel/cream/red check wool scarf + yarn fringe!
            let tailW: CGFloat = 19.5
            let tailH: CGFloat = 24.5 * tailScaleY

            // 2a. Draped tartan scarf tail with yarn fringe tassels
            ctx.saveGState()
            ctx.translateBy(x: 5.5, y: 5.0 + jiggleY * 0.22)
            ctx.rotate(by: -0.15 + sway)

            // Fringe tassels along bottom hem
            for idx in 0..<6 {
                let fx = -tailW * 0.42 + CGFloat(idx) * (tailW * 0.84 / 5.0)
                (idx % 2 == 0 ? RGBA.hex(0xD8B485) : RGBA.hex(0xF5EFE4)).setStroke(in: ctx)
                ctx.setLineWidth(1.5)
                ctx.move(to: CGPoint(x: fx, y: tailH - 1.0))
                ctx.addLine(to: CGPoint(x: fx + (idx % 2 == 0 ? -0.5 : 0.5), y: tailH + 4.4))
                ctx.strokePath()
            }

            let tailRect = CGRect(x: -tailW * 0.5, y: 0, width: tailW, height: tailH)
            let tailPath = CGPath(roundedRect: tailRect, cornerWidth: 3.5, cornerHeight: 3.5, transform: nil)
            RGBA.hex(0xC89F6D).setFill(in: ctx)
            ctx.addPath(tailPath)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(tailPath)
            ctx.clip()
            // Cream & charcoal & red check stripes on tail
            RGBA.hex(0xF6F0E4, 0.58).setStroke(in: ctx)
            ctx.setLineWidth(3.2)
            ctx.move(to: CGPoint(x: -3.2, y: -2)); ctx.addLine(to: CGPoint(x: -3.2, y: tailH + 2))
            ctx.move(to: CGPoint(x: -12, y: tailH * 0.42)); ctx.addLine(to: CGPoint(x: 12, y: tailH * 0.42))
            ctx.strokePath()

            RGBA.hex(0x2B231C, 0.58).setStroke(in: ctx)
            ctx.setLineWidth(1.3)
            for dx: CGFloat in [-6.8, 3.8] {
                ctx.move(to: CGPoint(x: dx, y: -2)); ctx.addLine(to: CGPoint(x: dx, y: tailH + 2))
            }
            for dy: CGFloat in [tailH * 0.24, tailH * 0.74] {
                ctx.move(to: CGPoint(x: -12, y: dy)); ctx.addLine(to: CGPoint(x: 12, y: dy))
            }
            ctx.strokePath()

            RGBA.hex(0xC92A2A, 0.68).setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            ctx.move(to: CGPoint(x: 0.4, y: -2)); ctx.addLine(to: CGPoint(x: 0.4, y: tailH + 2))
            ctx.move(to: CGPoint(x: -12, y: tailH * 0.58)); ctx.addLine(to: CGPoint(x: 12, y: tailH * 0.58))
            ctx.strokePath()
            ctx.restoreGState()

            RGBA.hex(0x7D5B34, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(tailPath)
            ctx.strokePath()
            ctx.restoreGState()

            // 2b. Folded camel tartan neck wrap
            let wrap = CGMutablePath()
            wrap.move(to: CGPoint(x: -neckHalfW, y: -9.2))
            wrap.addQuadCurve(to: CGPoint(x: neckHalfW, y: -9.2), control: CGPoint(x: 0, y: 2.0))
            wrap.addQuadCurve(to: CGPoint(x: neckHalfW + 1.2, y: -0.8), control: CGPoint(x: neckHalfW + 2.8, y: -5.0))
            wrap.addQuadCurve(to: CGPoint(x: -(neckHalfW + 1.2), y: -0.8), control: CGPoint(x: 0, y: 15.2))
            wrap.addQuadCurve(to: CGPoint(x: -neckHalfW, y: -9.2), control: CGPoint(x: -(neckHalfW + 2.8), y: -5.0))
            wrap.closeSubpath()

            RGBA.hex(0xC89F6D).setFill(in: ctx)
            ctx.addPath(wrap)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(wrap)
            ctx.clip()
            // Horizontal curved cream & red tartan weave along collar
            RGBA.hex(0xF6F0E4, 0.55).setStroke(in: ctx)
            ctx.setLineWidth(2.8)
            ctx.move(to: CGPoint(x: -neckHalfW - 4, y: -5.2))
            ctx.addQuadCurve(to: CGPoint(x: neckHalfW + 4, y: -5.2), control: CGPoint(x: 0, y: 8.4))
            ctx.strokePath()

            RGBA.hex(0x2B231C, 0.56).setStroke(in: ctx)
            ctx.setLineWidth(1.3)
            for xTick: CGFloat in [-30, -18, -6, 6, 18, 30] {
                ctx.move(to: CGPoint(x: xTick, y: -14))
                ctx.addLine(to: CGPoint(x: xTick, y: 18))
            }
            ctx.strokePath()

            RGBA.hex(0xC92A2A, 0.68).setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            for xRed: CGFloat in [-24, 0, 24] {
                ctx.move(to: CGPoint(x: xRed, y: -14))
                ctx.addLine(to: CGPoint(x: xRed, y: 18))
            }
            ctx.move(to: CGPoint(x: -neckHalfW - 4, y: -2.8))
            ctx.addQuadCurve(to: CGPoint(x: neckHalfW + 4, y: -2.8), control: CGPoint(x: 0, y: 11.2))
            ctx.strokePath()
            ctx.restoreGState()

            RGBA.hex(0x7D5B34, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.2)
            ctx.addPath(wrap)
            ctx.strokePath()

        case .sageKnitBib:
            // 3. 奶油绿花边围兜: Scalloped pastel sage-green crochet ruff + cream lace edge + 2 cute cream pom-poms!
            let spanW = neckHalfW * 0.98
            let petalCount = 7
            let bib = CGMutablePath()
            bib.move(to: CGPoint(x: -spanW, y: -8.5))
            bib.addQuadCurve(to: CGPoint(x: spanW, y: -8.5), control: CGPoint(x: 0, y: 2.2))

            // 7 plump crochet scallops sweeping from right to left around the chest!
            for k in 0..<petalCount {
                let u0 = CGFloat(k) / CGFloat(petalCount)
                let u1 = CGFloat(k + 1) / CGFloat(petalCount)
                let um = (u0 + u1) * 0.5
                let x1 = spanW - u1 * (spanW * 2.0)
                let xm = spanW - um * (spanW * 2.0)
                let arch1 = 1.0 - pow((u1 - 0.5) * 2.0, 2)
                let archM = 1.0 - pow((um - 0.5) * 2.0, 2)
                let y1 = -3.5 + arch1 * 12.0
                let ym =  2.8 + archM * 14.5
                bib.addQuadCurve(to: CGPoint(x: x1, y: y1), control: CGPoint(x: xm, y: ym))
            }
            bib.closeSubpath()

            // Soft chest drop shadow
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 1.8)
            RGBA(0.06, 0.08, 0.07, 0.18).setFill(in: ctx)
            ctx.addPath(bib)
            ctx.fillPath()
            ctx.restoreGState()

            RGBA.hex(0xA6CCB0).setFill(in: ctx)
            ctx.addPath(bib)
            ctx.fillPath()

            // Delicate cream crochet lace edge + sage stitch lines
            RGBA.hex(0xFAF6EC, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(2.1)
            ctx.addPath(bib)
            ctx.strokePath()

            RGBA.hex(0x638C70, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.addPath(bib)
            ctx.strokePath()

            // Upper knitted neck band
            let band = CGMutablePath()
            band.move(to: CGPoint(x: -spanW, y: -8.2))
            band.addQuadCurve(to: CGPoint(x: spanW, y: -8.2), control: CGPoint(x: 0, y: 2.8))
            RGBA.hex(0x7DA88B).setStroke(in: ctx)
            ctx.setLineWidth(3.2)
            ctx.addPath(band)
            ctx.strokePath()

            // Center cream yarn tie cords + 2 fluffy cream pom-pom balls!
            ctx.saveGState()
            ctx.translateBy(x: 0, y: -1.0)
            ctx.rotate(by: sway * 1.1)
            RGBA.hex(0xD8CEBA, 0.95).setStroke(in: ctx)
            ctx.setLineWidth(1.35)
            ctx.move(to: .zero); ctx.addQuadCurve(to: CGPoint(x: -5.2, y: 12.5 * tailScaleY), control: CGPoint(x: -3.2, y: 6.0))
            ctx.move(to: .zero); ctx.addQuadCurve(to: CGPoint(x:  5.2, y: 13.5 * tailScaleY), control: CGPoint(x:  3.2, y: 6.5))
            ctx.strokePath()

            for (px, py): (CGFloat, CGFloat) in [(-5.4, 13.2 * tailScaleY), (5.4, 14.2 * tailScaleY)] {
                let pr: CGFloat = 4.1
                RGBA.hex(0xFAF6EC).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2))
                RGBA.hex(0xC2B7A1, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.strokeEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2))
            }
            // Tiny cream knot bow at top of cords
            RGBA.hex(0xFAF6EC).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -2.2, y: -1.8, width: 4.4, height: 3.2))
            ctx.restoreGState()

        case .goldBellCollar:
            // 4. 金铃铛红项圈: Crisp vermilion-red collar strap (#C92A2A) + gleaming 3D golden jingle bell!
            let strapW = neckHalfW * 0.94
            let strap = CGMutablePath()
            strap.move(to: CGPoint(x: -strapW, y: -8.6))
            strap.addQuadCurve(to: CGPoint(x: strapW, y: -8.6), control: CGPoint(x: 0, y: 5.2))

            RGBA.hex(0x821313, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(7.2)
            ctx.addPath(strap)
            ctx.strokePath()

            RGBA.hex(0xC92A2A).setStroke(in: ctx)
            ctx.setLineWidth(5.2)
            ctx.addPath(strap)
            ctx.strokePath()

            RGBA.hex(0xEC5B5B, 0.65).setStroke(in: ctx)
            ctx.setLineWidth(1.4)
            ctx.move(to: CGPoint(x: -strapW * 0.88, y: -8.8))
            ctx.addQuadCurve(to: CGPoint(x: strapW * 0.88, y: -8.8), control: CGPoint(x: 0, y: 3.6))
            ctx.strokePath()

            // Gleaming 3D golden jingle bell centered under chin, swinging with sway & jiggle!
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 0.2)
            ctx.rotate(by: sway * 1.65)

            // Golden top suspension loop
            RGBA.hex(0xD99B26).setStroke(in: ctx)
            ctx.setLineWidth(1.8)
            ctx.strokeEllipse(in: CGRect(x: -2.2, y: -1.2, width: 4.4, height: 4.0))

            let bellR: CGFloat = 7.4
            let bellCenter = CGPoint(x: 0, y: 8.4)
            let bellRect = CGRect(x: bellCenter.x - bellR, y: bellCenter.y - bellR, width: bellR * 2.0, height: bellR * 2.0)

            RGBA(0.08, 0.05, 0.02, 0.24).setFill(in: ctx)
            ctx.fillEllipse(in: bellRect.offsetBy(dx: 0, dy: 1.6))

            ctx.saveGState()
            ctx.addEllipse(in: bellRect)
            ctx.clip()
            if let grad = goldBellGradient {
                ctx.drawRadialGradient(
                    grad,
                    startCenter: CGPoint(x: -2.6, y: bellCenter.y - 2.8),
                    startRadius: 0.5,
                    endCenter: bellCenter,
                    endRadius: bellR * 1.15,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xFFE066).setFill(in: ctx)
                ctx.fill(bellRect)
            }
            ctx.restoreGState()

            // Raised equatorial gold band across middle of bell
            let eqBand = CGMutablePath()
            eqBand.move(to: CGPoint(x: -bellR - 0.5, y: bellCenter.y - 0.8))
            eqBand.addQuadCurve(to: CGPoint(x: bellR + 0.5, y: bellCenter.y - 0.8), control: CGPoint(x: 0, y: bellCenter.y + 1.4))
            RGBA.hex(0x8A5608, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            ctx.addPath(eqBand)
            ctx.strokePath()
            RGBA.hex(0xFFEA8A).setStroke(in: ctx)
            ctx.setLineWidth(1.3)
            ctx.addPath(eqBand)
            ctx.strokePath()

            RGBA.hex(0x8A5608, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            ctx.strokeEllipse(in: bellRect)

            // Dark horizontal jingle slot + round center hole!
            RGBA.hex(0x2B1B08, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.55)
            ctx.move(to: CGPoint(x: -3.8, y: bellCenter.y + 3.6))
            ctx.addLine(to: CGPoint(x:  3.8, y: bellCenter.y + 3.6))
            ctx.strokePath()
            RGBA.hex(0x2B1B08, 0.95).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.65, y: bellCenter.y + 2.0, width: 3.3, height: 3.2))

            ctx.restoreGState()

        case .pearlFlowerCollar:
            // 5. 小雏菊珍珠项圈: Lustrous 3D cream-pearl necklace + sweet white & gold daisy charm!
            let spanW = neckHalfW * 0.93
            let pearlCount = 11
            for i in 0..<pearlCount {
                let u = CGFloat(i) / CGFloat(pearlCount - 1)
                let px = -spanW + u * (spanW * 2.0)
                let mid = 1.0 - pow((u - 0.5) * 2.0, 2)
                let py = -8.4 + mid * 9.8
                let pr: CGFloat = 3.1 + mid * 0.75
                let pRect = CGRect(x: px - pr, y: py - pr, width: pr * 2.0, height: pr * 2.0)

                RGBA(0.10, 0.09, 0.08, 0.16).setFill(in: ctx)
                ctx.fillEllipse(in: pRect.offsetBy(dx: 0, dy: 1.0))

                RGBA.hex(0xFAF8F4).setFill(in: ctx)
                ctx.fillEllipse(in: pRect)
                RGBA.hex(0xC7BFB2, 0.88).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.strokeEllipse(in: pRect)
                RGBA.white.setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: px - pr * 0.45, y: py - pr * 0.50, width: pr * 0.58, height: pr * 0.50))
            }

            // Blooming white & sunny-gold daisy charm centered under chin!
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 5.6 + jiggleY * 0.25)
            ctx.rotate(by: sway * 0.9)

            RGBA(0.08, 0.08, 0.09, 0.18).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -8.2, y: -6.8, width: 16.4, height: 16.4))

            let petals = 7
            for k in 0..<petals {
                let ang = CGFloat(k) * (.pi * 2.0 / CGFloat(petals)) - .pi * 0.5
                ctx.saveGState()
                ctx.rotate(by: ang)
                let petalRect = CGRect(x: -2.6, y: -8.4, width: 5.2, height: 6.8)
                RGBA.white.setFill(in: ctx)
                ctx.fillEllipse(in: petalRect)
                RGBA.hex(0xC6CFD9, 0.85).setStroke(in: ctx)
                ctx.setLineWidth(0.8)
                ctx.strokeEllipse(in: petalRect)
                ctx.restoreGState()
            }

            let coreR: CGFloat = 3.6
            RGBA.hex(0xFFD43B).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -coreR, y: -coreR, width: coreR * 2, height: coreR * 2))
            RGBA.hex(0xD98A00, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(0.9)
            ctx.strokeEllipse(in: CGRect(x: -coreR, y: -coreR, width: coreR * 2, height: coreR * 2))
            RGBA.hex(0xFFF3BF, 0.85).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.6, y: -1.8, width: 1.6, height: 1.4))

            ctx.restoreGState()

        case .pinkBowtie:
            // 6. 粉色蝴蝶结: Soft rose-pink satin collar ribbon + plump symmetrical butterfly bow & notched tails!
            let strapW = neckHalfW * 0.94
            let ribbon = CGMutablePath()
            ribbon.move(to: CGPoint(x: -strapW, y: -8.6))
            ribbon.addQuadCurve(to: CGPoint(x: strapW, y: -8.6), control: CGPoint(x: 0, y: 4.8))

            RGBA.hex(0xBD4F6E, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(6.2)
            ctx.addPath(ribbon)
            ctx.strokePath()

            RGBA.hex(0xF48BA6).setStroke(in: ctx)
            ctx.setLineWidth(4.4)
            ctx.addPath(ribbon)
            ctx.strokePath()

            ctx.saveGState()
            ctx.translateBy(x: 0, y: 2.2 + jiggleY * 0.22)
            ctx.rotate(by: sway * 0.85)

            // Two cute V-notched ribbon tails fluttering underneath
            for sign: CGFloat in [-1, 1] {
                let tail = CGMutablePath()
                tail.move(to: CGPoint(x: sign * 1.2, y: 1.0))
                tail.addLine(to: CGPoint(x: sign * 9.8, y: 12.8 * tailScaleY))
                tail.addLine(to: CGPoint(x: sign * 6.4, y: 10.6 * tailScaleY))
                tail.addLine(to: CGPoint(x: sign * 4.2, y: 13.6 * tailScaleY))
                tail.addLine(to: CGPoint(x: sign * 0.2, y: 3.5))
                tail.closeSubpath()

                RGBA.hex(0xF0809E).setFill(in: ctx)
                ctx.addPath(tail)
                ctx.fillPath()
                RGBA.hex(0xC25270, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.addPath(tail)
                ctx.strokePath()
            }

            // Plump symmetrical butterfly bow wings (#FF9EB5 fill, #E06C88 pleats & border)
            for sign: CGFloat in [-1, 1] {
                let wing = CGMutablePath()
                wing.move(to: CGPoint(x: sign * 1.8, y: -1.4))
                wing.addCurve(
                    to: CGPoint(x: sign * 14.8, y: -5.4),
                    control1: CGPoint(x: sign * 6.5, y: -7.2),
                    control2: CGPoint(x: sign * 13.8, y: -8.4)
                )
                wing.addQuadCurve(
                    to: CGPoint(x: sign * 14.6, y: 5.4),
                    control: CGPoint(x: sign * 16.8, y: 0.0)
                )
                wing.addCurve(
                    to: CGPoint(x: sign * 1.8, y: 1.8),
                    control1: CGPoint(x: sign * 13.4, y: 8.2),
                    control2: CGPoint(x: sign * 6.5, y: 6.6)
                )
                wing.closeSubpath()

                RGBA.hex(0xFF9EB5).setFill(in: ctx)
                ctx.addPath(wing)
                ctx.fillPath()

                // Satin upper sheen
                RGBA.hex(0xFFD6E0, 0.65).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: sign * 8.6 - 3.6, y: -4.4, width: 7.2, height: 2.8))

                RGBA.hex(0xD95F7D, 0.92).setStroke(in: ctx)
                ctx.setLineWidth(1.1)
                ctx.addPath(wing)
                ctx.strokePath()

                // Inner satin pleat creases (#E06C88)
                RGBA.hex(0xE06C88, 0.88).setStroke(in: ctx)
                ctx.setLineWidth(1.05)
                ctx.move(to: CGPoint(x: sign * 3.4, y: -0.6))
                ctx.addQuadCurve(to: CGPoint(x: sign * 9.8, y: -2.0), control: CGPoint(x: sign * 6.6, y: -1.8))
                ctx.move(to: CGPoint(x: sign * 3.4, y: 0.9))
                ctx.addQuadCurve(to: CGPoint(x: sign * 9.6, y: 2.2), control: CGPoint(x: sign * 6.6, y: 2.0))
                ctx.strokePath()
            }

            // Pillowy center bow knot (#E06C88 / #FF8CA7)
            let knotRect = CGRect(x: -3.8, y: -3.6, width: 7.6, height: 7.4)
            let knotPath = CGPath(roundedRect: knotRect, cornerWidth: 2.8, cornerHeight: 2.8, transform: nil)
            RGBA.hex(0xE06C88).setFill(in: ctx)
            ctx.addPath(knotPath)
            ctx.fillPath()
            RGBA.hex(0xFFBACB, 0.55).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -2.0, y: -2.4, width: 4.0, height: 2.0))
            RGBA.hex(0xB54562, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.addPath(knotPath)
            ctx.strokePath()

            ctx.restoreGState()

        case .hollyBellCollar:
            // 7. 圣诞铃铛项圈: Braided forest-green & crimson collar strap + twin scalloped emerald holly leaves & ruby berries + swinging 3D golden sleigh bell!
            let strapW = neckHalfW * 0.94
            let strap = CGMutablePath()
            strap.move(to: CGPoint(x: -strapW, y: -8.6))
            strap.addQuadCurve(to: CGPoint(x: strapW, y: -8.6), control: CGPoint(x: 0, y: 5.2))

            // Deep pine backing outline + forest-green collar base
            RGBA.hex(0x0E2B1B, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(7.6)
            ctx.addPath(strap)
            ctx.strokePath()

            RGBA.hex(0x1E5E3A).setStroke(in: ctx)
            ctx.setLineWidth(5.4)
            ctx.addPath(strap)
            ctx.strokePath()

            // Braided crimson & champagne-gold diagonal twist segments along the collar curve
            let braidSegs = 12
            for i in 0..<braidSegs {
                let u0 = CGFloat(i) / CGFloat(braidSegs)
                let u1 = CGFloat(i + 1) / CGFloat(braidSegs)
                let uMid = (u0 + u1) * 0.5
                func qPt(_ u: CGFloat) -> CGPoint {
                    let inv = 1.0 - u
                    let x = inv * inv * (-strapW) + u * u * strapW
                    let y = inv * inv * (-8.6) + 2.0 * inv * u * 5.2 + u * u * (-8.6)
                    return CGPoint(x: x, y: y)
                }
                let pA = qPt(u0 + 0.015)
                let pB = qPt(u1 - 0.015)
                if i % 2 == 0 {
                    RGBA.hex(0xC9242E, 0.96).setStroke(in: ctx)
                    ctx.setLineWidth(3.6)
                    ctx.move(to: CGPoint(x: pA.x, y: pA.y - 0.8))
                    ctx.addLine(to: CGPoint(x: pB.x, y: pB.y + 0.8))
                    ctx.strokePath()
                } else {
                    RGBA.hex(0x328255, 0.78).setStroke(in: ctx)
                    ctx.setLineWidth(2.6)
                    ctx.move(to: CGPoint(x: pA.x, y: pA.y - 0.7))
                    ctx.addLine(to: CGPoint(x: pB.x, y: pB.y + 0.7))
                    ctx.strokePath()
                }
                // Delicate champagne-gold twist thread glint at segment joints
                let pM = qPt(uMid)
                RGBA.hex(0xE8C66A, 0.72).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.move(to: CGPoint(x: pM.x - 1.2, y: pM.y - 1.5))
                ctx.addLine(to: CGPoint(x: pM.x + 1.2, y: pM.y + 1.5))
                ctx.strokePath()
            }

            // Gleaming 3D golden sleigh bell hanging below holly clasp, swinging with sway & jiggleY!
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 1.0 + jiggleY * 0.25)
            ctx.rotate(by: sway * 1.65)

            // Golden top suspension loop
            RGBA.hex(0xD69922).setStroke(in: ctx)
            ctx.setLineWidth(1.8)
            ctx.strokeEllipse(in: CGRect(x: -2.2, y: -1.0, width: 4.4, height: 4.0))

            let bellR: CGFloat = 7.6
            let bellCenter = CGPoint(x: 0, y: 8.8)
            let bellRect = CGRect(x: bellCenter.x - bellR, y: bellCenter.y - bellR, width: bellR * 2.0, height: bellR * 2.0)

            RGBA(0.08, 0.05, 0.02, 0.24).setFill(in: ctx)
            ctx.fillEllipse(in: bellRect.offsetBy(dx: 0, dy: 1.6))

            ctx.saveGState()
            ctx.addEllipse(in: bellRect)
            ctx.clip()
            if let grad = hollyBellGradient {
                ctx.drawRadialGradient(
                    grad,
                    startCenter: CGPoint(x: -2.8, y: bellCenter.y - 3.0),
                    startRadius: 0.4,
                    endCenter: bellCenter,
                    endRadius: bellR * 1.18,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xF7C948).setFill(in: ctx)
                ctx.fill(bellRect)
            }
            ctx.restoreGState()

            // Raised equatorial gold band across middle of sleigh bell
            let eqBand = CGMutablePath()
            eqBand.move(to: CGPoint(x: -bellR - 0.5, y: bellCenter.y - 0.8))
            eqBand.addQuadCurve(to: CGPoint(x: bellR + 0.5, y: bellCenter.y - 0.8), control: CGPoint(x: 0, y: bellCenter.y + 1.5))
            RGBA.hex(0x875208, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            ctx.addPath(eqBand)
            ctx.strokePath()
            RGBA.hex(0xFFF0A6).setStroke(in: ctx)
            ctx.setLineWidth(1.3)
            ctx.addPath(eqBand)
            ctx.strokePath()

            RGBA.hex(0x875208, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            ctx.strokeEllipse(in: bellRect)

            // Crisp specular sparkle on upper-left dome
            RGBA.white.withAlpha(0.86).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -4.2, y: bellCenter.y - 4.8, width: 2.8, height: 2.0))

            // Dark horizontal acoustic slit + round bottom jingle hole
            RGBA.hex(0x2B1B08, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(1.55)
            ctx.move(to: CGPoint(x: -3.9, y: bellCenter.y + 3.7))
            ctx.addLine(to: CGPoint(x: 3.9, y: bellCenter.y + 3.7))
            ctx.strokePath()
            RGBA.hex(0x2B1B08, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.7, y: bellCenter.y + 2.0, width: 3.4, height: 3.4))
            ctx.restoreGState()

            // Central twin scalloped emerald holly leaves (#2B7A4B) + twin ruby berries (#D92638) perched at the clasp
            let claspY: CGFloat = -0.4
            for sign: CGFloat in [-1, 1] {
                ctx.saveGState()
                ctx.translateBy(x: 0, y: claspY)
                ctx.scaleBy(x: sign, y: 1.0)
                ctx.rotate(by: 0.14)

                let leaf = CGMutablePath()
                leaf.move(to: CGPoint(x: 0, y: 0))
                leaf.addQuadCurve(to: CGPoint(x: 5.0, y: -3.2), control: CGPoint(x: 2.2, y: -3.0))
                leaf.addQuadCurve(to: CGPoint(x: 11.2, y: -1.2), control: CGPoint(x: 8.0, y: -3.6))
                leaf.addQuadCurve(to: CGPoint(x: 7.2, y: 2.8), control: CGPoint(x: 9.8, y: 1.6))
                leaf.addQuadCurve(to: CGPoint(x: 0, y: 0), control: CGPoint(x: 3.8, y: 3.4))
                leaf.closeSubpath()

                RGBA.hex(0x2B7A4B).setFill(in: ctx)
                ctx.addPath(leaf)
                ctx.fillPath()
                RGBA.hex(0x164A2B, 0.92).setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.addPath(leaf)
                ctx.strokePath()

                RGBA.hex(0x63BD86, 0.72).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.move(to: CGPoint(x: 1.0, y: 0))
                ctx.addLine(to: CGPoint(x: 8.6, y: -0.6))
                ctx.strokePath()
                ctx.restoreGState()
            }
            for (bx, by): (CGFloat, CGFloat) in [(-2.2, claspY + 0.5), (2.2, claspY + 0.5)] {
                let br: CGFloat = 2.55
                let bRect = CGRect(x: bx - br, y: by - br, width: br * 2.0, height: br * 2.0)
                RGBA.hex(0xD92638).setFill(in: ctx)
                ctx.fillEllipse(in: bRect)
                RGBA.hex(0x82101B, 0.92).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.strokeEllipse(in: bRect)
                RGBA.white.withAlpha(0.88).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: bx - 1.0, y: by - 1.1, width: 1.35, height: 1.15))
            }

        case .nordicSweaterBib:
            // 8. 北欧毛衣披肩: Chunky knitted crimson shoulder sweater collar/capelet (#BA232E + #8A151E ribbed hem) with cream-white Nordic Fair-Isle diamonds & mini 6-point snowflakes (#FAF6EE)!
            let topW = neckHalfW * 0.94
            let hemW = neckHalfW * 1.02
            let capeH: CGFloat = 23.5 * tailScaleY
            let sideDropY: CGFloat = -7.8 + capeH * 0.52
            let centerHemY: CGFloat = 2.4 + capeH * 0.86

            ctx.saveGState()
            ctx.rotate(by: sway * 0.24)

            // Draped knitted capelet silhouette scaled cleanly by neckHalfW & tailScaleY
            let cape = CGMutablePath()
            cape.move(to: CGPoint(x: -topW, y: -8.6))
            cape.addQuadCurve(to: CGPoint(x: topW, y: -8.6), control: CGPoint(x: 0, y: 2.2))
            cape.addCurve(
                to: CGPoint(x: hemW, y: sideDropY),
                control1: CGPoint(x: topW + 2.8, y: -3.2),
                control2: CGPoint(x: hemW + 2.0, y: sideDropY - 4.6)
            )
            cape.addCurve(
                to: CGPoint(x: 0, y: centerHemY),
                control1: CGPoint(x: hemW * 0.68, y: centerHemY - 1.2),
                control2: CGPoint(x: hemW * 0.30, y: centerHemY + 1.2)
            )
            cape.addCurve(
                to: CGPoint(x: -hemW, y: sideDropY),
                control1: CGPoint(x: -hemW * 0.30, y: centerHemY + 1.2),
                control2: CGPoint(x: -hemW * 0.68, y: centerHemY - 1.2)
            )
            cape.addCurve(
                to: CGPoint(x: -topW, y: -8.6),
                control1: CGPoint(x: -(hemW + 2.0), y: sideDropY - 4.6),
                control2: CGPoint(x: -(topW + 2.8), y: -3.2)
            )
            cape.closeSubpath()

            // Soft cozy shadow onto chest fur
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 2.0)
            RGBA(0.08, 0.02, 0.02, 0.22).setFill(in: ctx)
            ctx.addPath(cape)
            ctx.fillPath()
            ctx.restoreGState()

            // Crimson knit body (#BA232E) with clipped Nordic Fair-Isle geometry & ribbed hem (#8A151E)
            RGBA.hex(0xBA232E).setFill(in: ctx)
            ctx.addPath(cape)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(cape)
            ctx.clip()

            // Subtle upper-chest knit warmth highlight & lower drape shadow
            RGBA.hex(0xD93842, 0.34).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -topW * 0.72, y: -4.2, width: topW * 1.44, height: capeH * 0.62))

            // Ribbed bottom hem band (#8A151E) hugging the lower edge
            let hemCurve = CGMutablePath()
            hemCurve.move(to: CGPoint(x: -(hemW + 2.0), y: sideDropY - 1.4))
            hemCurve.addQuadCurve(to: CGPoint(x: hemW + 2.0, y: sideDropY - 1.4), control: CGPoint(x: 0, y: centerHemY + 5.8))
            RGBA.hex(0x8A151E, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(5.8 * tailScaleY)
            ctx.addPath(hemCurve)
            ctx.strokePath()

            // Vertical ribbed knit stitch grooves along the bottom hem
            RGBA.hex(0x630D14, 0.72).setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            let ribCount = 13
            for i in 0...ribCount {
                let u = CGFloat(i) / CGFloat(ribCount)
                let rx = -hemW + u * (hemW * 2.0)
                let mid = 1.0 - pow((u - 0.5) * 2.0, 2)
                let ry = sideDropY + mid * (centerHemY - sideDropY) - 1.8 * tailScaleY
                ctx.move(to: CGPoint(x: rx, y: ry - 2.6 * tailScaleY))
                ctx.addLine(to: CGPoint(x: rx, y: ry + 2.8 * tailScaleY))
            }
            ctx.strokePath()

            // Pine-green Nordic divider stitch line right above the ribbed hem
            RGBA.hex(0x1E5A38, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.45)
            ctx.move(to: CGPoint(x: -(hemW + 1.0), y: sideDropY - 4.6 * tailScaleY))
            ctx.addQuadCurve(
                to: CGPoint(x: hemW + 1.0, y: sideDropY - 4.6 * tailScaleY),
                control: CGPoint(x: 0, y: centerHemY + 0.8 * tailScaleY)
            )
            ctx.strokePath()

            // Crisp cream-white (#FAF6EE) Nordic Fair-Isle motif band: alternating mini 6-point snowflakes & geometric diamonds!
            let motifCount = 5
            let motifSpan = topW * 0.78
            for i in 0..<motifCount {
                let u = CGFloat(i) / CGFloat(motifCount - 1)
                let mx = -motifSpan + u * (motifSpan * 2.0)
                let arch = 1.0 - pow((u - 0.5) * 2.0, 2)
                let my = -1.2 + arch * (10.4 * tailScaleY) + (capeH * 0.14)

                if i % 2 == 0 {
                    // Mini 6-point Nordic Fair-Isle snowflake (#FAF6EE)
                    let sr: CGFloat = 3.6 * min(1.0, 0.75 + 0.25 * tailScaleY)
                    RGBA.hex(0xFAF6EE, 0.96).setStroke(in: ctx)
                    ctx.setLineWidth(1.1)
                    for arm in 0..<3 {
                        let a = CGFloat(arm) * (.pi / 3.0)
                        let dx = cos(a) * sr
                        let dy = sin(a) * sr
                        ctx.move(to: CGPoint(x: mx - dx, y: my - dy))
                        ctx.addLine(to: CGPoint(x: mx + dx, y: my + dy))
                    }
                    ctx.strokePath()
                    RGBA.hex(0xFAF6EE).setFill(in: ctx)
                    ctx.fillEllipse(in: CGRect(x: mx - 1.1, y: my - 1.1, width: 2.2, height: 2.2))
                } else {
                    // Geometric cream Nordic Fair-Isle diamond with pine-green knit center dot
                    let dw: CGFloat = 3.5
                    let dh: CGFloat = 3.9 * min(1.0, 0.75 + 0.25 * tailScaleY)
                    let diamond = CGMutablePath()
                    diamond.move(to: CGPoint(x: mx, y: my - dh))
                    diamond.addLine(to: CGPoint(x: mx + dw, y: my))
                    diamond.addLine(to: CGPoint(x: mx, y: my + dh))
                    diamond.addLine(to: CGPoint(x: mx - dw, y: my))
                    diamond.closeSubpath()
                    RGBA.hex(0xFAF6EE, 0.96).setFill(in: ctx)
                    ctx.addPath(diamond)
                    ctx.fillPath()

                    RGBA.hex(0x1E5A38, 0.92).setFill(in: ctx)
                    ctx.fillEllipse(in: CGRect(x: mx - 1.0, y: my - 1.0, width: 2.0, height: 2.0))
                }
            }

            // Tiny cream-white knitted chevron/seed dots curving near upper neckline
            RGBA.hex(0xFAF6EE, 0.88).setFill(in: ctx)
            let dotCount = 9
            for i in 0..<dotCount {
                let u = CGFloat(i) / CGFloat(dotCount - 1)
                let dx = -(topW * 0.84) + u * (topW * 1.68)
                let arch = 1.0 - pow((u - 0.5) * 2.0, 2)
                let dy = -5.6 + arch * 9.8
                ctx.fillEllipse(in: CGRect(x: dx - 1.05, y: dy - 1.05, width: 2.1, height: 2.1))
            }

            ctx.restoreGState()

            // Crisp deep-crimson outer capelet border (#8A151E)
            RGBA.hex(0x8A151E, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.addPath(cape)
            ctx.strokePath()

            // Chunky folded knitted collar roll hugging the neck cleanly under the chin
            let collarRoll = CGMutablePath()
            collarRoll.move(to: CGPoint(x: -(topW + 0.8), y: -9.4))
            collarRoll.addQuadCurve(to: CGPoint(x: topW + 0.8, y: -9.4), control: CGPoint(x: 0, y: 2.4))
            collarRoll.addQuadCurve(to: CGPoint(x: topW + 1.6, y: -3.6), control: CGPoint(x: topW + 2.8, y: -6.5))
            collarRoll.addQuadCurve(to: CGPoint(x: -(topW + 1.6), y: -3.6), control: CGPoint(x: 0, y: 9.2))
            collarRoll.addQuadCurve(to: CGPoint(x: -(topW + 0.8), y: -9.4), control: CGPoint(x: -(topW + 2.8), y: -6.5))
            collarRoll.closeSubpath()

            RGBA.hex(0xBA232E).setFill(in: ctx)
            ctx.addPath(collarRoll)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(collarRoll)
            ctx.clip()
            RGBA.hex(0xDF424D, 0.45).setStroke(in: ctx)
            ctx.setLineWidth(1.8)
            ctx.move(to: CGPoint(x: -topW, y: -8.0))
            ctx.addQuadCurve(to: CGPoint(x: topW, y: -8.0), control: CGPoint(x: 0, y: 3.4))
            ctx.strokePath()

            // Ribbed turtleneck knit pleats
            RGBA.hex(0x8A151E, 0.72).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            for k in -5...5 {
                let u = CGFloat(k) / 5.5
                let rx = u * topW * 0.92
                let arch = 1.0 - u * u
                let ryTop = -8.8 + arch * 6.4
                ctx.move(to: CGPoint(x: rx, y: ryTop))
                ctx.addLine(to: CGPoint(x: rx, y: ryTop + 5.8))
            }
            ctx.strokePath()
            ctx.restoreGState()

            RGBA.hex(0x8A151E, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(collarRoll)
            ctx.strokePath()

            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

}

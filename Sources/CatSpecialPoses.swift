import AppKit
import CoreGraphics

extension CatRenderer {

    // MARK: - Front-Facing Long-Cat Scruff-Drag Pose

    static func drawScruffDragBuddy(
        in ctx: CGContext,
        seatX: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        scruff: CGFloat,
        isFlipped: Bool = false
    ) {
        let s = max(0, min(1, (scruff - 0.15) / 0.85))
        let stretch = s * s * (3.0 - 2.0 * s)

        let isSiamese = (coat == .siamese)
        let isExotic = (coat == .exoticMimi)
        let isChubby = (coat == .silverShaded)
        let isWuhua = (coat == .silverWuhua)
        let isNaonao = (coat == .tabbyNaonao)
        let isSlim = (coat == .tabbyMittens)
        let isYige = (coat == .chinchillaYige)
        let isDobby = (coat == .munchkinDobby)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isDevon = (coat == .devonRex)
        let drawBlackRim = (coat == .classicBlack)

        // Coat-specific dangling Long-Cat proportions
        let headW: CGFloat
        let headH: CGFloat
        let waistW: CGFloat
        let bellyW: CGFloat
        let bodyLen: CGFloat
        switch coat {
        case .chinchillaYige:
            headW = 44.2; headH = 28.4; waistW = 40.5; bellyW = 44.5; bodyLen = 76.0 + stretch * 22.0
        case .munchkinDobby:
            headW = 40.2; headH = 28.8; waistW = 35.0; bellyW = 42.0; bodyLen = 84.0 + stretch * 28.0
        case .goldenDatou:
            headW = 46.8; headH = 31.2; waistW = 43.5; bellyW = 50.5; bodyLen = 72.0 + stretch * 19.0
        case .ragdollTagore:
            headW = 43.0; headH = 29.4; waistW = 37.5; bellyW = 43.0; bodyLen = 82.0 + stretch * 25.0
        case .blueWhiteGougou:
            headW = 39.2; headH = 29.2; waistW = 30.5; bellyW = 36.8; bodyLen = 84.0 + stretch * 29.0
        case .devonRex:
            headW = 36.2; headH = 26.4; waistW = 24.8; bellyW = 31.2; bodyLen = 86.0 + stretch * 34.0
        case .exoticMimi:
            headW = 45.0; headH = 27.6; waistW = 39.2; bellyW = 46.2; bodyLen = 68.0 + stretch * 18.0
        case .silverShaded:
            headW = 42.0; headH = 31.0; waistW = 38.5; bellyW = 46.5; bodyLen = 74.0 + stretch * 22.0
        case .silverWuhua:
            headW = 40.5; headH = 30.5; waistW = 33.5; bellyW = 40.0; bodyLen = 80.0 + stretch * 28.0
        case .tabbyNaonao:
            headW = 33.8; headH = 27.4; waistW = 27.5; bellyW = 41.5; bodyLen = 82.0 + stretch * 28.0
        case .tabbyMittens:
            headW = 34.5; headH = 29.0; waistW = 24.5; bellyW = 29.5; bodyLen = 88.0 + stretch * 36.0
        case .siamese:
            headW = 36.5; headH = 29.0; waistW = 28.0; bellyW = 34.0; bodyLen = 84.0 + stretch * 28.0
        default:
            headW = 38.5; headH = 29.0; waistW = 32.0; bellyW = 38.5; bodyLen = 80.0 + stretch * 28.0
        }

        let swingAngle = max(-0.48, min(0.48, physics.scruffSwing.value * 1.15))
        let yStretch = 1.0 + max(-0.14, min(0.22, -physics.scruffSwingY.value * 0.14))
        let tailSwing = max(-1.2, min(1.2, physics.scruffTailSwing.value))
        let pivot = CGPoint(x: seatX, y: 88.0 - stretch * 10.0)
        let headY: CGFloat = 24.0
        let neckY: CGFloat = headY + headH * 0.78
        let rumpY: CGFloat = neckY + bodyLen

        // Build continuous Long-Cat head + elongated dangling torso path in pivot-local space
        let bodyPath = CGMutablePath()
        bodyPath.move(to: CGPoint(x: 0, y: headY - headH))
        // Right crown -> cheek
        bodyPath.addCurve(
            to: CGPoint(x: headW, y: headY + 4.0),
            control1: CGPoint(x: headW * (isExotic ? 0.76 : 0.68), y: headY - headH),
            control2: CGPoint(x: headW * 1.04, y: headY - headH * 0.38)
        )
        // Right cheek -> elongated waist -> rounded hanging belly/rump
        bodyPath.addCurve(
            to: CGPoint(x: bellyW, y: rumpY - 22.0),
            control1: CGPoint(x: waistW, y: neckY + bodyLen * 0.24),
            control2: CGPoint(x: bellyW * 1.06, y: rumpY - bodyLen * 0.44)
        )
        bodyPath.addCurve(
            to: CGPoint(x: 0, y: rumpY + 8.0),
            control1: CGPoint(x: bellyW * 0.94, y: rumpY + 4.0),
            control2: CGPoint(x: bellyW * 0.45, y: rumpY + 8.0)
        )
        // Left rump -> waist -> left cheek -> crown
        bodyPath.addCurve(
            to: CGPoint(x: -bellyW, y: rumpY - 22.0),
            control1: CGPoint(x: -bellyW * 0.45, y: rumpY + 8.0),
            control2: CGPoint(x: -bellyW * 0.94, y: rumpY + 4.0)
        )
        bodyPath.addCurve(
            to: CGPoint(x: -headW, y: headY + 4.0),
            control1: CGPoint(x: -bellyW * 1.06, y: rumpY - bodyLen * 0.44),
            control2: CGPoint(x: -waistW, y: neckY + bodyLen * 0.24)
        )
        bodyPath.addCurve(
            to: CGPoint(x: 0, y: headY - headH),
            control1: CGPoint(x: -headW * 1.04, y: headY - headH * 0.38),
            control2: CGPoint(x: -headW * (isExotic ? 0.76 : 0.68), y: headY - headH)
        )
        bodyPath.closeSubpath()

        // Dangling tail curve behind rump driven by scruffTailSwing + lazy sway
        // Longhair breeds sweep visibly out beside the rump so their wide feathered squirrel-plume tail reads clearly even at rest!
        let tWag = sin(physics.tailPhase * 1.1) * 5.0 + tailSwing * 30.0
        let tailSide: CGFloat = physics.mirrorTail ? -1.0 : 1.0
        let plumeOut: CGFloat = (isYige || isTagore) ? 24.0 : 0.0
        let tailRoot = CGPoint(x: tailSide * (6.0 + plumeOut * 0.25), y: rumpY - 2.0)
        let tailC1 = CGPoint(x: tailRoot.x + tWag * 0.55 + tailSide * (plumeOut * 0.85), y: rumpY + 24.0)
        let tailC2 = CGPoint(x: tailRoot.x + tWag * 1.10 + tailSide * (12.0 + plumeOut * 1.25), y: rumpY + 42.0)
        let tailTip = CGPoint(x: tailRoot.x + tWag * 1.35 + tailSide * (8.0 + plumeOut * 1.05), y: rumpY + 54.0)
        let tailW: CGFloat
        switch coat {
        case .chinchillaYige: tailW = 15.6
        case .ragdollTagore:  tailW = 14.6
        case .goldenDatou:    tailW = 14.0
        case .exoticMimi:     tailW = 13.8
        case .silverShaded:    tailW = 12.5
        case .blueWhiteGougou: tailW = 12.0
        case .silverWuhua:     tailW = 11.0
        case .munchkinDobby:  tailW = 10.6
        case .tabbyNaonao:    tailW = 9.6
        case .siamese:        tailW = 9.2
        case .devonRex:       tailW = 9.2
        case .tabbyMittens:   tailW = 9.0
        default:              tailW = 10.8
        }

        // Dangling hind legs (Dobby has adorable mini stubby hind legs anchored at rumpY + 1.5 so tiny feet clearly dangle below rump!)
        let hindSpread: CGFloat = isDevon ? 14.8 : (isDatou ? 23.0 : (isExotic ? 22.0 : (isChubby || isYige ? 21.0 : (isTagore ? 19.5 : (isDobby ? 17.5 : (isGougou ? 16.5 : (isSlim ? 14.5 : (isNaonao ? 16.5 : (isSiamese ? 15.5 : 18.0)))))))))
        let hindTopY: CGFloat = isDobby ? (rumpY + 1.5) : (rumpY - 4.0)
        let hindLen: CGFloat = isDobby
            ? (13.0 + stretch * 3.5)
            : ((isDevon ? 29.0 : (isSlim ? 30.0 : (isGougou ? 27.0 : (isExotic ? 19.5 : (isDatou ? 21.0 : (isChubby ? 22.0 : (isNaonao ? 26.0 : 25.0))))))) + stretch * (isExotic ? 5.5 : 8.0))
        let hindW: CGFloat = isDevon ? 10.6 : (isExotic ? 17.6 : (isDatou ? 17.2 : (isYige ? 16.2 : (isChubby ? 15.5 : (isDobby ? 13.6 : (isTagore ? 14.2 : (isGougou ? 12.8 : (isNaonao ? 10.8 : (isSlim ? 11.8 : 13.5)))))))))
        let hindSway = swingAngle * 14.0

        // Dangling front arms hanging softly down-inward over chest (Dobby has adorable mini stubby dwarf arms!)
        let armSpread: CGFloat = isDevon ? 19.2 : (isDatou ? 28.5 : (isExotic ? 27.5 : (isYige ? 26.8 : (isChubby ? 26.0 : (isTagore ? 24.5 : (isDobby ? 22.5 : (isGougou ? 21.0 : ((isSlim || isNaonao) ? 19.0 : (isSiamese ? 20.5 : 23.0)))))))))
        let armStartY: CGFloat = neckY + 12.0
        let armLen: CGFloat = isDobby
            ? (18.5 + stretch * 3.0)
            : ((isDevon ? 40.0 : (isSlim ? 42.0 : (isGougou ? 37.5 : (isExotic ? 28.0 : (isDatou ? 30.0 : (isChubby ? 32.0 : (isNaonao ? 36.0 : 36.0))))))) + stretch * (isExotic ? 4.5 : 6.0))
        let armSway = swingAngle * 18.0

        ctx.saveGState()
        ctx.translateBy(x: pivot.x, y: pivot.y)
        ctx.rotate(by: swingAngle)
        ctx.scaleBy(x: 1.0 / sqrt(yStretch), y: yStretch)

        // Subtle scruff pinch dimple at top of neck
        let earFold = 0.42 + 0.34 * stretch

        // Pass 1: Classic Black crisp outer white rim (zero internal seams!)
        if drawBlackRim {
            ctx.saveGState()
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)

            // Tail rim
            ctx.setLineWidth(tailW + blackOutlineWidth * 2.0)
            ctx.move(to: tailRoot)
            ctx.addCurve(to: tailTip, control1: tailC1, control2: tailC2)
            ctx.strokePath()

            // Hind legs rim
            ctx.setLineWidth(hindW + blackOutlineWidth * 2.0)
            for sign: CGFloat in [-1, 1] {
                let topPt = CGPoint(x: sign * hindSpread, y: rumpY - 4.0)
                let botPt = CGPoint(x: sign * (hindSpread + 2.0) + hindSway, y: rumpY + hindLen)
                ctx.move(to: topPt)
                ctx.addQuadCurve(to: botPt, control: CGPoint(x: sign * (hindSpread + 1.5) + hindSway * 0.4, y: rumpY + hindLen * 0.5))
            }
            ctx.strokePath()

            // Ears rim
            ctx.saveGState()
            ctx.translateBy(x: 0, y: headY)
            drawEar3D(in: ctx, isLeft: true, yawRad: 0, pitchRad: 0.08, fold: earFold, twitch: 0, coat: coat, outlineOnly: true)
            drawEar3D(in: ctx, isLeft: false, yawRad: 0, pitchRad: 0.08, fold: earFold, twitch: 0, coat: coat, outlineOnly: true)
            ctx.restoreGState()

            // Body rim
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.addPath(bodyPath)
            ctx.strokePath()
            ctx.restoreGState()
        }

        // 1. Dangling Tail
        if isYige || isTagore {
            drawLonghairPlumeTail(in: ctx, root: tailRoot, c1: tailC1, c2: tailC2, tip: tailTip, lieS: 0.0, coat: coat, outlineOnly: false)
        } else {
            ctx.saveGState()
            let scruffTailCol: RGBA = earTailRGBA(coat)
            scruffTailCol.setStroke(in: ctx)
            ctx.setLineWidth(tailW)
            ctx.setLineCap(.round)
            ctx.move(to: tailRoot)
            ctx.addCurve(to: tailTip, control1: tailC1, control2: tailC2)
            ctx.strokePath()
            if isExotic || isNaonao || isSlim || isDobby || isDatou || isGougou || isDevon {
                // Zero-clip flush rings + rounded tip cap (eliminates per-frame `copy(strokingWithWidth:)` + `ctx.clip()`)
                if isExotic || isNaonao || isSlim || isDobby {
                    (isDobby ? RGBA.hex(0x756E66, 0.72) : RGBA.hex(0x1E1915, 0.88)).setStroke(in: ctx)
                    ctx.setLineWidth(isExotic ? 4.2 : 3.5)
                    ctx.setLineCap(.butt)
                    let halfRing = tailW * 0.465
                    let rings = isExotic ? exoticMimiTailRings : (isNaonao ? naonaoTailRings : (isDobby ? dobbyTailRings : tabbyTailRings))
                    for t in rings {
                        let u = 1.0 - t
                        let p = CGPoint(
                            x: u*u*u*tailRoot.x + 3*u*u*t*tailC1.x + 3*u*t*t*tailC2.x + t*t*t*tailTip.x,
                            y: u*u*u*tailRoot.y + 3*u*u*t*tailC1.y + 3*u*t*t*tailC2.y + t*t*t*tailTip.y
                        )
                        let dx = 3*u*u*(tailC1.x-tailRoot.x) + 6*u*t*(tailC2.x-tailC1.x) + 3*t*t*(tailTip.x-tailC2.x)
                        let dy = 3*u*u*(tailC1.y-tailRoot.y) + 6*u*t*(tailC2.y-tailC1.y) + 3*t*t*(tailTip.y-tailC2.y)
                        let len = max(0.001, hypot(dx, dy))
                        let nx = -dy / len * halfRing, ny = dx / len * halfRing
                        ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                        ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
                    }
                    ctx.strokePath()
                } else if isDevon {
                    // 3 subtle wavy rex ripples along dangling cocoa-taupe whip tail!
                    RGBA.hex(0x4E3B2E, 0.30).setStroke(in: ctx)
                    ctx.setLineWidth(1.25)
                    ctx.setLineCap(.round)
                    for rt: CGFloat in [0.28, 0.52, 0.74] {
                        let u = 1.0 - rt
                        let p = CGPoint(
                            x: u*u*u*tailRoot.x + 3*u*u*rt*tailC1.x + 3*u*rt*rt*tailC2.x + rt*rt*rt*tailTip.x,
                            y: u*u*u*tailRoot.y + 3*u*u*rt*tailC1.y + 3*u*rt*rt*tailC2.y + rt*rt*rt*tailTip.y
                        )
                        let dx = 3*u*u*(tailC1.x-tailRoot.x) + 6*u*rt*(tailC2.x-tailC1.x) + 3*rt*rt*(tailTip.x-tailC2.x)
                        let dy = 3*u*u*(tailC1.y-tailRoot.y) + 6*u*rt*(tailC2.y-tailC1.y) + 3*rt*rt*(tailTip.y-tailC2.y)
                        let len = max(0.001, hypot(dx, dy))
                        let tx = dx / len, ty = dy / len
                        let nx = -ty, ny = tx
                        let hw = tailW * 0.42
                        ctx.move(to: CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
                        ctx.addCurve(
                            to: CGPoint(x: p.x + nx * hw, y: p.y + ny * hw),
                            control1: CGPoint(x: p.x - nx * (hw * 0.35) - tx * 1.4, y: p.y - ny * (hw * 0.35) - ty * 1.4),
                            control2: CGPoint(x: p.x + nx * (hw * 0.35) + tx * 1.4, y: p.y + ny * (hw * 0.35) + ty * 1.4)
                        )
                    }
                    ctx.strokePath()
                }
                let tipFill: RGBA
                let tipBackFrac: CGFloat
                if isDatou {
                    tipFill = RGBA.hex(0x1B1714, 0.98); tipBackFrac = 0.28
                } else if isGougou {
                    tipFill = RGBA.hex(0x2A2E36, 0.96); tipBackFrac = 0.22
                } else if isDobby {
                    tipFill = RGBA.hex(0x635C55, 0.84); tipBackFrac = 0.20
                } else if isDevon {
                    tipFill = RGBA.hex(0x4B382B, 0.94); tipBackFrac = 0.20
                } else {
                    tipFill = RGBA.hex(0x1E1915, 0.94); tipBackFrac = 0.22
                }
                let tdx = tailTip.x - tailC2.x
                let tdy = tailTip.y - tailC2.y
                let tLen = max(0.001, hypot(tdx, tdy))
                let backPt = CGPoint(
                    x: tailTip.x - (tdx / tLen) * (tailW * tipBackFrac),
                    y: tailTip.y - (tdy / tLen) * (tailW * tipBackFrac)
                )
                tipFill.setStroke(in: ctx)
                ctx.setLineWidth(tailW * 0.98)
                ctx.setLineCap(.round)
                ctx.move(to: backPt)
                ctx.addLine(to: tailTip)
                ctx.strokePath()
            }
            ctx.restoreGState()
        }

        // 2. Dangling Hind Legs + Cute Coat-Accurate Toe Beans
        for sign: CGFloat in [-1, 1] {
            let topPt = CGPoint(x: sign * hindSpread, y: hindTopY)
            let botPt = CGPoint(x: sign * (hindSpread + (isDobby ? 1.0 : 2.0)) + hindSway, y: hindTopY + hindLen)
            let midPt = CGPoint(x: sign * (hindSpread + 1.2) + hindSway * 0.4, y: hindTopY + hindLen * 0.5)
            ctx.saveGState()
            (isSiamese ? siamesePointRGBA : limbRGBA(coat)).setStroke(in: ctx)
            ctx.setLineWidth(hindW)
            ctx.setLineCap(.round)
            ctx.move(to: topPt)
            ctx.addQuadCurve(to: botPt, control: midPt)
            ctx.strokePath()

            // Paw tip cuff + toe beans
            let pawR = hindW * 0.54
            let pawRect = CGRect(x: botPt.x - pawR, y: botPt.y - pawR * 0.85, width: pawR * 2, height: pawR * 1.7)
            pawRGBA(coat).setFill(in: ctx)
            ctx.fillEllipse(in: pawRect)
            if isYige || isTagore || isGougou || isDevon {
                (isYige ? RGBA.hex(0xB4BECC, 0.46) : (isGougou ? RGBA.hex(0x8D94A0, 0.54) : (isDevon ? RGBA.hex(0x9E9288, 0.46) : RGBA.hex(0xA89C92, 0.50)))).setStroke(in: ctx)
                ctx.setLineWidth(1.0)
                ctx.strokeEllipse(in: pawRect)
            }
            if coat != .classicBlack && coat != .siamese {
                let padCol: RGBA
                if isExotic || isDatou {
                    padCol = RGBA.hex(0x2D231D, 0.88)
                } else if isDobby {
                    padCol = RGBA.hex(0x2B211C, 0.90)
                } else if isYige {
                    padCol = RGBA.hex(0xC67E86, 0.94)
                } else if isTagore {
                    padCol = RGBA.hex(0xF0A3B0, 0.94)
                } else if isGougou {
                    padCol = RGBA.hex(0xEAA0AC, 0.96)
                } else if isDevon {
                    padCol = RGBA.hex(0xECA2AC, 0.96)
                } else {
                    padCol = RGBA.hex(0xE8A2AB, 0.82)
                }
                let palmRect = CGRect(x: botPt.x - 2.4, y: botPt.y - 0.8, width: 4.8, height: 3.4)
                if isYige {
                    RGBA.hex(0x303336, 0.88).setFill(in: ctx)
                    ctx.fillEllipse(in: palmRect.insetBy(dx: -0.7, dy: -0.6))
                    for dx: CGFloat in [-3.1, 0, 3.1] {
                        ctx.fillEllipse(in: CGRect(x: botPt.x + dx - 1.5, y: botPt.y - 4.0, width: 3.0, height: 2.8))
                    }
                }
                padCol.setFill(in: ctx)
                ctx.fillEllipse(in: palmRect)
                for dx: CGFloat in [-3.1, 0, 3.1] {
                    ctx.fillEllipse(in: CGRect(x: botPt.x + dx - 1.1, y: botPt.y - 3.6, width: 2.2, height: 2.0))
                }
            }
            ctx.restoreGState()
        }

        // 3. Ears (slightly flattened back from scruff pickup!)
        ctx.saveGState()
        ctx.translateBy(x: 0, y: headY)
        drawEar3D(in: ctx, isLeft: true, yawRad: 0, pitchRad: 0.08, fold: earFold, twitch: 0, coat: coat)
        drawEar3D(in: ctx, isLeft: false, yawRad: 0, pitchRad: 0.08, fold: earFold, twitch: 0, coat: coat)
        ctx.restoreGState()

        // 4. Long-Cat Torso & Head Fill + Coat Markings
        ctx.saveGState()
        ctx.addPath(bodyPath)
        ctx.clip()

        if coat == .siamese {
            if let grad = siameseBodyGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: 0, y: headY - headH),
                    end: CGPoint(x: 0, y: rumpY + 8.0),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            }
            ctx.saveGState()
            ctx.translateBy(x: 0, y: headY + 3.0)
            ctx.scaleBy(x: 1.18, y: 0.86)
            if let maskGrad = siameseMaskGradient {
                ctx.drawRadialGradient(maskGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 28.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
        } else if (coat == .silverWuhua || coat == .silverShaded),
                  let grad = (coat == .silverWuhua ? wuhuaBodyGradient : silverShadedBodyGradient) {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: headY - headH),
                end: CGPoint(x: 0, y: rumpY + 8.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            // Soft snow-cream belly glow on Wuhua / Milkee
            RGBA.hex(0xFAF9F6, isWuhua ? 0.85 : 0.72).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.62, y: neckY + 8.0, width: bellyW * 1.24, height: bodyLen * 0.82))
        } else if (coat == .exoticMimi || coat == .tabbyNaonao || isYige || isDobby || isDatou || isTagore || isDevon),
                  let grad = { () -> CGGradient? in
                      switch coat {
                      case .exoticMimi:     return exoticMimiBodyGradient
                      case .tabbyNaonao:    return tabbyNaonaoBodyGradient
                      case .chinchillaYige: return chinchillaYigeBodyGradient
                      case .munchkinDobby:  return munchkinDobbyBodyGradient
                      case .goldenDatou:    return goldenDatouBodyGradient
                      case .ragdollTagore:  return ragdollTagoreBodyGradient
                      case .devonRex:       return devonRexBodyGradient
                      default:              return nil
                      }
                  }() {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: headY - headH),
                end: CGPoint(x: 0, y: rumpY + 8.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else {
            bodyRGBA(coat).setFill(in: ctx)
            ctx.fill(CGRect(x: -60, y: -40, width: 120, height: rumpY + 60))
        }

        // Coat-specific chest/belly markings so every coat stays unmistakably recognizable while dangling!
        if coat == .tabbyMittens {
            // White chest bib + dark mackerel side stripes along the noodle body
            RGBA.hex(0xF6F5F1, 0.92).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -14.0, y: neckY - 2.0, width: 28.0, height: 34.0))
            RGBA.hex(0x1D1B19, 0.78).setStroke(in: ctx)
            ctx.setLineWidth(3.2)
            ctx.setLineCap(.round)
            for idx in 0..<5 {
                let sy = neckY + 18.0 + CGFloat(idx) * (bodyLen * 0.16)
                for sign: CGFloat in [-1, 1] {
                    ctx.move(to: CGPoint(x: sign * bellyW, y: sy))
                    ctx.addQuadCurve(to: CGPoint(x: sign * 11.0, y: sy + 5.0), control: CGPoint(x: sign * 24.0, y: sy - 2.0))
                }
            }
            ctx.strokePath()
        } else if coat == .tabbyNaonao {
            // Naonao Photo 1 signature: warm apricot-gold flank fur (#D89A58) bordering a full snow-white chest & belly band + dark tabby stripes!
            RGBA.hex(0xD89A58, 0.62).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.78, y: neckY + 2.0, width: bellyW * 1.56, height: bodyLen * 0.88))
            RGBA.hex(0xFAF9F5, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.50, y: neckY - 8.0, width: bellyW * 1.00, height: bodyLen * 0.94))
            // Symmetrical white muzzle & straight white nose-bridge flame on head
            ctx.fillEllipse(in: CGRect(x: -15.5, y: headY + 4.5, width: 31.0, height: 15.5))
            ctx.fillEllipse(in: CGRect(x: -2.0, y: headY - 4.0, width: 4.0, height: 11.0))
            RGBA.hex(0x1E1A16, 0.82).setStroke(in: ctx)
            ctx.setLineWidth(3.1)
            ctx.setLineCap(.round)
            for idx in 0..<5 {
                let sy = neckY + 16.0 + CGFloat(idx) * (bodyLen * 0.16)
                for sign: CGFloat in [-1, 1] {
                    ctx.move(to: CGPoint(x: sign * bellyW, y: sy))
                    ctx.addQuadCurve(to: CGPoint(x: sign * (bellyW * 0.52), y: sy + 4.5), control: CGPoint(x: sign * (bellyW * 0.76), y: sy - 1.5))
                }
            }
            ctx.strokePath()
            // Crisp forehead M stripes
            ctx.setLineWidth(2.2)
            for dx: CGFloat in [-8.5, 0.0, 8.5] {
                ctx.move(to: CGPoint(x: dx, y: headY - headH + 4.5))
                ctx.addLine(to: CGPoint(x: dx * 0.72, y: headY - 10.5))
            }
            ctx.strokePath()
        } else if coat == .exoticMimi {
            // Mimi's warm sandy chest ruff, double bold dark necklace bands, flank stripes & forehead M!
            RGBA.hex(0xB59B7E, 0.50).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.56, y: neckY + 4.0, width: bellyW * 1.12, height: bodyLen * 0.76))
            RGBA.hex(0x211B17, 0.84).setStroke(in: ctx)
            ctx.setLineWidth(3.3)
            ctx.setLineCap(.round)
            for nyOff: CGFloat in [6.0, 16.5] {
                ctx.move(to: CGPoint(x: -26.0, y: neckY + nyOff))
                ctx.addQuadCurve(to: CGPoint(x: 26.0, y: neckY + nyOff), control: CGPoint(x: 0, y: neckY + nyOff + 6.5))
            }
            for idx in 0..<4 {
                let sy = neckY + 26.0 + CGFloat(idx) * (bodyLen * 0.17)
                for sign: CGFloat in [-1, 1] {
                    ctx.move(to: CGPoint(x: sign * bellyW, y: sy))
                    ctx.addQuadCurve(to: CGPoint(x: sign * 18.0, y: sy + 4.5), control: CGPoint(x: sign * 32.0, y: sy - 1.5))
                }
            }
            ctx.strokePath()
            ctx.setLineWidth(2.5)
            for dx: CGFloat in [-14.0, -7.0, 0.0, 7.0, 14.0] {
                ctx.move(to: CGPoint(x: dx, y: headY - headH + 4.0))
                ctx.addLine(to: CGPoint(x: dx * 0.78, y: headY - 11.0))
            }
            ctx.strokePath()
            // Plump snow-white chin puff & cream peanut whisker pads
            RGBA.hex(0xF9F7F2, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -10.5, y: headY + 9.5, width: 21.0, height: 9.2))
            RGBA.hex(0xF2EDE3, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -12.5, y: headY + 4.2, width: 12.0, height: 7.2))
            ctx.fillEllipse(in: CGRect(x: 0.5, y: headY + 4.2, width: 12.0, height: 7.2))
        } else if coat == .shorthair {
            RGBA.hex(0xF4F2EC, 0.88).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.58, y: neckY + 4.0, width: bellyW * 1.16, height: bodyLen * 0.78))
            RGBA.hex(0x5A5F62, 0.45).setStroke(in: ctx)
            ctx.setLineWidth(2.8)
            ctx.setLineCap(.round)
            for idx in 0..<4 {
                let sy = neckY + 18.0 + CGFloat(idx) * (bodyLen * 0.18)
                for sign: CGFloat in [-1, 1] {
                    ctx.move(to: CGPoint(x: sign * bellyW, y: sy))
                    ctx.addLine(to: CGPoint(x: sign * (bellyW * 0.56), y: sy + 4.0))
                }
            }
            ctx.strokePath()
        } else if coat == .orangeWhite {
            // Warm ginger crown cap & side saddle patches over cream-white belly
            RGBA.hex(0xD8AA73, 0.92).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -headW * 0.95, y: headY - headH - 6.0, width: headW * 1.9, height: headH * 0.92))
            for sign: CGFloat in [-1, 1] {
                ctx.fillEllipse(in: CGRect(x: sign > 0 ? bellyW * 0.45 : -bellyW * 1.15, y: neckY + 14.0, width: bellyW * 0.72, height: bodyLen * 0.56))
            }
        } else if coat == .silverWuhua {
            // Wuhua's signature soft silver-mist crown & delicate forehead M-stripes
            RGBA.hex(0x8D939C, 0.36).setStroke(in: ctx)
            ctx.setLineWidth(1.8)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-8.0, 0.0, 8.0] {
                ctx.move(to: CGPoint(x: dx, y: headY - headH + 5.0))
                ctx.addLine(to: CGPoint(x: dx * 0.7, y: headY - 11.0))
            }
            ctx.strokePath()
        } else if coat == .chinchillaYige {
            // Radiant pure snow-white belly, feathered lion's mane & snow-white Persian muzzle pads (ZERO grey smudge or V-strokes!)
            RGBA.hex(0xFFFFFF, 0.98).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.72, y: neckY + 2.0, width: bellyW * 1.44, height: bodyLen * 0.88))
            RGBA.hex(0xFAFBFD, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -13.5, y: headY + 5.0, width: 13.0, height: 8.2))
            ctx.fillEllipse(in: CGRect(x: 0.5, y: headY + 5.0, width: 13.0, height: 8.2))
            // Soft feathered snow-white lion's mane cascading below chin
            let scruffMane = CGMutablePath()
            scruffMane.move(to: CGPoint(x: -29.0, y: neckY - 3.0))
            scruffMane.addLine(to: CGPoint(x: 29.0, y: neckY - 3.0))
            scruffMane.addQuadCurve(to: CGPoint(x: 21.0, y: neckY + 14.5), control: CGPoint(x: 28.0, y: neckY + 8.0))
            scruffMane.addQuadCurve(to: CGPoint(x: 11.5, y: neckY + 11.0), control: CGPoint(x: 16.0, y: neckY + 13.5))
            scruffMane.addQuadCurve(to: CGPoint(x: 0.0, y: neckY + 22.0), control: CGPoint(x: 6.5, y: neckY + 18.5))
            scruffMane.addQuadCurve(to: CGPoint(x: -11.5, y: neckY + 11.0), control: CGPoint(x: -6.5, y: neckY + 18.5))
            scruffMane.addQuadCurve(to: CGPoint(x: -21.0, y: neckY + 14.5), control: CGPoint(x: -16.0, y: neckY + 13.5))
            scruffMane.addQuadCurve(to: CGPoint(x: -29.0, y: neckY - 3.0), control: CGPoint(x: -28.0, y: neckY + 8.0))
            scruffMane.closeSubpath()
            RGBA.hex(0xFFFFFF, 0.98).setFill(in: ctx)
            ctx.addPath(scruffMane)
            ctx.fillPath()
            RGBA.hex(0xC5CEDB, 0.54).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.addPath(scruffMane)
            ctx.strokePath()
        } else if coat == .munchkinDobby {
            // Dobby's lighter pale frosted silver-cream snow-white chest bib/belly, soft taupe flank bars, pale sandy nose bridge & 5-stroke forehead M!
            RGBA.hex(0xF9F8F5, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.52, y: neckY - 4.0, width: bellyW * 1.04, height: bodyLen * 0.92))
            ctx.fillEllipse(in: CGRect(x: -15.5, y: headY + 5.2, width: 31.0, height: 15.5))
            RGBA.hex(0xDDD0BE, 0.46).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -4.8, y: headY - 6.0, width: 9.6, height: 12.2))
            RGBA.hex(0x847D74, 0.60).setStroke(in: ctx)
            ctx.setLineWidth(3.0)
            ctx.setLineCap(.round)
            for idx in 0..<5 {
                let sy = neckY + 14.0 + CGFloat(idx) * (bodyLen * 0.16)
                for sign: CGFloat in [-1, 1] {
                    ctx.move(to: CGPoint(x: sign * bellyW, y: sy))
                    ctx.addQuadCurve(to: CGPoint(x: sign * (bellyW * 0.54), y: sy + 4.0), control: CGPoint(x: sign * (bellyW * 0.78), y: sy - 1.5))
                }
            }
            ctx.strokePath()
            RGBA.hex(0x7A736B, 0.66).setStroke(in: ctx)
            ctx.setLineWidth(2.1)
            for dx: CGFloat in [-12.0, -6.0, 0.0, 6.0, 12.0] {
                ctx.move(to: CGPoint(x: dx, y: headY - headH + 4.2))
                ctx.addLine(to: CGPoint(x: dx * 0.78, y: headY - 10.8))
            }
            ctx.strokePath()
        } else if coat == .goldenDatou {
            // Datou's plush vanilla-cream lower cheeks, double chin & chonky cream belly + soft golden-tipped crown!
            RGBA.hex(0xFBF8F1, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.66, y: neckY + 2.0, width: bellyW * 1.32, height: bodyLen * 0.88))
            ctx.fillEllipse(in: CGRect(x: -headW * 0.76, y: headY + 3.5, width: headW * 1.52, height: 26.0))
            RGBA.hex(0x8D7050, 0.24).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -24.0, y: headY - headH, width: 48.0, height: 15.0))
        } else if coat == .ragdollTagore {
            // Tagore: silky stepless oatmeal-to-walnut body gradient + seamless chin-to-chest milky-ivory cloud plume + feathered radial seal mask!
            RGBA.hex(0x4A3528, 0.28).setFill(in: ctx)
            ctx.fill(CGRect(x: -bellyW - 6, y: neckY + bodyLen * 0.28, width: (bellyW + 6) * 2, height: bodyLen * 0.82))
            RGBA.hex(0xF5EFE6, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW * 0.56, y: neckY + 2.0, width: bellyW * 1.12, height: bodyLen * 0.86))

            // Smooth 2.5D feathered radial seal-point mask (NO harsh geometric blocks!)
            ctx.saveGState()
            ctx.translateBy(x: 0, y: headY)
            // Layer 1: Soft forehead flame leaving frosted #EDE5DA cream temples exposed
            ctx.saveGState()
            ctx.translateBy(x: 0, y: -10.0)
            ctx.scaleBy(x: 0.76, y: 1.02)
            if let flameGrad = ragdollForeheadFlameGradient {
                ctx.drawRadialGradient(flameGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 21.5, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            // Layer 2: Wide feathered outer seal-point mask
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 1.8)
            ctx.scaleBy(x: 1.22, y: 0.84)
            if let outerGrad = ragdollMaskOuterGradient {
                ctx.drawRadialGradient(outerGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 29.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            // Layer 3: Velvety jet-charcoal nose & dark seal whisker pads
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 5.0)
            ctx.scaleBy(x: 1.02, y: 0.78)
            if let coreGrad = ragdollMaskCoreGradient {
                ctx.drawRadialGradient(coreGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 20.5, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            // Continuous chin-to-chest milky-ivory cloud plume (ZERO brown neck gap!)
            let scruffPlume = CGMutablePath()
            scruffPlume.move(to: CGPoint(x: -11.0, y: 15.8))
            scruffPlume.addQuadCurve(to: CGPoint(x: 11.0, y: 15.8), control: CGPoint(x: 0.0, y: 13.6))
            scruffPlume.addCurve(
                to: CGPoint(x: 24.5, y: 36.5),
                control1: CGPoint(x: 15.5, y: 20.5),
                control2: CGPoint(x: 25.0, y: 27.5)
            )
            scruffPlume.addQuadCurve(to: CGPoint(x: 13.5, y: 46.5), control: CGPoint(x: 22.5, y: 45.0))
            scruffPlume.addQuadCurve(to: CGPoint(x: 0.0, y: 51.5), control: CGPoint(x: 7.0, y: 51.5))
            scruffPlume.addQuadCurve(to: CGPoint(x: -13.5, y: 46.5), control: CGPoint(x: -7.0, y: 51.5))
            scruffPlume.addQuadCurve(to: CGPoint(x: -24.5, y: 36.5), control: CGPoint(x: -22.5, y: 45.0))
            scruffPlume.addCurve(
                to: CGPoint(x: -11.0, y: 15.8),
                control1: CGPoint(x: -25.0, y: 27.5),
                control2: CGPoint(x: -15.5, y: 20.5)
            )
            scruffPlume.closeSubpath()
            RGBA.hex(0xF6F1E8, 0.98).setFill(in: ctx)
            ctx.addPath(scruffPlume)
            ctx.fillPath()
            RGBA.hex(0xCBBBA8, 0.38).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.move(to: CGPoint(x: 24.5, y: 36.5))
            ctx.addQuadCurve(to: CGPoint(x: 13.5, y: 46.5), control: CGPoint(x: 22.5, y: 45.0))
            ctx.addQuadCurve(to: CGPoint(x: 0.0, y: 51.5), control: CGPoint(x: 7.0, y: 51.5))
            ctx.addQuadCurve(to: CGPoint(x: -13.5, y: 46.5), control: CGPoint(x: -7.0, y: 51.5))
            ctx.addQuadCurve(to: CGPoint(x: -24.5, y: 36.5), control: CGPoint(x: -22.5, y: 45.0))
            ctx.strokePath()
            ctx.restoreGState()
        } else if coat == .blueWhiteGougou {
            // Gougou: snow-white base + asymmetrical British slate-blue ribcage patches (high white left neck/shoulder, continuous right cape) + slate hood + narrow `开脸八字` white blaze!
            // Viewer-left lower hip/flank patch ONLY (leaves high left collar snow-white!)
            let leftHipPatch = CGMutablePath()
            leftHipPatch.move(to: CGPoint(x: -bellyW - 6.0, y: neckY + bodyLen * 0.44))
            leftHipPatch.addQuadCurve(to: CGPoint(x: -18.5, y: neckY + bodyLen * 0.62), control: CGPoint(x: -23.0, y: neckY + bodyLen * 0.48))
            leftHipPatch.addQuadCurve(to: CGPoint(x: -21.0, y: rumpY + 12.0), control: CGPoint(x: -16.5, y: neckY + bodyLen * 0.82))
            leftHipPatch.addLine(to: CGPoint(x: -bellyW - 6.0, y: rumpY + 12.0))
            leftHipPatch.closeSubpath()
            RGBA.hex(0x424750, 0.96).setFill(in: ctx)
            ctx.addPath(leftHipPatch); ctx.fillPath()
            RGBA.hex(0x323740, 0.72).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -bellyW - 8.0, y: neckY + bodyLen * 0.56, width: 16.0, height: bodyLen * 0.48))

            // Viewer-right continuous British charcoal-slate blue dorsal/shoulder cape with soft inward lobes
            let rightCape = CGMutablePath()
            rightCape.move(to: CGPoint(x: bellyW + 6.0, y: neckY - 2.0))
            rightCape.addQuadCurve(to: CGPoint(x: 19.0, y: neckY + bodyLen * 0.28), control: CGPoint(x: 24.0, y: neckY + bodyLen * 0.12))
            rightCape.addQuadCurve(to: CGPoint(x: 15.5, y: neckY + bodyLen * 0.54), control: CGPoint(x: 22.5, y: neckY + bodyLen * 0.42))
            rightCape.addQuadCurve(to: CGPoint(x: 18.5, y: rumpY + 12.0), control: CGPoint(x: 14.5, y: neckY + bodyLen * 0.78))
            rightCape.addLine(to: CGPoint(x: bellyW + 6.0, y: rumpY + 12.0))
            rightCape.closeSubpath()
            RGBA.hex(0x424750, 0.96).setFill(in: ctx)
            ctx.addPath(rightCape); ctx.fillPath()
            RGBA.hex(0x323740, 0.72).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: bellyW - 8.0, y: neckY + bodyLen * 0.36, width: 16.0, height: bodyLen * 0.68))

            // Solid British charcoal-slate blue skull & cheek hood (ZERO tabby M-stripes!)
            let hood = CGMutablePath()
            hood.move(to: CGPoint(x: -headW - 6.0, y: headY - headH - 6.0))
            hood.addLine(to: CGPoint(x: headW + 6.0, y: headY - headH - 6.0))
            hood.addLine(to: CGPoint(x: headW + 6.0, y: headY + 19.2))
            hood.addQuadCurve(to: CGPoint(x: 0.0, y: headY + 16.0), control: CGPoint(x: headW * 0.52, y: headY + 19.8))
            hood.addQuadCurve(to: CGPoint(x: -headW - 6.0, y: headY + 17.2), control: CGPoint(x: -headW * 0.52, y: headY + 18.0))
            hood.closeSubpath()
            RGBA.hex(0x424750, 0.98).setFill(in: ctx)
            ctx.addPath(hood); ctx.fillPath()
            RGBA.hex(0x535964, 0.25).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -22.0, y: headY - headH + 2.0, width: 44.0, height: 14.0))

            // Exact narrow asymmetrical inverted-V `开脸八字` white blaze (|x| <= 3.2 between eyes so dizzy spirals never clip!)
            let blaze = CGMutablePath()
            blaze.move(to: CGPoint(x: -0.3, y: headY - 10.0))
            blaze.addLine(to: CGPoint(x: -3.2, y: headY - 2.0))
            blaze.addLine(to: CGPoint(x: -6.0, y: headY + 4.4))
            blaze.addLine(to: CGPoint(x: -16.8, y: headY + 11.4))
            blaze.addLine(to: CGPoint(x: -31.5, y: headY + 17.0))
            blaze.addLine(to: CGPoint(x: -headW - 4.0, y: headY + 16.4))
            blaze.addLine(to: CGPoint(x: -34.0, y: headY + 26.5))
            blaze.addLine(to: CGPoint(x: 0.0, y: headY + 32.0))
            blaze.addLine(to: CGPoint(x: 34.0, y: headY + 26.5))
            blaze.addLine(to: CGPoint(x: headW + 4.0, y: headY + 18.4))
            blaze.addLine(to: CGPoint(x: 30.0, y: headY + 18.8))
            blaze.addLine(to: CGPoint(x: 15.6, y: headY + 12.2))
            blaze.addLine(to: CGPoint(x: 5.0, y: headY + 4.6))
            blaze.addLine(to: CGPoint(x: 2.8, y: headY - 2.0))
            blaze.closeSubpath()
            RGBA.hex(0xF8F8F6, 0.99).setFill(in: ctx)
            ctx.addPath(blaze); ctx.fillPath()
        } else if coat == .devonRex {
            // Devon Rex Kitten: left chocolate crown bean + right chocolate monocle patch + crisp center white parting + Marcel chest ripples!
            // Left #4E3624 crown bean (strictly above left eye, leaving clean center parting)
            let leftBean = CGMutablePath()
            leftBean.move(to: CGPoint(x: -headW - 4.0, y: headY - headH - 4.0))
            leftBean.addLine(to: CGPoint(x: -3.2, y: headY - headH - 4.0))
            leftBean.addQuadCurve(to: CGPoint(x: -7.6, y: headY - 12.8), control: CGPoint(x: -3.8, y: headY - 17.5))
            leftBean.addQuadCurve(to: CGPoint(x: -23.5, y: headY - 11.4), control: CGPoint(x: -16.2, y: headY - 10.6))
            leftBean.addQuadCurve(to: CGPoint(x: -headW - 4.0, y: headY - 6.8), control: CGPoint(x: -31.5, y: headY - 11.0))
            leftBean.closeSubpath()
            RGBA.hex(0x4E3624, 0.96).setFill(in: ctx)
            ctx.addPath(leftBean); ctx.fillPath()

            // Right #4E3624 / #3B2618 monocle patch wrapping right crown, right eye & upper cheek
            let rightMonocle = CGMutablePath()
            rightMonocle.move(to: CGPoint(x: 2.6, y: headY - headH - 4.0))
            rightMonocle.addLine(to: CGPoint(x: headW + 4.0, y: headY - headH - 4.0))
            rightMonocle.addLine(to: CGPoint(x: headW + 4.0, y: headY + 12.4))
            rightMonocle.addQuadCurve(to: CGPoint(x: 19.5, y: headY + 13.6), control: CGPoint(x: 29.0, y: headY + 15.8))
            rightMonocle.addQuadCurve(to: CGPoint(x: 4.4, y: headY + 1.8), control: CGPoint(x: 8.6, y: headY + 10.4))
            rightMonocle.addQuadCurve(to: CGPoint(x: 2.6, y: headY - headH - 4.0), control: CGPoint(x: 1.8, y: headY - 13.0))
            rightMonocle.closeSubpath()
            RGBA.hex(0x4E3624, 0.97).setFill(in: ctx)
            ctx.addPath(rightMonocle); ctx.fillPath()
            RGBA.hex(0x3B2618, 0.56).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: 9.0, y: headY - 16.0, width: 25.0, height: 22.0))

            // Crisp warm ivory center crown parting
            let parting = CGMutablePath()
            parting.move(to: CGPoint(x: -3.2, y: headY - headH - 2.0))
            parting.addLine(to: CGPoint(x: 2.6, y: headY - headH - 2.0))
            parting.addQuadCurve(to: CGPoint(x: 3.4, y: headY - 6.0), control: CGPoint(x: 1.8, y: headY - 15.0))
            parting.addLine(to: CGPoint(x: -5.6, y: headY - 6.0))
            parting.closeSubpath()
            RGBA.hex(0xF8F5EF, 0.98).setFill(in: ctx)
            ctx.addPath(parting); ctx.fillPath()

            // Staggered sinusoidal Marcel chest ripples across lithe ivory torso
            ctx.setLineCap(.round)
            ctx.setLineWidth(1.20)
            for row in 0..<4 {
                let ry = neckY + 15.0 + CGFloat(row) * (bodyLen * 0.19)
                let halfSpan = (row == 0 ? 18.0 : 23.0)
                let phase: CGFloat = (row % 2 == 0) ? 0.0 : .pi
                for pass in 0..<2 {
                    let yOff: CGFloat = (pass == 0) ? 0.0 : 1.3
                    (pass == 0 ? RGBA.hex(0xFFFFFF, 0.52) : RGBA.hex(0xCFC3B6, 0.44)).setStroke(in: ctx)
                    let stepsW = 14
                    for sIdx in 0...stepsW {
                        let frac = CGFloat(sIdx) / CGFloat(stepsW)
                        let wx = -halfSpan + frac * halfSpan * 2.0
                        let wy = ry + yOff + sin(frac * .pi * 4.5 + phase) * 1.65
                        if sIdx == 0 { ctx.move(to: CGPoint(x: wx, y: wy)) }
                        else { ctx.addLine(to: CGPoint(x: wx, y: wy)) }
                    }
                    ctx.strokePath()
                }
            }
        }
        ctx.restoreGState()

        // Plush contour rim on light, golden, pewter, seal-point, bicolor & Devon Rex coats
        if coat == .siamese || coat == .silverShaded || coat == .silverWuhua || coat == .exoticMimi || isYige || isDobby || isDatou || isTagore || isGougou || isDevon {
            let rimCol: RGBA
            switch coat {
            case .siamese:         rimCol = siameseOutlineRGBA
            case .exoticMimi:      rimCol = RGBA.hex(0x4A3C2F, 0.44)
            case .silverWuhua:     rimCol = RGBA.hex(0x9EA4AE, 0.48)
            case .chinchillaYige:  rimCol = RGBA.hex(0xB4BECC, 0.46)
            case .munchkinDobby:   rimCol = RGBA.hex(0x968F85, 0.44)
            case .goldenDatou:     rimCol = RGBA.hex(0x8D7050, 0.48)
            case .ragdollTagore:   rimCol = RGBA.hex(0x463326, 0.50)
            case .blueWhiteGougou: rimCol = RGBA.hex(0x4E545F, 0.50)
            case .devonRex:        rimCol = RGBA.hex(0x9E9288, 0.46)
            default:               rimCol = RGBA.hex(0x888F98, 0.46)
            }
            rimCol.setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(bodyPath)
            ctx.strokePath()
        }

        // Longhair feathered crown wisps, sweeping cheek ruffs & dangling flank fur locks for Yige & Tagore!
        if isYige || isTagore {
            ctx.saveGState()
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            let hasHat = (physics.assignedHat != .none)
            // Silky center-parted longhair crown loft (plush rounded dome + backlit halo — zero vertical spikes!)
            drawLonghairCrownLoft(
                in: ctx,
                isYige: isYige,
                hasHat: hasHat,
                crownY: headY - headH,
                shiftX: 0.0,
                curveCoeff: 0.010,
                mapPoint: { CGPoint(x: $0, y: $1) }
            )
            // Sweeping cheek ruffs (lush 4-lock on Yige; softer 3-sweep plush Ragdoll cheeks on Tagore!)
            let scruffCheekTufts: [(yT: CGFloat, yTip: CGFloat, yB: CGFloat, reach: CGFloat)] = isYige
                ? [
                    (headY - 3.5, headY + 3.6,  headY + 8.6,  11.8),
                    (headY + 2.5, headY + 10.2, headY + 15.4, 15.2),
                    (headY + 8.8, headY + 16.4, headY + 21.0, 14.0),
                    (headY + 14.8, headY + 21.6, headY + 24.8, 11.2)
                ]
                : [
                    (headY - 2.0, headY + 5.2,  headY + 11.2, 6.2),
                    (headY + 4.8, headY + 12.6, headY + 18.4, 7.6),
                    (headY + 11.6, headY + 19.0, headY + 23.2, 5.8)
                ]
            let scruffFlankFracs: [CGFloat] = isYige ? [0.18, 0.42, 0.66, 0.86] : [0.24, 0.54, 0.80]
            for sign: CGFloat in [-1, 1] {
                for (idx, tc) in scruffCheekTufts.enumerated() {
                    let p0 = CGPoint(x: sign * (headW - 4.5), y: tc.yT)
                    let pTip = CGPoint(x: sign * (headW + tc.reach), y: tc.yTip)
                    let p2 = CGPoint(x: sign * (headW - 4.0), y: tc.yB)
                    let c0 = CGPoint(x: sign * (headW + tc.reach * 0.55), y: tc.yT + 1.8)
                    let c2 = CGPoint(x: sign * (headW + tc.reach * 0.35), y: tc.yB + 1.0)
                    let lf = CGMutablePath()
                    lf.move(to: p0); lf.addQuadCurve(to: pTip, control: c0); lf.addQuadCurve(to: p2, control: c2); lf.closeSubpath()
                    let fillC: RGBA = isYige
                        ? (idx % 2 == 0 ? RGBA.hex(0xFFFFFF, 0.99) : RGBA.hex(0xF5F8FC, 0.99))
                        : (idx % 2 == 0 ? RGBA.hex(0xE8DFD3, 0.97) : RGBA.hex(0xDFD3C3, 0.97))
                    fillC.setFill(in: ctx); ctx.addPath(lf); ctx.fillPath()
                    let le = CGMutablePath()
                    le.move(to: p0); le.addQuadCurve(to: pTip, control: c0); le.addQuadCurve(to: p2, control: c2)
                    (isYige ? RGBA.hex(0xB4BECC, 0.44) : RGBA.hex(0xA6927E, 0.30)).setStroke(in: ctx)
                    ctx.setLineWidth(0.90); ctx.addPath(le); ctx.strokePath()
                }
                // Flank fur locks along dangling noodle torso (soft low-relief plush waves on Tagore!)
                for (fIdx, frac) in scruffFlankFracs.enumerated() {
                    let fy = neckY + bodyLen * frac
                    let localW = waistW + (bellyW - waistW) * min(1.0, frac * 1.15)
                    let reach: CGFloat = isTagore ? 4.0 : 8.6
                    let p0 = CGPoint(x: sign * (localW - 4.2), y: fy - 5.6)
                    let pTip = CGPoint(x: sign * (localW + reach), y: fy + 7.8)
                    let p2 = CGPoint(x: sign * (localW - 3.6), y: fy + 10.4)
                    let c0 = CGPoint(x: sign * (localW + reach * 0.58), y: fy - 0.6)
                    let c2 = CGPoint(x: sign * (localW + reach * 0.36), y: fy + 9.6)
                    let ff = CGMutablePath()
                    ff.move(to: p0); ff.addQuadCurve(to: pTip, control: c0); ff.addQuadCurve(to: p2, control: c2); ff.closeSubpath()
                    let fillC: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.98) : (fIdx == 0 ? RGBA.hex(0xAF967F, 0.96) : (fIdx == 1 ? RGBA.hex(0x7A604D, 0.96) : RGBA.hex(0x553E30, 0.96)))
                    fillC.setFill(in: ctx); ctx.addPath(ff); ctx.fillPath()
                    let fe = CGMutablePath()
                    fe.move(to: p0); fe.addQuadCurve(to: pTip, control: c0); fe.addQuadCurve(to: p2, control: c2)
                    (isYige ? RGBA.hex(0xB4BECC, 0.44) : RGBA.hex(0x9A8470, 0.32)).setStroke(in: ctx)
                    ctx.setLineWidth(0.88); ctx.addPath(fe); ctx.strokePath()
                }
            }
            ctx.restoreGState()
        }

        // 4b. Wearable Neck Accessory while dangling!
        if physics.assignedAccessory != .none {
            drawAccessoryGraphic(
                in: ctx,
                accessory: physics.assignedAccessory,
                center: CGPoint(x: 0, y: neckY + 1.5),
                neckHalfW: waistW + 2.5,
                tilt: 0,
                sway: swingAngle * 0.45,
                jiggleY: 0,
                tailScaleY: 0.86,
                isFlipped: isFlipped
            )
        }

        // 5. Dangling Front Arms (hanging helplessly down in front of chest!)
        let armW: CGFloat = isDevon ? 10.6 : (isExotic ? 18.6 : (isDatou ? 17.6 : (isYige ? 16.4 : (isChubby ? 15.0 : (isDobby ? 14.6 : (isTagore ? 14.6 : (isGougou ? 12.8 : (isNaonao ? 10.6 : (isSlim ? 11.5 : 13.0)))))))))
        for sign: CGFloat in [-1, 1] {
            let sPt = CGPoint(x: sign * armSpread, y: armStartY)
            let ePt = CGPoint(x: sign * (armSpread * 0.58) + armSway, y: armStartY + armLen)
            let cPt = CGPoint(x: sign * (armSpread * 0.85) + armSway * 0.45, y: armStartY + armLen * 0.52)
            drawLimb(
                in: ctx,
                start: sPt,
                control: cPt,
                end: ePt,
                startWidth: armW,
                endWidth: armW * (isExotic ? 0.90 : 0.82),
                outlineOnLeftSide: sign > 0,
                outlineAlpha: 0.72,
                coat: coat
            )
        }

        // 6. Front-Facing Expressive Face (Wide-Eyed Surprised OR @ @ Shake-Dizzy Spiral Eyes!)
        let scruffDizzy = max(0, min(1, physics.scruffDizzyIntensity.value))
        let eyeSpread: CGFloat = isDevon ? 14.6 : (isExotic ? 16.2 : (isWuhua ? 15.6 : (isNaonao ? 13.0 : 14.0)))
        let eyeY = headY - 1.5

        for isLeft in [true, false] {
            let sign: CGFloat = isLeft ? -1.0 : 1.0
            ctx.saveGState()
            ctx.translateBy(x: sign * eyeSpread, y: eyeY)

            if scruffDizzy > 0.12 {
                // Spinning @ @ spiral eyes!
                let dRx: CGFloat = isExotic ? 8.2 : (isNaonao ? 9.4 : 10.5)
                let dRy: CGFloat = isExotic ? 7.8 : (isNaonao ? 9.0 : 10.0)
                let dMaxR: CGFloat = isExotic ? 5.8 : (isNaonao ? 6.8 : 7.8)
                ctx.setFillColor(red: 0.98, green: 0.98, blue: 0.96, alpha: 0.95)
                ctx.fillEllipse(in: CGRect(x: -dRx, y: -dRy, width: dRx * 2.0, height: dRy * 2.0))
                ctx.setStrokeColor(red: 0.14, green: 0.14, blue: 0.18, alpha: 0.95)
                ctx.setLineWidth(isExotic ? 1.55 : 1.8)
                ctx.setLineCap(.round)
                let spiral = CGMutablePath()
                let spin = physics.dizzyPhase * (isLeft ? 1.0 : -1.0)
                for step in 0...40 {
                    let t = CGFloat(step) / 40.0
                    let theta = spin + t * .pi * 5.2
                    let rad = (isExotic ? 0.8 : 1.0) + t * dMaxR
                    let px = cos(theta) * rad
                    let py = sin(theta) * rad
                    if step == 0 { spiral.move(to: CGPoint(x: px, y: py)) }
                    else { spiral.addLine(to: CGPoint(x: px, y: py)) }
                }
                ctx.addPath(spiral)
                ctx.strokePath()
            } else {
                // Adorable wide-eyed dangling cat eyes!
                let rx: CGFloat = isDevon ? 10.8 : (isExotic ? 7.8 : (isNaonao ? 9.4 : 10.2))
                let ry: CGFloat = isDevon ? 10.2 : (isExotic ? 8.0 : (isNaonao ? 9.7 : 10.6))
                let eyeRect = CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2)
                if isCustomHomeCat(coat) {
                    let scruffLiner: RGBA = isDevon
                        ? (isLeft ? RGBA.hex(0x8C6266, 0.88) : RGBA.hex(0x221712, 0.94))
                        : (isYige ? RGBA.hex(0x181A1C, 0.96) : RGBA.hex(0x1B1D1E, 0.88))
                    scruffLiner.setFill(in: ctx)
                    ctx.fillEllipse(in: eyeRect.insetBy(dx: isYige ? -1.45 : -1.2, dy: isYige ? -1.35 : -1.1))
                }
                let pupilRect: CGRect
                if isYige {
                    // Slender vertical Persian emerald pupil so luminous ice-emerald iris shines!
                    pupilRect = CGRect(x: -2.9, y: -6.4, width: 5.8, height: 12.8)
                } else {
                    let pupilR: CGFloat = isWuhua ? 7.6 : (isExotic ? 5.0 : (isNaonao ? 6.2 : 6.4))
                    pupilRect = CGRect(x: -pupilR, y: -pupilR, width: pupilR * 2, height: pupilR * 2)
                }
                let glintScale: CGFloat = isExotic ? 0.74 : (isNaonao ? 0.92 : 1.0)
                drawIrisAndPupil(
                    in: ctx,
                    eyeRect: eyeRect,
                    eyeTheme: eyeTheme,
                    pupilRect: pupilRect,
                    clipIrisToEyeRect: true,
                    primaryCatchlight: EyeCatchlight(
                        rect: CGRect(x: -4.2 * glintScale, y: -4.8 * glintScale, width: 3.8 * glintScale, height: 3.8 * glintScale),
                        color: RGBA(1.0, 1.0, 1.0, 0.95)
                    ),
                    secondaryCatchlight: EyeCatchlight(
                        rect: CGRect(x: 1.8 * glintScale, y: 1.8 * glintScale, width: 2.0 * glintScale, height: 2.0 * glintScale),
                        color: RGBA(1.0, 1.0, 1.0, 0.68)
                    )
                )
            }
            ctx.restoreGState()
        }

        // Cute nose + mouth
        let noseColor: RGBA
        switch coat {
        case .classicBlack, .siamese: noseColor = RGBA(0.16, 0.11, 0.10, 0.95)
        case .ragdollTagore:          noseColor = RGBA.hex(0x161515)
        case .exoticMimi:             noseColor = RGBA.hex(0x7A493A)
        case .tabbyNaonao:            noseColor = RGBA.hex(0xF598A6)
        case .silverWuhua:            noseColor = RGBA.hex(0xE48B86)
        case .chinchillaYige:         noseColor = RGBA.hex(0xD47E7A)
        case .munchkinDobby:          noseColor = RGBA.hex(0xD98A82)
        case .goldenDatou:     noseColor = RGBA.hex(0xE9939B)
        case .blueWhiteGougou: noseColor = RGBA.hex(0xECA0AA)
        case .devonRex:        noseColor = RGBA.hex(0xE6979C)
        default:               noseColor = RGBA.hex(0xD4838C)
        }
        let noseY = headY + (isExotic ? 3.2 : (isYige ? 5.0 : (isDevon ? 6.4 : 7.2)))
        if isNaonao {
            RGBA.hex(0xF7B2BE, 0.38).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -6.8, y: noseY - 3.6, width: 13.6, height: 8.8))
        }
        let noseHalfW: CGFloat = isExotic ? 3.2 : (isNaonao ? 3.9 : (isYige ? 3.0 : 2.5))
        let nosePath = CGMutablePath()
        if isNaonao {
            nosePath.move(to: CGPoint(x: -noseHalfW, y: noseY - 1.3))
            nosePath.addQuadCurve(to: CGPoint(x: noseHalfW, y: noseY - 1.3), control: CGPoint(x: 0, y: noseY - 2.3))
            nosePath.addQuadCurve(to: CGPoint(x: 0, y: noseY + 2.5), control: CGPoint(x: noseHalfW * 0.72, y: noseY + 1.4))
            nosePath.addQuadCurve(to: CGPoint(x: -noseHalfW, y: noseY - 1.3), control: CGPoint(x: -noseHalfW * 0.72, y: noseY + 1.4))
        } else {
            nosePath.move(to: CGPoint(x: -noseHalfW, y: noseY - 1.2))
            nosePath.addLine(to: CGPoint(x: noseHalfW, y: noseY - 1.2))
            nosePath.addLine(to: CGPoint(x: 0, y: noseY + 1.8))
        }
        nosePath.closeSubpath()
        noseColor.setFill(in: ctx)
        ctx.addPath(nosePath)
        ctx.fillPath()
        if isNaonao {
            RGBA.hex(0xC46E7B, 0.86).setStroke(in: ctx)
            ctx.setLineWidth(0.90)
            ctx.addPath(nosePath)
            ctx.strokePath()
        } else if isYige || isDobby {
            (isYige ? RGBA.hex(0x1D1F21, 0.94) : RGBA.hex(0x221F1E, 0.90)).setStroke(in: ctx)
            ctx.setLineWidth(isYige ? 1.15 : 0.95)
            ctx.addPath(nosePath)
            ctx.strokePath()
        } else if isGougou {
            RGBA.hex(0x8E636C, 0.82).setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            ctx.addPath(nosePath)
            ctx.strokePath()
        } else if isDevon {
            RGBA.hex(0xFAD2D5, 0.74).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.6, y: noseY - 1.0, width: 3.2, height: 1.1))
            RGBA.hex(0xA65E65, 0.86).setStroke(in: ctx)
            ctx.setLineWidth(0.90)
            ctx.addPath(nosePath)
            ctx.strokePath()
        } else if isDatou {
            RGBA.hex(0x4A3931, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -2.6, y: noseY - 1.9, width: 2.0, height: 2.0))
        } else if isTagore {
            RGBA.hex(0x3E3D3F, 0.86).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.6, y: noseY - 1.0, width: 3.0, height: 1.0))
        }

        if scruffDizzy > 0.12 {
            // Wobbly little dizzy 'o' mouth
            RGBA.hex(0xD66E7C, 0.90).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -3.2, y: noseY + 3.2, width: 6.4, height: 5.2))
        } else if isExotic || isYige {
            (isYige ? RGBA.hex(0x1D1F21, 0.88) : RGBA.hex(0x2A221D, 0.88)).setStroke(in: ctx)
            ctx.setLineWidth(1.35)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: 0, y: noseY + 1.8))
            ctx.addLine(to: CGPoint(x: 0, y: noseY + 4.2))
            ctx.move(to: CGPoint(x: -6.2, y: noseY + 9.0))
            ctx.addQuadCurve(to: CGPoint(x: 0, y: noseY + 4.2), control: CGPoint(x: -2.8, y: noseY + 5.2))
            ctx.addQuadCurve(to: CGPoint(x: 6.2, y: noseY + 9.0), control: CGPoint(x: 2.8, y: noseY + 5.2))
            ctx.strokePath()
        } else {
            let mouthCol: RGBA = (coat == .classicBlack)
                ? RGBA(0.75, 0.78, 0.80, 0.65)
                : (isDevon ? RGBA.hex(0x8C656A, 0.78) : (isDobby ? RGBA.hex(0x58524C, 0.78) : RGBA.hex(0x464240, 0.76)))
            mouthCol.setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -4.4, y: noseY + 4.8))
            ctx.addQuadCurve(to: CGPoint(x: 0, y: noseY + 3.6), control: CGPoint(x: -2.2, y: noseY + 6.4))
            ctx.addQuadCurve(to: CGPoint(x: 4.4, y: noseY + 4.8), control: CGPoint(x: 2.2, y: noseY + 6.4))
            ctx.strokePath()
        }

        // Whiskers
        if isDevon {
            RGBA.hex(0xFAF7F2, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(0.98)
            ctx.setLineCap(.round)
            for sign: CGFloat in [-1, 1] {
                let cRows: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                    (6.0, 23.8, 4.2, -1.6),
                    (8.8, 25.6, 8.2,  1.6),
                    (11.6, 22.4, 12.8, -1.4)
                ]
                for (dy, xEnd, endDy, wave) in cRows {
                    let p0 = CGPoint(x: sign * 13.8, y: headY + dy)
                    let p3 = CGPoint(x: sign * xEnd, y: headY + endDy)
                    let c1 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.36, y: p0.y + wave)
                    let c2 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.78, y: p3.y - wave * 1.15)
                    ctx.move(to: p0)
                    ctx.addCurve(to: p3, control1: c1, control2: c2)
                }
            }
            ctx.strokePath()
        } else {
            let wCol: RGBA = (coat == .classicBlack || coat == .tabbyMittens || isNaonao || isExotic || isTagore || isYige || isDobby || isDatou)
                ? RGBA.hex(isTagore ? 0xFFFFFF : 0xFAF8F2, isTagore ? 0.94 : 0.86)
                : RGBA.hex(0x7A7E85, 0.58)
            wCol.setStroke(in: ctx)
            ctx.setLineWidth(isExotic ? 1.15 : 1.0)
            ctx.setLineCap(.round)
            let droopExtra: CGFloat = isExotic ? 3.2 : 0.0
            for sign: CGFloat in [-1, 1] {
                for (dy, endDy): (CGFloat, CGFloat) in [(5.5, 4.0 + droopExtra), (9.0, 9.2 + droopExtra), (12.5, 14.0 + droopExtra)] {
                    ctx.move(to: CGPoint(x: sign * (isExotic ? 15.0 : 21.0), y: headY + dy - (isExotic ? 1.5 : 0)))
                    ctx.addLine(to: CGPoint(x: sign * (isExotic ? 41.0 : 35.0), y: headY + endDy))
                }
            }
            ctx.strokePath()
        }

        // 6b. Wearable Hat while dangling!
        if physics.assignedHat != .none {
            drawHatGraphic(
                in: ctx,
                hat: physics.assignedHat,
                coat: coat,
                yawRad: 0,
                pitchRad: 0.06,
                centerOffset: CGPoint(x: 0, y: headY),
                bounceY: 0,
                scale: 0.92,
                time: physics.time,
                headTilt: physics.headTilt.value
            )
        }

        // Orbiting golden stars above head when shaken dizzy!
        if scruffDizzy > 0.12 {
            let dAlpha = min(1.0, (scruffDizzy - 0.12) / 0.25)
            ctx.saveGState()
            ctx.translateBy(x: 0, y: headY - headH - 12.0)
            for i in 0..<3 {
                let ang = physics.dizzyPhase * 0.9 + CGFloat(i) * (.pi * 2.0 / 3.0)
                let sx = cos(ang) * 22.0
                let sy = sin(ang) * 5.5
                let r: CGFloat = 4.0 * (0.75 + 0.25 * sin(ang))
                ctx.saveGState()
                ctx.translateBy(x: sx, y: sy)
                ctx.rotate(by: physics.dizzyPhase + CGFloat(i))
                ctx.setFillColor(red: 1.0, green: 0.86, blue: 0.22, alpha: 0.96 * dAlpha)
                let star = CGMutablePath()
                for k in 0..<8 {
                    let rad = (k % 2 == 0) ? r : r * 0.42
                    let a = CGFloat(k) * .pi * 0.25
                    let pt = CGPoint(x: cos(a) * rad, y: sin(a) * rad)
                    if k == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
                }
                star.closeSubpath()
                ctx.addPath(star)
                ctx.fillPath()
                ctx.restoreGState()
            }
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }


    // MARK: - Milkee Exclusive 2: .bellyUpCute (肚皮朝上对着我卖萌)

    static func drawBellyUpBuddy(
        in ctx: CGContext,
        seatX: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        blend: CGFloat,
        isFlipped: Bool = false,
        isSleepingSprawl: Bool = false
    ) {
        let b = max(0, min(1, blend))
        let fadeAlpha: CGFloat = b < 0.25 ? {
            let u = max(0, (b - 0.02) / 0.23)
            return u * u * (3.0 - 2.0 * u)
        }() : 1.0
        guard fadeAlpha > 0.01 else { return }

        let bs = b * b * (3.0 - 2.0 * b)
        let t = physics.time
        let sleepStill = isSleepingSprawl && physics.sleepiness >= 0.98
        let breathScale: CGFloat = isSleepingSprawl
            ? (sleepStill ? 1.0 : (1.0 + sin(t * 1.4) * 0.010))
            : (1.0 + sin(t * 2.6) * 0.018)
        let happyRock: CGFloat = isSleepingSprawl ? 0 : (sin(t * 2.75) * 0.042 * bs)
        let rollInTilt = (1.0 - bs) * -0.16
        let popScaleX = (0.92 + 0.08 * bs) * (1.0 + (1.0 - bs) * 0.06)
        let popScaleY = 0.88 + 0.12 * bs

        let center = CGPoint(x: seatX, y: 179.0)
        let isDarkRim = (coat == .classicBlack)
        let isExotic = (coat == .exoticMimi)
        let isNaonao = (coat == .tabbyNaonao)
        let isYige = (coat == .chinchillaYige)
        let isDobby = (coat == .munchkinDobby)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isDevon = (coat == .devonRex)
        let outerRimCol: RGBA
        switch coat {
        case .siamese:         outerRimCol = siameseOutlineRGBA
        case .exoticMimi:      outerRimCol = RGBA.hex(0x4A3C2F, 0.48)
        case .silverWuhua:     outerRimCol = RGBA.hex(0x9EA4AE, 0.50)
        case .chinchillaYige:  outerRimCol = RGBA.hex(0xB4BECC, 0.46)
        case .munchkinDobby:   outerRimCol = RGBA.hex(0x968F85, 0.44)
        case .goldenDatou:     outerRimCol = RGBA.hex(0x8D7050, 0.48)
        case .ragdollTagore:   outerRimCol = RGBA.hex(0x463326, 0.52)
        case .blueWhiteGougou: outerRimCol = RGBA.hex(0x4E545F, 0.50)
        case .devonRex:        outerRimCol = RGBA.hex(0x9E9288, 0.46)
        default:               outerRimCol = RGBA.hex(0x838A94, 0.52)
        }

        ctx.saveGState()
        ctx.setAlpha(fadeAlpha)
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: rollInTilt + happyRock)
        ctx.scaleBy(x: popScaleX, y: popScaleY)
        ctx.translateBy(x: -center.x, y: -center.y)

        // 1. Cozy soft shadow beneath Milkee's plush back right behind the keyboard
        RGBA(0.05, 0.05, 0.07, 0.15).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: seatX - 50.0, y: 215.0, width: 100.0, height: 22.0))

        // 2. Happily wagging striped silver tail sweeping out visibly beside the round rump!
        let tailDir: CGFloat = physics.mirrorTail ? -1.0 : 1.0
        let tailWag: CGFloat = isSleepingSprawl ? 0.0 : (sin(t * 6.2) * 14.0)
        let tailLift: CGFloat = isSleepingSprawl ? -4.0 : (cos(t * 6.2) * 7.5)
        let tRoot = CGPoint(x: seatX + tailDir * 18.0, y: 221.0)
        let tC1   = CGPoint(x: seatX + tailDir * 48.0 + tailWag * 0.25, y: 229.0 + tailLift * 0.3)
        let tC2   = CGPoint(x: seatX + tailDir * 68.0 + tailWag * 0.65, y: 214.0 - tailLift * 0.5)
        let tTip  = CGPoint(x: seatX + tailDir * 75.0 + tailWag * 0.75, y: 194.0 + tailLift)
        let tailW: CGFloat = isDevon ? 9.8 : (isYige ? 15.8 : (isTagore ? 14.8 : (isDatou ? 14.2 : (isGougou ? 12.4 : (isDobby ? 11.0 : ((coat == .tabbyMittens) ? 9.6 : (isNaonao ? 10.2 : 13.0)))))))

        if isYige || isTagore {
            drawLonghairPlumeTail(in: ctx, root: tRoot, c1: tC1, c2: tC2, tip: tTip, lieS: 0.0, coat: coat, outlineOnly: false)
        } else {
            ctx.saveGState()
            if isDarkRim {
                blackOutlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(tailW + blackOutlineWidth * 2.0)
                ctx.setLineCap(.round)
                ctx.move(to: tRoot)
                ctx.addCurve(to: tTip, control1: tC1, control2: tC2)
                ctx.strokePath()
            }
            earTailRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(tailW)
            ctx.setLineCap(.round)
            ctx.move(to: tRoot)
            ctx.addCurve(to: tTip, control1: tC1, control2: tC2)
            ctx.strokePath()

            // Zero-clip flush rings + rounded tip cap (eliminates per-frame `copy(strokingWithWidth:)` + `ctx.clip()`)
            if patterned(coat) {
                let rings: [CGFloat]
                let ringCol: RGBA
                if isDatou || isGougou || isDevon {
                    rings = []
                    ringCol = RGBA.hex(0x000000, 0.0)
                } else if isDobby {
                    rings = dobbyTailRings
                    ringCol = RGBA.hex(0x756E66, 0.72)
                } else if isExotic {
                    rings = exoticMimiTailRings
                    ringCol = RGBA.hex(0x1F1A15, 0.90)
                } else if isNaonao {
                    rings = naonaoTailRings
                    ringCol = RGBA.hex(0x181716, 0.85)
                } else if coat == .tabbyMittens {
                    rings = tabbyTailRings
                    ringCol = RGBA.hex(0x181716, 0.85)
                } else if coat == .silverWuhua {
                    rings = wuhuaTailRings
                    ringCol = RGBA.hex(0x888E96, 0.38)
                } else {
                    rings = silverShadedTailRings
                    ringCol = RGBA.hex(0x6D737B, 0.48)
                }
                if !rings.isEmpty {
                    let halfRing = tailW * 0.465
                    ringCol.setStroke(in: ctx)
                    ctx.setLineWidth(isExotic ? 4.3 : 3.6)
                    ctx.setLineCap(.butt)
                    for rt in rings {
                        let u = 1.0 - rt
                        let p = CGPoint(
                            x: u*u*u*tRoot.x + 3*u*u*rt*tC1.x + 3*u*rt*rt*tC2.x + rt*rt*rt*tTip.x,
                            y: u*u*u*tRoot.y + 3*u*u*rt*tC1.y + 3*u*rt*rt*tC2.y + rt*rt*rt*tTip.y
                        )
                        let dx = 3*u*u*(tC1.x-tRoot.x) + 6*u*rt*(tC2.x-tC1.x) + 3*rt*rt*(tTip.x-tC2.x)
                        let dy = 3*u*u*(tC1.y-tRoot.y) + 6*u*rt*(tC2.y-tC1.y) + 3*rt*rt*(tTip.y-tC2.y)
                        let len = max(0.001, hypot(dx, dy))
                        let nx = -dy / len * halfRing, ny = dx / len * halfRing
                        ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                        ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
                    }
                    ctx.strokePath()
                }
                if isDevon {
                    // 3 subtle wavy rex ripples (#4E3B2E, 0.30) along wagging cocoa-taupe whip tail!
                    RGBA.hex(0x4E3B2E, 0.30).setStroke(in: ctx)
                    ctx.setLineWidth(1.25)
                    ctx.setLineCap(.round)
                    for rt: CGFloat in [0.28, 0.52, 0.74] {
                        let u = 1.0 - rt
                        let p = CGPoint(
                            x: u*u*u*tRoot.x + 3*u*u*rt*tC1.x + 3*u*rt*rt*tC2.x + rt*rt*rt*tTip.x,
                            y: u*u*u*tRoot.y + 3*u*u*rt*tC1.y + 3*u*rt*rt*tC2.y + rt*rt*rt*tTip.y
                        )
                        let dx = 3*u*u*(tC1.x-tRoot.x) + 6*u*rt*(tC2.x-tC1.x) + 3*rt*rt*(tTip.x-tC2.x)
                        let dy = 3*u*u*(tC1.y-tRoot.y) + 6*u*rt*(tC2.y-tC1.y) + 3*rt*rt*(tTip.y-tC2.y)
                        let len = max(0.001, hypot(dx, dy))
                        let tx = dx / len, ty = dy / len
                        let nx = -ty, ny = tx
                        let hw = tailW * 0.42
                        ctx.move(to: CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
                        ctx.addCurve(
                            to: CGPoint(x: p.x + nx * hw, y: p.y + ny * hw),
                            control1: CGPoint(x: p.x - nx * (hw * 0.35) - tx * 1.4, y: p.y - ny * (hw * 0.35) - ty * 1.4),
                            control2: CGPoint(x: p.x + nx * (hw * 0.35) + tx * 1.4, y: p.y + ny * (hw * 0.35) + ty * 1.4)
                        )
                    }
                    ctx.strokePath()
                }
                let tipCol: RGBA
                let tipBackFrac: CGFloat
                if isDatou {
                    tipCol = RGBA.hex(0x1B1714, 0.98); tipBackFrac = 0.28
                } else if isGougou {
                    tipCol = RGBA.hex(0x2A2E36, 0.96); tipBackFrac = 0.22
                } else if isDobby {
                    tipCol = RGBA.hex(0x635C55, 0.84); tipBackFrac = 0.20
                } else if isDevon {
                    tipCol = RGBA.hex(0x4B382B, 0.94); tipBackFrac = 0.20
                } else if isExotic {
                    tipCol = RGBA.hex(0x1F1A15, 0.95); tipBackFrac = 0.24
                } else if coat == .tabbyMittens || isNaonao {
                    tipCol = RGBA.hex(0x181716, 0.92); tipBackFrac = 0.20
                } else if coat == .silverWuhua {
                    tipCol = RGBA.hex(0x787E87, 0.48); tipBackFrac = 0.20
                } else {
                    tipCol = RGBA.hex(0x636870, 0.56); tipBackFrac = 0.20
                }
                let tdx = tTip.x - tC2.x
                let tdy = tTip.y - tC2.y
                let tLen = max(0.001, hypot(tdx, tdy))
                let backPt = CGPoint(
                    x: tTip.x - (tdx / tLen) * (tailW * tipBackFrac),
                    y: tTip.y - (tdy / tLen) * (tailW * tipBackFrac)
                )
                tipCol.setStroke(in: ctx)
                ctx.setLineWidth(tailW * 0.98)
                ctx.setLineCap(.round)
                ctx.move(to: backPt)
                ctx.addLine(to: tTip)
                ctx.strokePath()
            }
            ctx.restoreGState()
        }

        // 3. Plush outer back/sides cradling a big, round, ultra-fluffy belly!
        let isSlimBelly = (coat == .tabbyMittens)
        let torsoW: CGFloat = (isDevon ? 45.5 : (isDatou ? 58.5 : (isYige ? 54.5 : (isTagore ? 54.0 : (isDobby ? 52.0 : (isGougou ? 48.5 : (isSlimBelly ? 45.0 : (isNaonao ? 54.0 : 53.5)))))))) * breathScale
        let shoulderW: CGFloat = (isDevon ? 38.0 : (isDatou ? 49.5 : (isYige ? 46.5 : (isTagore ? 46.0 : (isDobby ? 43.5 : (isGougou ? 41.0 : (isSlimBelly ? 38.5 : (isNaonao ? 40.5 : 45.5)))))))) * breathScale
        let torsoTopY: CGFloat = 126.0
        let torsoBotY: CGFloat = 230.0

        let cradlePath = CGMutablePath()
        cradlePath.move(to: CGPoint(x: seatX, y: torsoTopY))
        cradlePath.addCurve(
            to: CGPoint(x: seatX + torsoW, y: 182.0),
            control1: CGPoint(x: seatX + shoulderW, y: torsoTopY + 2.0),
            control2: CGPoint(x: seatX + torsoW * 1.04, y: 150.0)
        )
        cradlePath.addCurve(
            to: CGPoint(x: seatX, y: torsoBotY),
            control1: CGPoint(x: seatX + torsoW * 0.98, y: 214.0),
            control2: CGPoint(x: seatX + 30.0, y: torsoBotY)
        )
        cradlePath.addCurve(
            to: CGPoint(x: seatX - torsoW, y: 182.0),
            control1: CGPoint(x: seatX - 30.0, y: torsoBotY),
            control2: CGPoint(x: seatX - torsoW * 0.98, y: 214.0)
        )
        cradlePath.addCurve(
            to: CGPoint(x: seatX, y: torsoTopY),
            control1: CGPoint(x: seatX - torsoW * 1.04, y: 150.0),
            control2: CGPoint(x: seatX - shoulderW, y: torsoTopY + 2.0)
        )
        cradlePath.closeSubpath()

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.addPath(cradlePath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(cradlePath)
        ctx.clip()
        let bellyCradleGrad: CGGradient?
        switch coat {
        case .silverWuhua:    bellyCradleGrad = wuhuaBodyGradient
        case .silverShaded:   bellyCradleGrad = silverShadedBodyGradient
        case .siamese:        bellyCradleGrad = siameseBodyGradient
        case .chinchillaYige: bellyCradleGrad = chinchillaYigeBodyGradient
        case .munchkinDobby:  bellyCradleGrad = munchkinDobbyBodyGradient
        case .goldenDatou:    bellyCradleGrad = goldenDatouBodyGradient
        case .ragdollTagore:  bellyCradleGrad = ragdollTagoreBodyGradient
        case .devonRex:       bellyCradleGrad = devonRexBodyGradient
        default:              bellyCradleGrad = nil
        }
        if let grad = bellyCradleGrad {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: seatX, y: torsoTopY),
                end: CGPoint(x: seatX, y: torsoBotY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else {
            bodyRGBA(coat).setFill(in: ctx)
            ctx.fill(CGRect(x: seatX - 65, y: torsoTopY - 6, width: 130, height: 120))
        }
        if isTagore {
            // Soft smoky-fawn to walnut-seal lower flanks on Ragdoll Tagore (matching smooth colorpoint gradient!)
            RGBA.hex(0x5E4738, 0.62).setFill(in: ctx)
            ctx.fill(CGRect(x: seatX - 65, y: torsoTopY + 14, width: 130, height: 100))
        } else if isGougou {
            // British charcoal-slate blue outer flanks encroaching onto mid-abdomen around Gougou's snow-white belly!
            RGBA.hex(0x424750, 0.96).setFill(in: ctx)
            ctx.fill(CGRect(x: seatX - 65, y: torsoTopY - 6, width: 130, height: 120))
            RGBA.hex(0x323740, 0.65).setFill(in: ctx)
            for sign: CGFloat in [-1, 1] {
                ctx.fillEllipse(in: CGRect(x: seatX + sign * (torsoW - 6.0) - 10.0, y: 156.0, width: 20.0, height: 64.0))
            }
        }

        // Diffused silver-tipped / frosted-cream outer flank shading along left & right sides (omitted on pure snow-white Yige!)
        if coat == .silverShaded || coat == .silverWuhua || isDobby {
            (isDobby ? RGBA.hex(0x867F76, 0.44) : RGBA.hex(0x8D929B, 0.28)).setStroke(in: ctx)
            ctx.setLineWidth(isDobby ? 4.0 : 5.0)
            ctx.setLineCap(.round)
            for sign: CGFloat in [-1, 1] {
                for ry: CGFloat in [162.0, 182.0, 200.0] {
                    ctx.move(to: CGPoint(x: seatX + sign * (torsoW + 2.0), y: ry))
                    ctx.addQuadCurve(
                        to: CGPoint(x: seatX + sign * (torsoW - 12.0), y: ry + 3.0),
                        control: CGPoint(x: seatX + sign * (torsoW - 5.0), y: ry - 1.5)
                    )
                }
            }
            ctx.strokePath()
        }

        // Big, round, ultra-fluffy belly in the center!
        let bellyRx: CGFloat = (isDevon ? 33.5 : (isDatou ? 43.5 : (isYige ? 40.5 : (isGougou ? 36.0 : (isSlimBelly ? 33.0 : (isNaonao ? 40.0 : 39.5)))))) * breathScale
        let bellyRy: CGFloat = 42.0 * breathScale
        let bellyCY: CGFloat = 181.5
        if coat != .classicBlack {
            // Soft outer Transition Halo
            let haloCol: RGBA = isNaonao
                ? RGBA.hex(0xD89A58, 0.58)
                : (isExotic ? RGBA.hex(0xC9B499, 0.55) : (isDatou ? RGBA.hex(0xE7BF8E, 0.55) : (isYige ? RGBA.hex(0xF0F4F9, 0.85) : (isDevon ? RGBA.hex(0xF2E6E4, 0.72) : RGBA.hex(0xF3F2EE, 0.72)))))
            haloCol.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(
                x: seatX - bellyRx * 1.07,
                y: bellyCY - bellyRy * 1.05,
                width: bellyRx * 2.14,
                height: bellyRy * 2.10
            ))
            let bellyFill: RGBA = isYige
                ? RGBA.hex(0xFFFFFF, 0.99)
                : (isDatou ? RGBA.hex(0xFBF8F1, 0.98) : (isExotic ? RGBA.hex(0xEFE8DC, 0.92) : (isDevon ? RGBA.hex(0xF8F5EF, 0.98) : RGBA.hex(0xFAF9F6, 0.98))))
            bellyFill.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(
                x: seatX - bellyRx,
                y: bellyCY - bellyRy,
                width: bellyRx * 2.0,
                height: bellyRy * 2.0
            ))

            if isDevon {
                // Soft #F2D4D6 (0.48) baby-pink kitten tummy glow under 4 curved #CFC3B6 belly Marcel-wave arcs!
                RGBA.hex(0xF2D4D6, 0.48).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(
                    x: seatX - bellyRx * 0.76,
                    y: bellyCY - bellyRy * 0.62,
                    width: bellyRx * 1.52,
                    height: bellyRy * 1.32
                ))
                ctx.setLineWidth(1.20)
                ctx.setLineCap(.round)
                let bellyWaves: [(y: CGFloat, halfX: CGFloat, phase: CGFloat)] = [
                    (158.0, 21.0, 0.0),
                    (172.0, 26.0, .pi),
                    (186.0, 26.0, 0.55),
                    (200.0, 20.0, .pi + 0.55)
                ]
                for bw in bellyWaves {
                    let segs = 14
                    for pass in 0..<2 {
                        let yOff: CGFloat = (pass == 0) ? 0.0 : 1.25
                        (pass == 0 ? RGBA.hex(0xFFFFFF, 0.50) : RGBA.hex(0xCFC3B6, 0.44)).setStroke(in: ctx)
                        for sIdx in 0...segs {
                            let frac = CGFloat(sIdx) / CGFloat(segs)
                            let bx = seatX - bw.halfX + frac * bw.halfX * 2.0
                            let arcBow = (1.0 - (frac * 2.0 - 1.0) * (frac * 2.0 - 1.0)) * 2.2
                            let by = bw.y + yOff + arcBow + sin(frac * .pi * 4.5 + bw.phase) * 1.65
                            if sIdx == 0 { ctx.move(to: CGPoint(x: bx, y: by)) }
                            else { ctx.addLine(to: CGPoint(x: bx, y: by)) }
                        }
                        ctx.strokePath()
                    }
                }
            } else {
            // Subtle soft fur tufts along upper chest & fluffy outer belly rim (keeps center mochi tummy pure & round!)
            (isYige ? RGBA.hex(0xC5CEDB, 0.44) : RGBA.hex(0xAEB4BE, 0.42)).setStroke(in: ctx)
            ctx.setLineWidth(1.30)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            // Upper chest fluff W-tuft
            ctx.move(to: CGPoint(x: seatX - 7.0, y: 150.5))
            ctx.addQuadCurve(to: CGPoint(x: seatX - 1.2, y: 154.5), control: CGPoint(x: seatX - 4.0, y: 154.2))
            ctx.addQuadCurve(to: CGPoint(x: seatX + 1.8, y: 151.2), control: CGPoint(x: seatX + 0.4, y: 152.6))
            ctx.addQuadCurve(to: CGPoint(x: seatX + 7.0, y: 150.5), control: CGPoint(x: seatX + 4.5, y: 154.2))
            // Soft outer-rim fur tufts where snow-white belly meets silver sides
            for sign: CGFloat in [-1, 1] {
                ctx.move(to: CGPoint(x: seatX + sign * (bellyRx - 1.5), y: 173.0))
                ctx.addQuadCurve(
                    to: CGPoint(x: seatX + sign * (bellyRx + 4.0), y: 178.5),
                    control: CGPoint(x: seatX + sign * (bellyRx + 3.2), y: 174.5)
                )
                ctx.move(to: CGPoint(x: seatX + sign * (bellyRx - 3.5), y: 188.0))
                ctx.addQuadCurve(
                    to: CGPoint(x: seatX + sign * (bellyRx + 2.5), y: 193.5),
                    control: CGPoint(x: seatX + sign * (bellyRx + 1.8), y: 189.5)
                )
            }
            ctx.strokePath()
            }
        }
        ctx.restoreGState()

        if !isDarkRim {
            outerRimCol.setStroke(in: ctx)
            ctx.setLineWidth(1.12)
            ctx.addPath(cradlePath)
            ctx.strokePath()
        }

        // Longhair feathered outer flank tufts & plush chest mane collar on belly-up cradle for Yige & Tagore!
        if isYige || isTagore {
            ctx.saveGState()
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            let bellyFlankTufts: [(y: CGFloat, wOff: CGFloat, reach: CGFloat)] = isYige
                ? [
                    (158.0, torsoW - 3.5, 7.6),
                    (178.0, torsoW - 0.5, 8.8),
                    (198.0, torsoW - 3.0, 7.4)
                ]
                : [
                    (160.0, torsoW - 2.5, 3.8),
                    (180.0, torsoW - 0.5, 4.2),
                    (198.0, torsoW - 2.5, 3.6)
                ]
            for sign: CGFloat in [-1, 1] {
                for (fIdx, fl) in bellyFlankTufts.enumerated() {
                    let p0 = CGPoint(x: seatX + sign * (fl.wOff - 3.8), y: fl.y - 5.2)
                    let pTip = CGPoint(x: seatX + sign * (fl.wOff + fl.reach), y: fl.y + 6.5)
                    let p2 = CGPoint(x: seatX + sign * (fl.wOff - 3.5), y: fl.y + 9.2)
                    let c0 = CGPoint(x: seatX + sign * (fl.wOff + fl.reach * 0.55), y: fl.y - 0.6)
                    let c2 = CGPoint(x: seatX + sign * (fl.wOff + fl.reach * 0.34), y: fl.y + 8.6)
                    let ff = CGMutablePath()
                    ff.move(to: p0); ff.addQuadCurve(to: pTip, control: c0); ff.addQuadCurve(to: p2, control: c2); ff.closeSubpath()
                    let fillC: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.98) : (fIdx == 0 ? RGBA.hex(0x8C735F, 0.96) : RGBA.hex(0x5E4738, 0.96))
                    fillC.setFill(in: ctx); ctx.addPath(ff); ctx.fillPath()
                    let fe = CGMutablePath()
                    fe.move(to: p0); fe.addQuadCurve(to: pTip, control: c0); fe.addQuadCurve(to: p2, control: c2)
                    (isYige ? RGBA.hex(0xB4BECC, 0.44) : RGBA.hex(0x9A8470, 0.34)).setStroke(in: ctx)
                    ctx.setLineWidth(0.88); ctx.addPath(fe); ctx.strokePath()
                }
            }
            // Soft feathered chest cloud ruff fanning gently beneath chin!
            let bellyMane = CGMutablePath()
            bellyMane.move(to: CGPoint(x: seatX - 24.0, y: 138.0))
            bellyMane.addLine(to: CGPoint(x: seatX + 24.0, y: 138.0))
            bellyMane.addQuadCurve(to: CGPoint(x: seatX + 16.5, y: 151.0), control: CGPoint(x: seatX + 24.0, y: 146.5))
            bellyMane.addQuadCurve(to: CGPoint(x: seatX, y: 157.0), control: CGPoint(x: seatX + 8.0, y: 156.5))
            bellyMane.addQuadCurve(to: CGPoint(x: seatX - 16.5, y: 151.0), control: CGPoint(x: seatX - 8.0, y: 156.5))
            bellyMane.addQuadCurve(to: CGPoint(x: seatX - 24.0, y: 138.0), control: CGPoint(x: seatX - 24.0, y: 146.5))
            bellyMane.closeSubpath()
            (isYige ? RGBA.hex(0xFFFFFF, 0.98) : RGBA.hex(0xF6F1E8, 0.98)).setFill(in: ctx)
            ctx.addPath(bellyMane); ctx.fillPath()
            (isYige ? RGBA.hex(0xC5CEDB, 0.48) : RGBA.hex(0xCBBBA8, 0.38)).setStroke(in: ctx)
            ctx.setLineWidth(0.95); ctx.addPath(bellyMane); ctx.strokePath()
            ctx.restoreGState()
        }

        // 4. Pillowy tilted head resting cozily near the top shoulders, ears splayed out wide & relaxed!
        let bellyHeadY: CGFloat = isDevon ? 119.2 : (isDatou ? 116.2 : (isYige ? 116.8 : (isTagore ? 117.5 : 118.5)))
        let headCenter = CGPoint(
            x: seatX - 1.5 + (isSleepingSprawl ? 0 : sin(t * 2.75) * 1.8),
            y: bellyHeadY + (isSleepingSprawl ? 4.0 : 0)
        )
        let headRoll: CGFloat = isSleepingSprawl ? 0.16 : (0.105 + sin(t * 2.75) * 0.035)
        let earTwitch: CGFloat = isSleepingSprawl ? 0 : (physics.earTwitch.value * 0.04)

        ctx.saveGState()
        ctx.translateBy(x: headCenter.x, y: headCenter.y)
        ctx.rotate(by: headRoll)

        // Wide-splayed relaxed ears (fold ~ 0.68 so ears splay out cutely like a cat lying on its back!)
        drawEar3D(in: ctx, isLeft: true, yawRad: 0, pitchRad: -0.06, fold: 0.68, twitch: earTwitch, coat: coat, outlineOnly: isDarkRim)
        drawEar3D(in: ctx, isLeft: false, yawRad: 0, pitchRad: -0.06, fold: 0.68, twitch: -earTwitch, coat: coat, outlineOnly: isDarkRim)
        if isDarkRim {
            drawEar3D(in: ctx, isLeft: true, yawRad: 0, pitchRad: -0.06, fold: 0.68, twitch: earTwitch, coat: coat, outlineOnly: false)
            drawEar3D(in: ctx, isLeft: false, yawRad: 0, pitchRad: -0.06, fold: 0.68, twitch: -earTwitch, coat: coat, outlineOnly: false)
        }

        // Coat-accurate head resting on the fluffy chest ruff
        let hW: CGFloat = isDevon ? 41.2 : (isDatou ? 51.5 : (isYige ? 49.0 : (isTagore ? 47.5 : (isGougou ? 44.6 : (isDobby ? 44.5 : (isSlimBelly ? 42.0 : (isNaonao ? 40.5 : 48.0)))))))
        let hTop: CGFloat = isDevon ? -27.2 : -30.5
        let hBot: CGFloat = 26.5
        let headPath = CGMutablePath()
        headPath.move(to: CGPoint(x: 0, y: hTop))
        headPath.addCurve(
            to: CGPoint(x: hW, y: 6.5),
            control1: CGPoint(x: 31.0, y: hTop),
            control2: CGPoint(x: hW + 1.5, y: -13.5)
        )
        headPath.addCurve(
            to: CGPoint(x: 0, y: hBot),
            control1: CGPoint(x: hW - 1.5, y: 20.5),
            control2: CGPoint(x: 24.0, y: hBot)
        )
        headPath.addCurve(
            to: CGPoint(x: -hW, y: 6.5),
            control1: CGPoint(x: -24.0, y: hBot),
            control2: CGPoint(x: -hW + 1.5, y: 20.5)
        )
        headPath.addCurve(
            to: CGPoint(x: 0, y: hTop),
            control1: CGPoint(x: -hW - 1.5, y: -13.5),
            control2: CGPoint(x: -31.0, y: hTop)
        )
        headPath.closeSubpath()

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.addPath(headPath)
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.addPath(headPath)
        ctx.clip()
        if (coat == .silverShaded || coat == .silverWuhua),
           let grad = (coat == .silverWuhua ? wuhuaBodyGradient : silverShadedBodyGradient) {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: hTop - 2.0),
                end: CGPoint(x: 0, y: hBot + 4.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            // Plush snow-cream lower cheeks, peanut whisker pads & chin
            RGBA.hex(0xFAF9F6, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -44.0, y: 1.5, width: 88.0, height: 30.0))

            // Milkee's signature soft misty silver forehead brow wisps
            RGBA.hex(0x6F7378, 0.44).setStroke(in: ctx)
            ctx.setLineWidth(3.0)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: 0, y: -28.0))
            ctx.addLine(to: CGPoint(x: 0, y: -11.0))
            ctx.strokePath()

            RGBA.hex(0x7D8187, 0.28).setStroke(in: ctx)
            ctx.setLineWidth(2.3)
            for sign: CGFloat in [-1, 1] {
                ctx.move(to: CGPoint(x: sign * 10.2, y: -27.0))
                ctx.addLine(to: CGPoint(x: sign * 8.2, y: -14.5))
                ctx.move(to: CGPoint(x: sign * 19.0, y: -24.0))
                ctx.addLine(to: CGPoint(x: sign * 16.2, y: -14.0))
            }
            ctx.strokePath()
        } else if isYige, let grad = chinchillaYigeBodyGradient {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: hTop - 2.0),
                end: CGPoint(x: 0, y: hBot + 4.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            // Pure snow-white lower cheeks & plush snow-white Persian peanut muzzle pads (ZERO grey nose bridge!)
            RGBA.hex(0xFFFFFF, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -44.0, y: 1.5, width: 88.0, height: 30.0))
            RGBA.hex(0xFAFBFD, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -16.0, y: 5.5, width: 15.0, height: 9.5))
            ctx.fillEllipse(in: CGRect(x: 1.0, y: 5.5, width: 15.0, height: 9.5))
        } else if isDobby, let grad = munchkinDobbyBodyGradient {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: hTop - 2.0),
                end: CGPoint(x: 0, y: hBot + 4.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            // Bright ivory eye spectacles + pale sandy nose bridge + soft taupe 5-stroke forehead M + snow-white chin/muzzle!
            RGBA.hex(0xF7F5F0, 0.88).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -27.0, y: -11.5, width: 20.0, height: 17.5))
            ctx.fillEllipse(in: CGRect(x: 7.0, y: -11.5, width: 20.0, height: 17.5))
            RGBA.hex(0xDDD0BE, 0.46).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -5.5, y: -9.5, width: 11.0, height: 17.5))
            RGBA.hex(0xF9F8F5, 0.98).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -21.0, y: 6.0, width: 42.0, height: 22.0))
            RGBA.hex(0x7A736B, 0.66).setStroke(in: ctx)
            ctx.setLineWidth(2.3)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-14.5, -7.2, 0.0, 7.2, 14.5] {
                ctx.move(to: CGPoint(x: dx, y: -28.0))
                ctx.addLine(to: CGPoint(x: dx * 0.78, y: -12.5))
            }
            ctx.strokePath()
        } else if isDatou, let grad = goldenDatouBodyGradient {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: hTop - 2.0),
                end: CGPoint(x: 0, y: hBot + 4.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            // Vanilla-cream lower cheeks & chonky double chin + soft golden-tipped crown
            RGBA.hex(0xFBF8F1, 0.95).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -46.0, y: 2.0, width: 92.0, height: 30.0))
            RGBA.hex(0x8D7050, 0.24).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -26.0, y: hTop, width: 52.0, height: 15.0))
        } else if isTagore {
            // Airy frosted oatmeal-cream skull + smooth feathered radial seal-point mask + white brow wisp + compact snow-white lower chin tuft!
            RGBA.hex(0xEAE3D9).setFill(in: ctx)
            ctx.fill(CGRect(x: -55, y: -38, width: 110, height: 72))
            // Layer 1: Soft forehead flame leaving frosted cream temples exposed
            ctx.saveGState()
            ctx.translateBy(x: 0, y: -10.5)
            ctx.scaleBy(x: 0.76, y: 1.04)
            if let flameGrad = ragdollForeheadFlameGradient {
                ctx.drawRadialGradient(flameGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 23.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            // Layer 2: Wide feathered outer seal-point mask softening into frosted cheeks
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 1.8)
            ctx.scaleBy(x: 1.24, y: 0.86)
            if let outerGrad = ragdollMaskOuterGradient {
                ctx.drawRadialGradient(outerGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 31.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            // Layer 3: Velvety jet-charcoal nose & dark seal whisker pads
            ctx.saveGState()
            ctx.translateBy(x: 0, y: 5.2)
            ctx.scaleBy(x: 1.04, y: 0.80)
            if let coreGrad = ragdollMaskCoreGradient {
                ctx.drawRadialGradient(coreGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 21.5, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            // Compact natural creamy-white lower chin tuft (strictly below mouth, rx = 11.5!)
            RGBA.hex(0xFAF9F6, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -11.5, y: 15.8, width: 23.0, height: 9.6))
        } else if isGougou {
            // Deep rich British charcoal-slate blue skull hood + narrow asymmetrical inverted-V `开脸八字` white blaze!
            RGBA.hex(0x424750).setFill(in: ctx)
            ctx.fill(CGRect(x: -55, y: -38, width: 110, height: 72))
            RGBA.hex(0x535964, 0.25).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -24.0, y: hTop + 1.0, width: 48.0, height: 14.0))
            let bBlaze = CGMutablePath()
            bBlaze.move(to: CGPoint(x: -0.4, y: -10.2))
            bBlaze.addLine(to: CGPoint(x: -3.4, y: -2.0))
            bBlaze.addLine(to: CGPoint(x: -6.2, y: 4.4))
            bBlaze.addLine(to: CGPoint(x: -17.8, y: 11.6))
            bBlaze.addLine(to: CGPoint(x: -33.5, y: 17.6))
            bBlaze.addLine(to: CGPoint(x: -46.0, y: 16.8))
            bBlaze.addLine(to: CGPoint(x: -36.0, y: 28.0))
            bBlaze.addLine(to: CGPoint(x: 0.0, y: 34.0))
            bBlaze.addLine(to: CGPoint(x: 36.0, y: 28.0))
            bBlaze.addLine(to: CGPoint(x: 46.0, y: 18.6))
            bBlaze.addLine(to: CGPoint(x: 32.0, y: 19.2))
            bBlaze.addLine(to: CGPoint(x: 16.2, y: 12.4))
            bBlaze.addLine(to: CGPoint(x: 5.2, y: 4.8))
            bBlaze.addLine(to: CGPoint(x: 2.9, y: -2.0))
            bBlaze.closeSubpath()
            RGBA.hex(0xF8F8F6, 0.99).setFill(in: ctx)
            ctx.addPath(bBlaze); ctx.fillPath()
        } else if isDevon, let grad = devonRexBodyGradient {
            // Warm ivory lambskin skull + left #4E3624 crown bean + right #4E3624/#3B2618 monocle patch + crisp center white parting!
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: hTop - 2.0),
                end: CGPoint(x: 0, y: hBot + 4.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            let dLeftBean = CGMutablePath()
            dLeftBean.move(to: CGPoint(x: -hW - 4.0, y: hTop - 4.0))
            dLeftBean.addLine(to: CGPoint(x: -3.2, y: hTop - 4.0))
            dLeftBean.addQuadCurve(to: CGPoint(x: -8.0, y: -13.2), control: CGPoint(x: -3.8, y: -18.0))
            dLeftBean.addQuadCurve(to: CGPoint(x: -26.0, y: -11.6), control: CGPoint(x: -17.5, y: -10.8))
            dLeftBean.addQuadCurve(to: CGPoint(x: -hW - 4.0, y: -7.0), control: CGPoint(x: -34.5, y: -11.2))
            dLeftBean.closeSubpath()
            RGBA.hex(0x4E3624, 0.96).setFill(in: ctx)
            ctx.addPath(dLeftBean); ctx.fillPath()

            let dRightMonocle = CGMutablePath()
            dRightMonocle.move(to: CGPoint(x: 2.6, y: hTop - 4.0))
            dRightMonocle.addLine(to: CGPoint(x: hW + 4.0, y: hTop - 4.0))
            dRightMonocle.addLine(to: CGPoint(x: hW + 4.0, y: 12.8))
            dRightMonocle.addQuadCurve(to: CGPoint(x: 20.5, y: 14.0), control: CGPoint(x: 31.0, y: 16.2))
            dRightMonocle.addQuadCurve(to: CGPoint(x: 4.4, y: 2.2), control: CGPoint(x: 8.8, y: 10.6))
            dRightMonocle.addQuadCurve(to: CGPoint(x: 2.6, y: hTop - 4.0), control: CGPoint(x: 1.8, y: -13.5))
            dRightMonocle.closeSubpath()
            RGBA.hex(0x4E3624, 0.97).setFill(in: ctx)
            ctx.addPath(dRightMonocle); ctx.fillPath()
            RGBA.hex(0x3B2618, 0.56).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: 9.5, y: -16.5, width: 27.0, height: 22.5))

            let dParting = CGMutablePath()
            dParting.move(to: CGPoint(x: -3.2, y: hTop - 2.0))
            dParting.addLine(to: CGPoint(x: 2.6, y: hTop - 2.0))
            dParting.addQuadCurve(to: CGPoint(x: 3.4, y: -6.2), control: CGPoint(x: 1.8, y: -15.2))
            dParting.addLine(to: CGPoint(x: -5.8, y: -6.2))
            dParting.closeSubpath()
            RGBA.hex(0xF8F5EF, 0.98).setFill(in: ctx)
            ctx.addPath(dParting); ctx.fillPath()
        } else {
            bodyRGBA(coat).setFill(in: ctx)
            ctx.fill(CGRect(x: -55, y: -38, width: 110, height: 72))
        }
        ctx.restoreGState()

        // Upper crown & cheek contour stroke (leaving bottom chin open so head melts into fluffy white neck ruff!)
        if !isDarkRim {
            let crownArcX: CGFloat = min(42.5, hW - 2.0)
            let crownArc = CGMutablePath()
            crownArc.move(to: CGPoint(x: -crownArcX, y: 16.5))
            crownArc.addCurve(
                to: CGPoint(x: -hW, y: 6.5),
                control1: CGPoint(x: -(crownArcX + 3.0), y: 13.5),
                control2: CGPoint(x: -hW + 0.5, y: 10.5)
            )
            crownArc.addCurve(
                to: CGPoint(x: 0, y: hTop),
                control1: CGPoint(x: -hW - 1.5, y: -13.5),
                control2: CGPoint(x: -31.0, y: hTop)
            )
            crownArc.addCurve(
                to: CGPoint(x: hW, y: 6.5),
                control1: CGPoint(x: 31.0, y: hTop),
                control2: CGPoint(x: hW + 1.5, y: -13.5)
            )
            crownArc.addCurve(
                to: CGPoint(x: crownArcX, y: 16.5),
                control1: CGPoint(x: hW - 0.5, y: 10.5),
                control2: CGPoint(x: crownArcX + 3.0, y: 13.5)
            )
            outerRimCol.setStroke(in: ctx)
            ctx.setLineWidth(1.08)
            ctx.setLineCap(.round)
            ctx.addPath(crownArc)
            ctx.strokePath()
        }

        // Longhair feathered crown wisps & sweeping cheek ruffs on belly-up head for Yige & Tagore!
        if isYige || isTagore {
            ctx.saveGState()
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            let hasHat = (physics.assignedHat != .none)
            drawLonghairCrownLoft(
                in: ctx,
                isYige: isYige,
                hasHat: hasHat,
                crownY: hTop,
                shiftX: 0.0,
                curveCoeff: 0.009,
                mapPoint: { CGPoint(x: $0, y: $1) }
            )
            let bellyCheekTufts: [(yT: CGFloat, yTip: CGFloat, yB: CGFloat, reach: CGFloat)] = isYige
                ? [
                    (-2.0,  5.0, 10.2, 10.5),
                    ( 4.2, 11.8, 17.2, 13.5),
                    (11.0, 18.2, 22.0, 10.6)
                ]
                : [
                    (-1.0,  5.5, 11.0, 6.2),
                    ( 5.0, 12.2, 18.0, 7.6),
                    (11.8, 18.4, 22.5, 5.8)
                ]
            for sign: CGFloat in [-1, 1] {
                for (idx, tc) in bellyCheekTufts.enumerated() {
                    let p0 = CGPoint(x: sign * (hW - 4.5), y: tc.yT)
                    let pTip = CGPoint(x: sign * (hW + tc.reach), y: tc.yTip)
                    let p2 = CGPoint(x: sign * (hW - 4.0), y: tc.yB)
                    let c0 = CGPoint(x: sign * (hW + tc.reach * 0.56), y: tc.yT + 1.8)
                    let c2 = CGPoint(x: sign * (hW + tc.reach * 0.36), y: tc.yB + 1.0)
                    let lf = CGMutablePath()
                    lf.move(to: p0); lf.addQuadCurve(to: pTip, control: c0); lf.addQuadCurve(to: p2, control: c2); lf.closeSubpath()
                    let fillC: RGBA = isYige
                        ? (idx % 2 == 0 ? RGBA.hex(0xFFFFFF, 0.99) : RGBA.hex(0xF5F8FC, 0.99))
                        : (idx % 2 == 0 ? RGBA.hex(0xE8DFD3, 0.97) : RGBA.hex(0xDFD3C3, 0.97))
                    fillC.setFill(in: ctx); ctx.addPath(lf); ctx.fillPath()
                    let le = CGMutablePath()
                    le.move(to: p0); le.addQuadCurve(to: pTip, control: c0); le.addQuadCurve(to: p2, control: c2)
                    (isYige ? RGBA.hex(0xB4BECC, 0.44) : RGBA.hex(0xA6927E, 0.30)).setStroke(in: ctx)
                    ctx.setLineWidth(0.88); ctx.addPath(le); ctx.strokePath()
                }
            }
            ctx.restoreGState()
        }

        // Warm pink cheek blushes — omitted on cool silver Yige & dark-masked Tagore; asymmetric on Devon Rex's right chocolate monocle!
        if !isYige && !isTagore {
            for sign: CGFloat in [-1, 1] {
                let bx = sign * (isDevon ? 25.0 : 27.5)
                let by: CGFloat = 8.4
                let blushAlpha: CGFloat = isDevon ? (sign > 0 ? 0.16 : 0.38) : 0.42
                let glowAlpha: CGFloat = isDevon ? (sign > 0 ? 0.09 : 0.22) : 0.24
                drawRadialGlow(in: ctx, center: CGPoint(x: bx, y: by), radius: 11.5, color: RGBA.hex(0xFF9EB5, glowAlpha))
                RGBA.hex(0xFF9EB5, blushAlpha).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: bx - 7.8, y: by - 4.3, width: 15.6, height: 8.6))
            }
        }

        // Huge round glossy boba eyes (or Mimi's compact Exotic / Yige's emerald / Tagore's sapphire / Devon's olive-amber pixie eyes) blinking sweetly at the user!
        let closure = max(0, min(1, physics.effectiveEyeClosure))
        let gaze = physics.eyeGaze.point
        for isLeft in [true, false] {
            let sign: CGFloat = isLeft ? -1.0 : 1.0
            ctx.saveGState()
            ctx.translateBy(x: sign * (isExotic ? 19.0 : (isDatou ? 19.2 : (isYige ? 18.6 : (isDevon ? 17.4 : 17.6)))), y: -1.8)

            if isSleepingSprawl || physics.isHappyClosedEyes || closure >= 0.82 {
                // Sweet curved happy/blinking eyelids (downward peaceful sleeping arcs when isSleepingSprawl!)
                let bHalfW: CGFloat = isExotic ? 8.6 : 11.2
                let bLidCol: RGBA = isTagore
                    ? RGBA.hex(0x85786E, 0.96)
                    : (isGougou
                        ? RGBA.hex(0x16181C, 0.95)
                        : (isDevon
                            ? RGBA.hex(0x221712, 0.94)
                            : (coat == .classicBlack ? eyePrimaryRGBA(eyeTheme) : RGBA.hex(0x2F2D2B, 0.92))))
                bLidCol.setStroke(in: ctx)
                ctx.setLineWidth(isGougou ? 2.2 : (isExotic ? 2.15 : 2.4))
                ctx.setLineCap(.round)
                ctx.move(to: CGPoint(x: -bHalfW, y: 1.2))
                let arcCtrlY: CGFloat = (!isSleepingSprawl && physics.isHappyClosedEyes)
                    ? (isExotic ? -4.2 : -5.2)
                    : (isExotic ? 4.8 : 5.8)
                ctx.addQuadCurve(to: CGPoint(x: bHalfW, y: 1.2), control: CGPoint(x: 0, y: arcCtrlY))
                ctx.strokePath()
            } else {
                let rx: CGFloat = isExotic ? 9.4 : (isDevon ? 12.6 : 12.8)
                let ry: CGFloat = isExotic ? 8.8 : (isDevon ? 11.4 : 12.3)
                let eyeRect = CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2)

                // Crisp dark British / Persian kohl / Exotic / Devon asymmetric eyeliner rim
                if coat != .classicBlack {
                    ctx.saveGState()
                    if closure > 0 {
                        ctx.clip(to: CGRect(x: -rx - 3, y: -ry - 2 + (2 * ry + 4) * closure,
                                            width: 2 * rx + 6, height: (2 * ry + 4) * (1 - closure)))
                    }
                    let bellyLiner: RGBA = isDevon
                        ? (isLeft ? RGBA.hex(0x8C6266, 0.88) : RGBA.hex(0x221712, 0.94))
                        : (isGougou ? RGBA.hex(0x181A1E, 0.95) : (isYige ? RGBA.hex(0x181A1C, 0.96) : RGBA.hex(0x1C1D1A, 0.92)))
                    bellyLiner.setFill(in: ctx)
                    ctx.fillEllipse(in: eyeRect.insetBy(dx: isYige ? -1.65 : (isExotic ? -1.3 : -1.5), dy: isYige ? -1.55 : (isExotic ? -1.2 : -1.4)))
                    ctx.restoreGState()
                }

                ctx.saveGState()
                ctx.addEllipse(in: eyeRect)
                ctx.clip()
                if closure > 0 {
                    ctx.clip(to: CGRect(x: -rx - 2, y: -ry + 2 * ry * closure,
                                        width: 2 * rx + 4, height: 2 * ry * (1 - closure)))
                }

                // Pupil (slender vertical emerald pupil on Yige; round glossy boba pupil on others!)
                let px = gaze.x * (isExotic ? 1.5 : 2.0)
                let py = gaze.y * (isExotic ? 1.35 : 1.8)
                let pupilRect: CGRect
                if isYige {
                    pupilRect = CGRect(x: px - 3.3, y: py - 7.1, width: 6.6, height: 14.2)
                } else {
                    let bobaR: CGFloat = isExotic ? 6.2 : 8.9
                    pupilRect = CGRect(x: px - bobaR, y: py - bobaR, width: bobaR * 2.0, height: bobaR * 2.0)
                }
                let gScale: CGFloat = isExotic ? 0.68 : 1.0
                drawIrisAndPupil(
                    in: ctx,
                    eyeRect: eyeRect,
                    eyeTheme: eyeTheme,
                    pupilRect: pupilRect,
                    clipIrisToEyeRect: false,
                    drawEmeraldCollar: true,
                    emeraldCollarAlpha: 0.50,
                    emeraldCollarInset: CGSize(width: -1.2, height: -1.2),
                    primaryCatchlight: EyeCatchlight(
                        rect: CGRect(x: px - 5.2 * gScale, y: py - 5.8 * gScale, width: 4.8 * gScale, height: 4.6 * gScale),
                        color: RGBA(1.0, 1.0, 1.0, 0.96)
                    ),
                    secondaryCatchlight: EyeCatchlight(
                        rect: CGRect(x: px + 2.2 * gScale, y: py + 2.0 * gScale, width: 2.5 * gScale, height: 2.5 * gScale),
                        color: RGBA(1.0, 0.98, 0.99, 0.72)
                    )
                )
                ctx.restoreGState()
            }
            ctx.restoreGState()
        }

        // Coat-accurate nose + sweet smile!
        if isNaonao {
            RGBA.hex(0xF7B2BE, 0.38).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -7.2, y: 5.0, width: 14.4, height: 8.8))
        }
        let nHalfW: CGFloat = isNaonao ? 4.2 : (isYige ? 3.2 : 2.8)
        let nTopY: CGFloat = isYige ? 5.2 : (isNaonao ? 7.0 : 7.4)
        let nBotY: CGFloat = isYige ? 8.2 : (isNaonao ? 11.4 : 10.6)
        let nosePath = CGMutablePath()
        nosePath.move(to: CGPoint(x: -nHalfW, y: nTopY))
        nosePath.addQuadCurve(to: CGPoint(x: nHalfW, y: nTopY), control: CGPoint(x: 0, y: nTopY - (isNaonao ? 1.1 : 0.7)))
        nosePath.addQuadCurve(to: CGPoint(x: 0, y: nBotY), control: CGPoint(x: nHalfW * 0.78, y: nBotY - 1.0))
        nosePath.addQuadCurve(to: CGPoint(x: -nHalfW, y: nTopY), control: CGPoint(x: -nHalfW * 0.78, y: nBotY - 1.0))
        nosePath.closeSubpath()
        let bellyNoseCol: RGBA
        switch coat {
        case .classicBlack:   bellyNoseCol = RGBA(0.18, 0.13, 0.13, 0.95)
        case .ragdollTagore:  bellyNoseCol = RGBA.hex(0x161515)
        case .exoticMimi:     bellyNoseCol = RGBA.hex(0x7A493A)
        case .tabbyNaonao:    bellyNoseCol = RGBA.hex(0xF598A6)
        case .chinchillaYige: bellyNoseCol = RGBA.hex(0xD47E7A)
        case .munchkinDobby:  bellyNoseCol = RGBA.hex(0xD98A82)
        case .goldenDatou:     bellyNoseCol = RGBA.hex(0xE9939B)
        case .blueWhiteGougou: bellyNoseCol = RGBA.hex(0xECA0AA)
        case .devonRex:        bellyNoseCol = RGBA.hex(0xE6979C)
        default:               bellyNoseCol = RGBA.hex(0xCE7272)
        }
        bellyNoseCol.setFill(in: ctx)
        ctx.addPath(nosePath)
        ctx.fillPath()
        if coat != .classicBlack {
            let rimColN: RGBA = isNaonao
                ? RGBA.hex(0xC46E7B, 0.88)
                : (isDevon ? RGBA.hex(0xA65E65, 0.86) : (isGougou ? RGBA.hex(0x8E636C, 0.84) : (isYige ? RGBA.hex(0x1D1F21, 0.94) : (isDobby ? RGBA.hex(0x221F1E, 0.90) : (isTagore ? RGBA.hex(0x0D0C0C, 0.90) : RGBA.hex(0x36393E, 0.85))))))
            rimColN.setStroke(in: ctx)
            ctx.setLineWidth(isYige ? 1.15 : 0.95)
            ctx.addPath(nosePath)
            ctx.strokePath()
        }
        if isDatou {
            // Datou's tiny dark beauty mole on upper-left edge of his sakura-pink nose (x = -1.6, y = 7.6)!
            RGBA.hex(0x4A3931, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -2.65, y: 6.55, width: 2.1, height: 2.1))
        } else if isTagore {
            // Wet glossy sheen on Tagore's jet-black nose
            RGBA.hex(0x3E3D3F, 0.88).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.8, y: nTopY + 0.4, width: 3.4, height: 1.2))
        } else if isGougou {
            // Soft top sheen on Gougou's pastel baby-sakura pink nose
            RGBA.hex(0xFAD4DA, 0.70).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.8, y: nTopY + 0.35, width: 3.4, height: 1.15))
        } else if isDevon {
            // Dewy petal-pink sheen on Devon Rex's nose
            RGBA.hex(0xFAD2D5, 0.74).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.8, y: nTopY + 0.35, width: 3.4, height: 1.15))
        }

        // Tiny rosy happy mouth peek under the `:3` center cleft (omitted during peaceful sprawl nap)
        if !isSleepingSprawl {
            let smilePeek = CGMutablePath()
            smilePeek.move(to: CGPoint(x: -2.5, y: 13.6))
            smilePeek.addQuadCurve(to: CGPoint(x: 2.5, y: 13.6), control: CGPoint(x: 0, y: 16.8))
            smilePeek.closeSubpath()
            RGBA.hex(0xF08297, 0.90).setFill(in: ctx)
            ctx.addPath(smilePeek)
            ctx.fillPath()
        }

        // Upturned sweet `:3` (`ω`) smile curves
        (coat == .classicBlack ? RGBA(0.82, 0.84, 0.86, 0.72) : (isDevon ? RGBA.hex(0x8C656A, 0.78) : (isDobby ? RGBA.hex(0x58524C, 0.78) : RGBA.hex(0x52555B, 0.84)))).setStroke(in: ctx)
        ctx.setLineWidth(1.25)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: CGPoint(x: 0, y: 10.6))
        ctx.addLine(to: CGPoint(x: 0, y: 12.8))
        ctx.move(to: CGPoint(x: -6.8, y: 12.6))
        ctx.addQuadCurve(to: CGPoint(x: 0, y: 12.8), control: CGPoint(x: -3.4, y: 16.2))
        ctx.addQuadCurve(to: CGPoint(x: 6.8, y: 12.6), control: CGPoint(x: 3.4, y: 16.2))
        ctx.strokePath()

        // Soft cheek whiskers (short crinkled S/J-hooked whiskers on Devon Rex!)
        if isDevon {
            RGBA.hex(0xFAF7F2, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(0.98)
            ctx.setLineCap(.round)
            for sign: CGFloat in [-1, 1] {
                for (y0, xEnd, yEnd, wave): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                    ( 9.4, 27.0,  7.4, -1.7),
                    (12.2, 29.0, 11.4,  1.7),
                    (15.0, 25.5, 16.2, -1.5)
                ] {
                    let p0 = CGPoint(x: sign * 15.5, y: y0)
                    let p3 = CGPoint(x: sign * xEnd, y: yEnd)
                    let c1 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.36, y: p0.y + wave)
                    let c2 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.80, y: p3.y - wave * 1.2)
                    ctx.move(to: p0)
                    ctx.addCurve(to: p3, control1: c1, control2: c2)
                }
            }
            ctx.strokePath()
        } else {
            let whiskerCol: RGBA = (coat == .classicBlack || coat == .tabbyMittens || isNaonao || isExotic || isTagore || isYige || isDobby || isDatou || isGougou)
                ? RGBA.hex((isTagore || isGougou) ? 0xFFFFFF : 0xF5F7F7, isTagore ? 0.94 : (isGougou ? 0.92 : 0.85))
                : RGBA.hex(0x787E86, 0.56)
            whiskerCol.setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            for sign: CGFloat in [-1, 1] {
                for (y0, xEnd, yEnd): (CGFloat, CGFloat, CGFloat) in [
                    (9.2, 41.5, 6.8),
                    (12.6, 43.0, 12.4),
                    (16.0, 40.5, 17.8)
                ] {
                    ctx.move(to: CGPoint(x: sign * 25.0, y: y0))
                    ctx.addQuadCurve(
                        to: CGPoint(x: sign * xEnd, y: yEnd),
                        control: CGPoint(x: sign * ((25.0 + xEnd) * 0.5), y: (y0 + yEnd) * 0.5 - 0.8)
                    )
                }
            }
            ctx.strokePath()
        }

        // Wearable Hat while belly-up!
        if physics.assignedHat != .none {
            drawHatGraphic(
                in: ctx,
                hat: physics.assignedHat,
                coat: coat,
                yawRad: 0,
                pitchRad: -0.05,
                centerOffset: .zero,
                bounceY: 0,
                scale: 0.96,
                time: physics.time,
                headTilt: physics.headTilt.value
            )
        }
        ctx.restoreGState() // End tilted head space

        // Wearable Neck Accessory while belly-up (tucked snugly under chin between bunny paws!)
        if physics.assignedAccessory != .none {
            drawAccessoryGraphic(
                in: ctx,
                accessory: physics.assignedAccessory,
                center: CGPoint(x: headCenter.x, y: headCenter.y + 26.5),
                neckHalfW: isDevon ? 32.5 : (isSlimBelly ? 33.5 : (isNaonao ? 35.0 : 38.5)),
                tilt: headRoll * 0.65,
                sway: sin(t * 2.75) * 0.06,
                jiggleY: 0,
                tailScaleY: 0.82,
                isFlipped: isFlipped
            )
        }

        // Optional 2.5D Music Headphones if system music is playing while belly-up!
        if physics.musicHeadphoneIntensity.value > 0.02 {
            ctx.saveGState()
            ctx.translateBy(x: headCenter.x, y: headCenter.y)
            ctx.rotate(by: headRoll - physics.headTilt.value)
            ctx.translateBy(x: -headCenter.x, y: -headCenter.y)
            drawHeadphones(in: ctx, center: headCenter, physics: physics, eyeTheme: eyeTheme, coat: coat)
            ctx.restoreGState()
        }

        // 5. All 4 mitten/coat paws curled up in the air with cute coat-accurate toe-beans,
        //    gently paddling/wiggling out of phase (sin(physics.time * 6.5))!
        let pawFill: RGBA = (coat == .classicBlack)
            ? catBlackRGBA
            : ((isExotic || isDatou || isYige || isDobby || isTagore || isGougou || isDevon) ? pawRGBA(coat) : RGBA.hex(0xFAF9F6))
        let pawRim: RGBA = isDarkRim
            ? blackOutlineRGBA
            : (isExotic ? RGBA.hex(0x3B3026, 0.55) : (isDatou ? RGBA.hex(0x8D7050, 0.58) : (isTagore ? RGBA.hex(0xA89C92, 0.58) : (isGougou ? RGBA.hex(0x8D94A0, 0.56) : (isDevon ? RGBA.hex(0x9E9288, 0.50) : RGBA.hex(0x838A94, 0.58))))))
        let beanPink: RGBA
        let beanShade: RGBA
        if isDobby {
            beanPink = RGBA.hex(0x2B211C, 0.95)
            beanShade = RGBA.hex(0x19120F, 0.65)
        } else if isDatou {
            beanPink = RGBA.hex(0x2D231D, 0.94)
            beanShade = RGBA.hex(0x1B1410, 0.62)
        } else if isYige {
            // Dusty-rose paw pads (#C67E86) framed with dark outline (#303336)!
            beanPink = RGBA.hex(0xC67E86, 0.96)
            beanShade = RGBA.hex(0x303336, 0.92)
        } else if isTagore {
            beanPink = RGBA.hex(0xF0A3B0, 0.96)
            beanShade = RGBA.hex(0xD48292, 0.58)
        } else if isGougou {
            // 100% baby bubblegum pink toe beans (#EAA0AC) with soft rose shadow (#D47E8C)!
            beanPink = RGBA.hex(0xEAA0AC, 0.96)
            beanShade = RGBA.hex(0xD47E8C, 0.60)
        } else if isDevon {
            // Baby-pink Devon Rex kitten toe beans (#ECA2AC)!
            beanPink = RGBA.hex(0xECA2AC, 0.96)
            beanShade = RGBA.hex(0xD27F8C, 0.58)
        } else if isExotic {
            beanPink = RGBA.hex(0x2B231D, 0.90)
            beanShade = RGBA.hex(0x1D1713, 0.55)
        } else {
            beanPink = RGBA.hex(0xF4A6B8, 0.95)
            beanShade = RGBA.hex(0xDE8398, 0.55)
        }
        let padPhase = t * 6.5

        // 5a. Front "bunny paws / 兔兔手" (or relaxed splayed paws during .bellyUpSprawl!)
        let frontShoulderX: CGFloat = isDevon ? 35.5 : (isDatou ? 45.0 : (isDobby ? 37.5 : (isGougou ? 38.5 : 42.0)))
        let baseFrontWristX: CGFloat = isDevon ? 24.5 : (isDobby ? 27.0 : (isGougou ? 27.0 : (isDatou ? 31.0 : 28.5)))
        let frontWristX: CGFloat = isSleepingSprawl ? (baseFrontWristX + 14.5) : baseFrontWristX
        for isLeft in [true, false] {
            let sign: CGFloat = isLeft ? -1.0 : 1.0
            let wave: CGFloat = isSleepingSprawl ? 0 : sin(padPhase + (isLeft ? 0.0 : .pi))
            let shoulderPt = CGPoint(x: seatX + sign * frontShoulderX, y: 152.0)
            let wristPt = CGPoint(
                x: seatX + sign * frontWristX,
                y: (isSleepingSprawl ? 148.0 : (isDobby ? 156.5 : 155.5)) + wave * (isDobby ? 3.2 : 4.4)
            )

            ctx.saveGState()
            // Short plush foreleg curving inward from shoulder
            let bunnyCtrl = CGPoint(x: seatX + sign * (frontShoulderX - 3.0), y: 147.5 + wave * 2.0)
            let bunnyArmW: CGFloat = isDevon ? 12.2 : (isDatou ? 17.5 : (isYige ? 17.2 : (isTagore ? 16.4 : (isGougou ? 14.2 : 15.5))))
            if isTagore, let tagGrad = ragdollTagoreLimbGradient {
                // Smooth snow-white shoulder -> deep seal mid-forearm gradient matching Tagore's white-to-seal-to-white limbs!
                // Direct 8-sample rounded capsule ribbon eliminates `copy(strokingWithWidth:)` CPU stroke expansion.
                let steps = 8
                let hw = bunnyArmW * 0.5
                var upper: [CGPoint] = []
                var lower: [CGPoint] = []
                upper.reserveCapacity(steps + 1)
                lower.reserveCapacity(steps + 1)
                for i in 0...steps {
                    let u = CGFloat(i) / CGFloat(steps)
                    let pt = quadPoint(shoulderPt, bunnyCtrl, wristPt, t: u)
                    let tan = quadTangent(shoulderPt, bunnyCtrl, wristPt, t: u)
                    let len = max(0.001, hypot(tan.x, tan.y))
                    let nx = -tan.y / len * hw
                    let ny = tan.x / len * hw
                    upper.append(CGPoint(x: pt.x + nx, y: pt.y + ny))
                    lower.append(CGPoint(x: pt.x - nx, y: pt.y - ny))
                }
                let startTan = quadTangent(shoulderPt, bunnyCtrl, wristPt, t: 0.0)
                let startLen = max(0.001, hypot(startTan.x, startTan.y))
                let endTan = quadTangent(shoulderPt, bunnyCtrl, wristPt, t: 1.0)
                let endLen = max(0.001, hypot(endTan.x, endTan.y))
                let armRibbon = CGMutablePath()
                armRibbon.move(to: upper[0])
                for i in 1...steps { armRibbon.addLine(to: upper[i]) }
                armRibbon.addQuadCurve(
                    to: lower[steps],
                    control: CGPoint(x: wristPt.x + (endTan.x / endLen) * (hw * 1.15), y: wristPt.y + (endTan.y / endLen) * (hw * 1.15))
                )
                for i in stride(from: steps - 1, through: 0, by: -1) { armRibbon.addLine(to: lower[i]) }
                armRibbon.addQuadCurve(
                    to: upper[0],
                    control: CGPoint(x: shoulderPt.x - (startTan.x / startLen) * (hw * 1.15), y: shoulderPt.y - (startTan.y / startLen) * (hw * 1.15))
                )
                armRibbon.closeSubpath()
                ctx.saveGState()
                ctx.addPath(armRibbon)
                ctx.clip()
                ctx.drawLinearGradient(tagGrad, start: shoulderPt, end: wristPt, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
                ctx.restoreGState()
            } else {
                limbRGBA(coat).setStroke(in: ctx)
                ctx.setLineWidth(bunnyArmW)
                ctx.setLineCap(.round)
                ctx.move(to: shoulderPt)
                ctx.addQuadCurve(to: wristPt, control: bunnyCtrl)
                ctx.strokePath()
                if isYige || isGougou || isDevon {
                    (isGougou ? RGBA.hex(0x8D94A0, 0.50) : (isDevon ? RGBA.hex(0x9E9288, 0.44) : RGBA.hex(0xB4BECC, 0.44))).setStroke(in: ctx)
                    ctx.setLineWidth(1.0)
                    ctx.move(to: CGPoint(x: shoulderPt.x + sign * 4.5, y: shoulderPt.y - 4.5))
                    ctx.addQuadCurve(to: CGPoint(x: wristPt.x + sign * 4.5, y: wristPt.y - 4.0), control: CGPoint(x: bunnyCtrl.x + sign * 5.0, y: bunnyCtrl.y - 5.5))
                    ctx.strokePath()
                }
            }

            // Curled bunny mitten paw showing coat-accurate toe-beans!
            ctx.translateBy(x: wristPt.x, y: wristPt.y)
            ctx.rotate(by: sign * ((isSleepingSprawl ? 0.42 : -0.28) + wave * 0.13))

            let mittenRect = CGRect(x: -9.6, y: -7.8, width: 19.2, height: 16.4)
            pawFill.setFill(in: ctx)
            ctx.fillEllipse(in: mittenRect)
            (isYige ? RGBA.hex(0xB4BECC, 0.48) : pawRim).setStroke(in: ctx)
            ctx.setLineWidth(isDarkRim ? 1.5 : 1.05)
            ctx.strokeEllipse(in: mittenRect)
            if isYige {
                // Tiny delicate white toe-tuft wisps peeking from sides of bunny mittens (Yige only)
                (isYige ? RGBA.hex(0xFFFFFF, 0.98) : RGBA.hex(0xFAF9F6, 0.98)).setFill(in: ctx)
                for sDir: CGFloat in [-1.0, 1.0] {
                    let tw = CGMutablePath()
                    tw.move(to: CGPoint(x: sDir * 8.2, y: -2.0))
                    tw.addQuadCurve(to: CGPoint(x: sDir * 12.2, y: -0.5), control: CGPoint(x: sDir * 10.6, y: -1.8))
                    tw.addQuadCurve(to: CGPoint(x: sDir * 8.0, y: 1.4), control: CGPoint(x: sDir * 10.0, y: 1.0))
                    tw.closeSubpath()
                    ctx.addPath(tw)
                    ctx.fillPath()
                }
            }

            // Palm pad + 3 plump toe-beans (with crisp #303336 dark outline on Yige's dusty-rose pads!)
            beanShade.setFill(in: ctx)
            ctx.fillEllipse(in: isYige ? CGRect(x: -3.7, y: -1.2, width: 7.4, height: 5.5) : CGRect(x: -3.3, y: -0.4, width: 6.6, height: 4.8))
            if isYige {
                for (bx, by): (CGFloat, CGFloat) in [(-4.4, -3.6), (0.0, -4.6), (4.4, -3.6)] {
                    ctx.fillEllipse(in: CGRect(x: bx - 2.05, y: by - 1.95, width: 4.1, height: 3.9))
                }
            }
            beanPink.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -3.0, y: -0.6, width: 6.0, height: 4.3))
            for (bx, by): (CGFloat, CGFloat) in [(-4.4, -3.6), (0.0, -4.6), (4.4, -3.6)] {
                ctx.fillEllipse(in: CGRect(x: bx - 1.55, y: by - 1.45, width: 3.1, height: 2.9))
            }
            ctx.restoreGState()
        }

        // 5b. Cute upturned hind bean-paws (后jiojio 肉垫) — splayed outward when sleeping sprawl!
        for isLeft in [true, false] {
            let sign: CGFloat = isLeft ? -1.0 : 1.0
            let kick: CGFloat = isSleepingSprawl ? 0 : sin(padPhase + (isLeft ? 1.35 : 4.49))
            let haunchPt = CGPoint(x: seatX + sign * (isDevon ? 34.5 : (isDatou ? 42.0 : 38.5)), y: 214.0)
            let baseFootX: CGFloat = isDevon ? 31.5 : (isDatou ? 39.0 : (isDobby ? 33.5 : 35.5))
            let footPt = CGPoint(
                x: seatX + sign * (isSleepingSprawl ? (baseFootX + 8.0) : baseFootX),
                y: (isSleepingSprawl ? 211.0 : 207.0) + kick * (isDobby ? 3.0 : 4.0)
            )

            ctx.saveGState()
            // Plush chubby drumstick haunch cushion
            limbRGBA(coat).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: haunchPt.x - 12.5, y: haunchPt.y - 9.5, width: 25.0, height: 19.0))

            ctx.translateBy(x: footPt.x, y: footPt.y)
            ctx.rotate(by: sign * ((isSleepingSprawl ? 0.48 : 0.26) + kick * 0.11))

            let footRect = CGRect(x: -9.8, y: -12.0, width: 19.6, height: 24.0)
            pawFill.setFill(in: ctx)
            ctx.fillEllipse(in: footRect)
            pawRim.setStroke(in: ctx)
            ctx.setLineWidth(isDarkRim ? 1.5 : 1.10)
            ctx.strokeEllipse(in: footRect)

            // Plump central pad + 4 oval toe beans (with crisp #303336 dark outline on Yige!)
            beanShade.setFill(in: ctx)
            ctx.fillEllipse(in: isYige ? CGRect(x: -4.4, y: -0.1, width: 8.8, height: 6.8) : CGRect(x: -4.1, y: 0.8, width: 8.2, height: 6.0))
            if isYige {
                for (bx, by, rotB): (CGFloat, CGFloat, CGFloat) in [
                    (-5.0, -3.4, -0.28),
                    (-1.7, -5.8, -0.08),
                    ( 1.7, -5.8,  0.08),
                    ( 5.0, -3.4,  0.28)
                ] {
                    ctx.saveGState()
                    ctx.translateBy(x: bx, y: by)
                    ctx.rotate(by: rotB)
                    ctx.fillEllipse(in: CGRect(x: -2.15, y: -2.55, width: 4.3, height: 5.1))
                    ctx.restoreGState()
                }
            }
            beanPink.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -3.7, y: 0.6, width: 7.4, height: 5.4))
            for (bx, by, rotB): (CGFloat, CGFloat, CGFloat) in [
                (-5.0, -3.4, -0.28),
                (-1.7, -5.8, -0.08),
                ( 1.7, -5.8,  0.08),
                ( 5.0, -3.4,  0.28)
            ] {
                ctx.saveGState()
                ctx.translateBy(x: bx, y: by)
                ctx.rotate(by: rotB)
                ctx.fillEllipse(in: CGRect(x: -1.65, y: -2.05, width: 3.3, height: 4.1))
                ctx.restoreGState()
            }
            ctx.restoreGState()
        }

        ctx.restoreGState() // End body roll/scale transform

        // 6. Floating pastel-pink hearts rising gently above Belly-Up Milkee's head & ears (skipped in sleeping sprawl!)
        guard !isSleepingSprawl else { return }
        let heartConfigs: [(dx: CGFloat, baseY: CGFloat, rise: CGFloat, phaseOff: CGFloat, scale: CGFloat)] = [
            (-30.0, 78.0, 38.0, 0.00, 0.88),
            ( 28.0, 76.0, 40.0, 0.34, 0.96),
            ( -2.0, 70.0, 36.0, 0.67, 0.78)
        ]
        for hc in heartConfigs {
            let rawP = (t * 0.62 + hc.phaseOff).truncatingRemainder(dividingBy: 1.0)
            let p = rawP < 0 ? rawP + 1.0 : rawP
            let hAlpha = sin(p * .pi) * fadeAlpha * bs * 0.92
            guard hAlpha > 0.03 else { continue }

            let hx = seatX + hc.dx + sin(p * .pi * 2.2 + hc.phaseOff * 6.0) * 5.5
            let hy = hc.baseY - p * hc.rise
            let hScale = hc.scale * (0.72 + 0.32 * sin(min(1.0, p * 2.2) * .pi * 0.5))
            let hSway = sin(p * .pi * 2.0 + hc.phaseOff * 4.0) * 0.15

            ctx.saveGState()
            ctx.setAlpha(hAlpha)
            ctx.translateBy(x: hx, y: hy)
            ctx.rotate(by: hSway)
            ctx.scaleBy(x: hScale, y: hScale)

            let heart = CGMutablePath()
            heart.move(to: CGPoint(x: 0, y: 5.4))
            heart.addCurve(to: CGPoint(x: -6.6, y: -1.6), control1: CGPoint(x: -3.6, y: 3.0), control2: CGPoint(x: -6.8, y: 0.9))
            heart.addCurve(to: CGPoint(x: 0, y: -3.2), control1: CGPoint(x: -6.6, y: -5.1), control2: CGPoint(x: -2.1, y: -5.6))
            heart.addCurve(to: CGPoint(x: 6.6, y: -1.6), control1: CGPoint(x: 2.1, y: -5.6), control2: CGPoint(x: 6.6, y: -5.1))
            heart.addCurve(to: CGPoint(x: 0, y: 5.4), control1: CGPoint(x: 6.8, y: 0.9), control2: CGPoint(x: 3.6, y: 3.0))
            heart.closeSubpath()

            RGBA.hex(0xFF6B98).setFill(in: ctx)
            ctx.addPath(heart)
            ctx.fillPath()

            RGBA.hex(0xFFDCE6, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(0.9)
            ctx.addPath(heart)
            ctx.strokePath()

            RGBA.white.withAlpha(0.84).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -3.9, y: -3.2, width: 2.1, height: 1.5))
            ctx.restoreGState()
        }
    }

    // MARK: - Photo-Accurate Wake-Up Downward-Dog Stretch & 3 Additional Feline Sleeping Postures

    static func poseOuterRimRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .classicBlack:    return blackOutlineRGBA
        case .siamese:         return siameseOutlineRGBA
        case .exoticMimi:      return RGBA.hex(0x4A3C2F, 0.50)
        case .silverWuhua:     return RGBA.hex(0x9EA4AE, 0.52)
        case .chinchillaYige:  return RGBA.hex(0xB4BECC, 0.48)
        case .munchkinDobby:   return RGBA.hex(0x968F85, 0.46)
        case .goldenDatou:     return RGBA.hex(0x8D7050, 0.50)
        case .ragdollTagore:   return RGBA.hex(0x463326, 0.54)
        case .blueWhiteGougou: return RGBA.hex(0x4E545F, 0.52)
        case .devonRex:        return RGBA.hex(0x9E9288, 0.48)
        case .orangeWhite:     return RGBA.hex(0x9A6632, 0.52)
        default:               return RGBA.hex(0x7B818B, 0.52)
        }
    }

    static func poseCoatBaseFillRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .orangeWhite: return RGBA.hex(0xD98F47) // Warm ginger tabby back matching reference photo!
        default:           return bodyRGBA(coat)
        }
    }

    static func poseCoatBellyRGBA(_ coat: CatCoatTheme) -> RGBA? {
        switch coat {
        case .classicBlack:    return nil
        case .orangeWhite:     return RGBA.hex(0xF6F2EA)
        case .blueWhiteGougou: return RGBA.hex(0xFAFBFD)
        case .tabbyMittens:    return RGBA.hex(0xEDEAE2)
        case .tabbyNaonao:     return RGBA.hex(0xE8D3B4)
        case .exoticMimi:      return RGBA.hex(0xE5D4BD)
        case .shorthair:       return RGBA.hex(0xEFECE4)
        case .silverShaded:    return RGBA.hex(0xF6F6F3)
        case .silverWuhua:     return RGBA.hex(0xFAF9F6)
        case .chinchillaYige:  return RGBA.hex(0xFFFFFF)
        case .munchkinDobby:   return RGBA.hex(0xF7F5F0)
        case .goldenDatou:     return RGBA.hex(0xFBF7EE)
        case .ragdollTagore:   return RGBA.hex(0xF6F1EA)
        case .devonRex:        return RGBA.hex(0xF8F5EF)
        case .siamese:         return siameseCreamRGBA
        }
    }

    static func poseStripeColor(_ coat: CatCoatTheme) -> RGBA? {
        switch coat {
        case .orangeWhite:   return RGBA.hex(0xA65B22, 0.58)
        case .tabbyMittens:  return RGBA.hex(0x211E1B, 0.68)
        case .tabbyNaonao:   return RGBA.hex(0x2B231B, 0.68)
        case .exoticMimi:    return RGBA.hex(0x3B2717, 0.64)
        case .shorthair:     return RGBA.hex(0x737670, 0.52)
        case .munchkinDobby: return RGBA.hex(0x7B746B, 0.52)
        case .goldenDatou:   return RGBA.hex(0xAE7942, 0.42)
        case .silverShaded:  return RGBA.hex(0x7D838C, 0.36)
        case .silverWuhua:   return RGBA.hex(0x9BA1AA, 0.30)
        default:             return nil
        }
    }

    static func posePawBeanColors(_ coat: CatCoatTheme) -> (fill: RGBA, shade: RGBA) {
        switch coat {
        case .munchkinDobby, .goldenDatou, .exoticMimi:
            return (RGBA.hex(0x2B211C, 0.94), RGBA.hex(0x18120F, 0.62))
        case .chinchillaYige:
            return (RGBA.hex(0xC67E86, 0.96), RGBA.hex(0x303336, 0.88))
        case .blueWhiteGougou, .devonRex, .ragdollTagore:
            return (RGBA.hex(0xEEA2AE, 0.96), RGBA.hex(0xD47F8E, 0.58))
        default:
            return (RGBA.hex(0xF3A6B8, 0.95), RGBA.hex(0xDC8396, 0.55))
        }
    }

    static func poseClosedLidRGBA(_ coat: CatCoatTheme, eyeTheme: EyeColorTheme) -> RGBA {
        switch coat {
        case .classicBlack:    return eyePrimaryRGBA(eyeTheme)
        case .ragdollTagore:   return RGBA.hex(0xDDD1C5, 0.96)
        case .siamese:         return RGBA.hex(0xD2C2B2, 0.94)
        case .blueWhiteGougou: return RGBA.hex(0x181B20, 0.95)
        case .devonRex:        return RGBA.hex(0x2A1C15, 0.94)
        default:               return RGBA.hex(0x2D2824, 0.92)
        }
    }

    static func poseNoseRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .classicBlack:    return RGBA(0.24, 0.18, 0.18, 0.95)
        case .ragdollTagore:   return RGBA.hex(0x1A1818)
        case .siamese:         return siamesePointRGBA
        case .exoticMimi:      return RGBA.hex(0x7A493A)
        case .goldenDatou:     return RGBA.hex(0xE9939B)
        case .blueWhiteGougou: return RGBA.hex(0xECA0AA)
        case .devonRex:        return RGBA.hex(0xE6979C)
        default:               return RGBA.hex(0xDC838A)
        }
    }

    static func poseBodyGradient(_ coat: CatCoatTheme) -> CGGradient? {
        switch coat {
        case .silverWuhua:    return wuhuaBodyGradient
        case .silverShaded:   return silverShadedBodyGradient
        case .siamese:        return siameseBodyGradient
        case .tabbyNaonao:    return tabbyNaonaoBodyGradient
        case .exoticMimi:     return exoticMimiBodyGradient
        case .chinchillaYige: return chinchillaYigeBodyGradient
        case .munchkinDobby:  return munchkinDobbyBodyGradient
        case .goldenDatou:    return goldenDatouBodyGradient
        case .ragdollTagore:  return ragdollTagoreBodyGradient
        case .devonRex:       return devonRexBodyGradient
        default:              return nil
        }
    }

    static let orangeWhiteStretchGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [RGBA.hex(0xE89F54).cgColor, RGBA.hex(0xD8883C).cgColor, RGBA.hex(0xC67328).cgColor] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )

    enum PoseFaceExpression {
        case blissfulStretch(pulse: CGFloat)
        case peacefulSleep(showTinyBlep: Bool)
    }

    /// Bespoke 15-coat 2.5D head for Downward-Dog Stretch and all custom sleeping postures:
    /// reuses native `drawEar3D`, cached 15-coat gradients/masks/blazes/longhair ruffs, `:3` muzzle, whiskers & hats!
    static func drawBespokePoseHead(
        in ctx: CGContext,
        center: CGPoint,
        angle: CGFloat,
        scale: CGFloat,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        earFold: CGFloat,
        expression: PoseFaceExpression,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        threeQuarterMuzzleProtrusion: CGFloat = 0.0
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isExotic = (coat == .exoticMimi)
        let isNaonao = (coat == .tabbyNaonao)
        let isSlim = (coat == .tabbyMittens)
        let isYige = (coat == .chinchillaYige)
        let isDobby = (coat == .munchkinDobby)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isDevon = (coat == .devonRex)
        let isSiamese = (coat == .siamese)
        let isOrange = (coat == .orangeWhite)
        let outerRimCol = poseOuterRimRGBA(coat)

        let hW: CGFloat = isDevon ? 41.2 : (isDatou ? 51.5 : (isYige ? 49.0 : (isTagore ? 47.5 : (isGougou ? 44.6 : (isDobby ? 44.5 : (isSlim ? 42.0 : (isNaonao ? 40.5 : (isExotic ? 45.8 : 47.5))))))))
        let hTop: CGFloat = isDevon ? -27.2 : -30.5
        let hBot: CGFloat = 26.5

        let yawSin = sin(yawRad)
        let yawMag = min(1.0, abs(yawSin))
        let mP = max(0, min(1, threeQuarterMuzzleProtrusion))
        let facingLeft = yawSin < 0
        let farCompress: CGFloat = 0.22 + 0.14 * mP
        let leftW = hW * (1.0 + yawSin * (facingLeft ? farCompress : 0.22))
        let rightW = hW * (1.0 - yawSin * (!facingLeft ? farCompress : 0.22))
        let faceShiftX = yawSin * (13.5 + 3.5 * mP)
        let faceShiftY = sin(pitchRad) * 5.0
        let muzzleOut: CGFloat = 5.2 * mP * yawMag
        let browIn: CGFloat = 4.2 * mP * yawMag
        let crownX: CGFloat = faceShiftX * (0.25 - 0.12 * mP)
        let chinX: CGFloat = faceShiftX * (0.20 + 0.26 * mP)
        let chinY: CGFloat = hBot - 1.2 * mP

        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: angle)
        ctx.scaleBy(x: scale, y: scale)

        // 1. Native 3D-projected coat-accurate ears (`drawEar3D`) — far ear first & tucked slightly inward across the crown in 3/4 view!
        let earOrder: [Bool]
        if mP > 0.01 {
            earOrder = facingLeft ? [true, false] : [false, true]
        } else {
            earOrder = (yawRad >= 0) ? [true, false] : [false, true]
        }
        for isLeft in earOrder {
            let isFarEar = (mP > 0.01) && ((facingLeft && isLeft) || (!facingLeft && !isLeft))
            ctx.saveGState()
            if isFarEar {
                let inwardShift = (isLeft ? 1.0 : -1.0) * 5.2 * mP * yawMag
                ctx.translateBy(x: inwardShift, y: 1.8 * mP * yawMag)
                ctx.scaleBy(x: 1.0 - 0.08 * mP * yawMag, y: 1.0 - 0.04 * mP * yawMag)
            }
            drawEar3D(in: ctx, isLeft: isLeft, yawRad: yawRad, pitchRad: pitchRad, fold: earFold, twitch: 0, coat: coat, outlineOnly: isDarkRim)
            if isDarkRim {
                drawEar3D(in: ctx, isLeft: isLeft, yawRad: yawRad, pitchRad: pitchRad, fold: earFold, twitch: 0, coat: coat, outlineOnly: false)
            }
            ctx.restoreGState()
        }

        // 2. Plump 3/4-foreshortened kkPaw cheek silhouette (with sculpted 2.5D muzzle protrusion & brow recession when `threeQuarterMuzzleProtrusion > 0`)
        let headPath = CGMutablePath()
        if mP > 0.01 && facingLeft {
            headPath.move(to: CGPoint(x: crownX, y: hTop))
            headPath.addCurve(
                to: CGPoint(x: rightW, y: 6.5),
                control1: CGPoint(x: rightW * 0.65, y: hTop),
                control2: CGPoint(x: rightW + 1.5, y: -13.5)
            )
            headPath.addCurve(
                to: CGPoint(x: chinX, y: chinY),
                control1: CGPoint(x: rightW - 1.5, y: 20.5),
                control2: CGPoint(x: rightW * 0.50, y: chinY)
            )
            // Soft protruding 3/4 muzzle/cheek curve -> subtle brow recession -> crown
            headPath.addCurve(
                to: CGPoint(x: -leftW - muzzleOut, y: 9.2),
                control1: CGPoint(x: -leftW * 0.44 - muzzleOut * 0.35, y: chinY + 0.6),
                control2: CGPoint(x: -leftW - muzzleOut * 0.95, y: 20.5)
            )
            headPath.addCurve(
                to: CGPoint(x: -leftW + browIn, y: -9.5),
                control1: CGPoint(x: -leftW - muzzleOut * 0.85, y: 1.8),
                control2: CGPoint(x: -leftW + browIn - 0.8, y: -3.0)
            )
            headPath.addCurve(
                to: CGPoint(x: crownX, y: hTop),
                control1: CGPoint(x: -leftW + browIn + 1.2, y: -19.2),
                control2: CGPoint(x: -leftW * 0.56, y: hTop)
            )
            headPath.closeSubpath()
        } else if mP > 0.01 && !facingLeft {
            headPath.move(to: CGPoint(x: crownX, y: hTop))
            headPath.addCurve(
                to: CGPoint(x: rightW - browIn, y: -9.5),
                control1: CGPoint(x: rightW * 0.56, y: hTop),
                control2: CGPoint(x: rightW - browIn - 1.2, y: -19.2)
            )
            headPath.addCurve(
                to: CGPoint(x: rightW + muzzleOut, y: 9.2),
                control1: CGPoint(x: rightW - browIn + 0.8, y: -3.0),
                control2: CGPoint(x: rightW + muzzleOut * 0.85, y: 1.8)
            )
            headPath.addCurve(
                to: CGPoint(x: chinX, y: chinY),
                control1: CGPoint(x: rightW + muzzleOut * 0.95, y: 20.5),
                control2: CGPoint(x: rightW * 0.44 + muzzleOut * 0.35, y: chinY + 0.6)
            )
            headPath.addCurve(
                to: CGPoint(x: -leftW, y: 6.5),
                control1: CGPoint(x: -leftW * 0.50, y: chinY),
                control2: CGPoint(x: -leftW + 1.5, y: 20.5)
            )
            headPath.addCurve(
                to: CGPoint(x: crownX, y: hTop),
                control1: CGPoint(x: -leftW - 1.5, y: -13.5),
                control2: CGPoint(x: -leftW * 0.65, y: hTop)
            )
            headPath.closeSubpath()
        } else {
            headPath.move(to: CGPoint(x: faceShiftX * 0.25, y: hTop))
            headPath.addCurve(
                to: CGPoint(x: rightW, y: 6.5),
                control1: CGPoint(x: rightW * 0.65, y: hTop),
                control2: CGPoint(x: rightW + 1.5, y: -13.5)
            )
            headPath.addCurve(
                to: CGPoint(x: faceShiftX * 0.20, y: hBot),
                control1: CGPoint(x: rightW - 1.5, y: 20.5),
                control2: CGPoint(x: rightW * 0.50, y: hBot)
            )
            headPath.addCurve(
                to: CGPoint(x: -leftW, y: 6.5),
                control1: CGPoint(x: -leftW * 0.50, y: hBot),
                control2: CGPoint(x: -leftW + 1.5, y: 20.5)
            )
            headPath.addCurve(
                to: CGPoint(x: faceShiftX * 0.25, y: hTop),
                control1: CGPoint(x: -leftW - 1.5, y: -13.5),
                control2: CGPoint(x: -leftW * 0.65, y: hTop)
            )
            headPath.closeSubpath()
        }

        // Open 3/4 rim arc leaving the back nape open so furry neck connectors merge skull -> nape -> shoulders seamlessly!
        let threeQuarterRimArc: CGMutablePath?
        if mP > 0.01 {
            let rim = CGMutablePath()
            if facingLeft {
                rim.move(to: CGPoint(x: chinX, y: chinY))
                rim.addCurve(
                    to: CGPoint(x: -leftW - muzzleOut, y: 9.2),
                    control1: CGPoint(x: -leftW * 0.44 - muzzleOut * 0.35, y: chinY + 0.6),
                    control2: CGPoint(x: -leftW - muzzleOut * 0.95, y: 20.5)
                )
                rim.addCurve(
                    to: CGPoint(x: -leftW + browIn, y: -9.5),
                    control1: CGPoint(x: -leftW - muzzleOut * 0.85, y: 1.8),
                    control2: CGPoint(x: -leftW + browIn - 0.8, y: -3.0)
                )
                rim.addCurve(
                    to: CGPoint(x: crownX, y: hTop),
                    control1: CGPoint(x: -leftW + browIn + 1.2, y: -19.2),
                    control2: CGPoint(x: -leftW * 0.56, y: hTop)
                )
                // Stop gently along the upper-back cranium so the back-right nape stays completely open!
                rim.addQuadCurve(
                    to: CGPoint(x: rightW * 0.68, y: hTop + 9.0),
                    control: CGPoint(x: rightW * 0.42, y: hTop + 0.8)
                )
            } else {
                rim.move(to: CGPoint(x: chinX, y: chinY))
                rim.addCurve(
                    to: CGPoint(x: rightW + muzzleOut, y: 9.2),
                    control1: CGPoint(x: rightW * 0.44 + muzzleOut * 0.35, y: chinY + 0.6),
                    control2: CGPoint(x: rightW + muzzleOut * 0.95, y: 20.5)
                )
                rim.addCurve(
                    to: CGPoint(x: rightW - browIn, y: -9.5),
                    control1: CGPoint(x: rightW + muzzleOut * 0.85, y: 1.8),
                    control2: CGPoint(x: rightW - browIn + 0.8, y: -3.0)
                )
                rim.addCurve(
                    to: CGPoint(x: crownX, y: hTop),
                    control1: CGPoint(x: rightW - browIn - 1.2, y: -19.2),
                    control2: CGPoint(x: rightW * 0.56, y: hTop)
                )
                rim.addQuadCurve(
                    to: CGPoint(x: -leftW * 0.68, y: hTop + 9.0),
                    control: CGPoint(x: -leftW * 0.42, y: hTop + 0.8)
                )
            }
            threeQuarterRimArc = rim
        } else {
            threeQuarterRimArc = nil
        }

        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.addPath(threeQuarterRimArc ?? headPath)
            ctx.strokePath()
        }

        // 3. Full 15-coat bespoke head markings & gradients (clipped cleanly to 3/4 skull)
        ctx.saveGState()
        ctx.addPath(headPath)
        ctx.clip()

        if (coat == .silverShaded || coat == .silverWuhua),
           let grad = (coat == .silverWuhua ? wuhuaBodyGradient : silverShadedBodyGradient) {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            RGBA.hex(0xFAF9F6, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 44.0, y: 1.5 + faceShiftY * 0.4, width: 88.0, height: 30.0))
            RGBA.hex(0x6F7378, coat == .silverWuhua ? 0.36 : 0.44).setStroke(in: ctx)
            ctx.setLineWidth(coat == .silverWuhua ? 2.2 : 3.0)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: faceShiftX, y: -28.0)); ctx.addLine(to: CGPoint(x: faceShiftX, y: -11.0))
            ctx.strokePath()
            RGBA.hex(0x7D8187, 0.30).setStroke(in: ctx)
            ctx.setLineWidth(2.2)
            for sign: CGFloat in [-1, 1] {
                ctx.move(to: CGPoint(x: faceShiftX + sign * 10.2, y: -27.0))
                ctx.addLine(to: CGPoint(x: faceShiftX + sign * 8.2, y: -14.5))
                ctx.move(to: CGPoint(x: faceShiftX + sign * 19.0, y: -24.0))
                ctx.addLine(to: CGPoint(x: faceShiftX + sign * 16.2, y: -14.0))
            }
            ctx.strokePath()
        } else if isYige, let grad = chinchillaYigeBodyGradient {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            RGBA.hex(0xFFFFFF, 0.97).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 44.0, y: 1.5 + faceShiftY * 0.4, width: 88.0, height: 30.0))
            RGBA.hex(0xFAFBFD, 0.94).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 16.0, y: 5.5 + faceShiftY, width: 15.0, height: 9.5))
            ctx.fillEllipse(in: CGRect(x: faceShiftX + 1.0, y: 5.5 + faceShiftY, width: 15.0, height: 9.5))
        } else if isDobby, let grad = munchkinDobbyBodyGradient {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            RGBA.hex(0xF7F5F0, 0.88).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 27.0, y: -11.5 + faceShiftY, width: 20.0, height: 17.5))
            ctx.fillEllipse(in: CGRect(x: faceShiftX + 7.0, y: -11.5 + faceShiftY, width: 20.0, height: 17.5))
            RGBA.hex(0xDDD0BE, 0.46).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 5.5, y: -9.5 + faceShiftY, width: 11.0, height: 17.5))
            RGBA.hex(0xF9F8F5, 0.98).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 21.0, y: 6.0 + faceShiftY, width: 42.0, height: 22.0))
            RGBA.hex(0x7A736B, 0.54).setStroke(in: ctx)
            ctx.setLineWidth(1.85)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            // Soft curved feline tabby M forehead wisps nestled well below the crown rim
            let dobbyMY = faceShiftY * 0.55
            let dobbyTopY = max(hTop + 5.5, -21.0 + dobbyMY)
            let dobbyMidY = -14.5 + dobbyMY
            let dobbyBaseY = -11.5 + dobbyMY
            ctx.move(to: CGPoint(x: faceShiftX, y: dobbyTopY))
            ctx.addQuadCurve(
                to: CGPoint(x: faceShiftX, y: dobbyMidY + 1.2),
                control: CGPoint(x: faceShiftX + yawSin * 1.4, y: (dobbyTopY + dobbyMidY) * 0.5)
            )
            for sign: CGFloat in [-1, 1] {
                ctx.move(to: CGPoint(x: faceShiftX + sign * 3.8, y: dobbyMidY + 1.4))
                ctx.addQuadCurve(
                    to: CGPoint(x: faceShiftX + sign * 8.2, y: dobbyTopY + 1.0),
                    control: CGPoint(x: faceShiftX + sign * 6.4, y: dobbyMidY - 2.6)
                )
                ctx.move(to: CGPoint(x: faceShiftX + sign * 12.2, y: dobbyBaseY))
                ctx.addQuadCurve(
                    to: CGPoint(x: faceShiftX + sign * 9.8, y: dobbyTopY + 1.5),
                    control: CGPoint(x: faceShiftX + sign * 12.0, y: dobbyMidY - 1.4)
                )
            }
            ctx.strokePath()
        } else if isDatou, let grad = goldenDatouBodyGradient {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            RGBA.hex(0xFBF8F1, 0.95).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 46.0, y: 2.0 + faceShiftY * 0.4, width: 92.0, height: 30.0))
            RGBA.hex(0x8D7050, 0.24).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 26.0, y: hTop, width: 52.0, height: 15.0))
        } else if isTagore {
            RGBA.hex(0xEAE3D9).setFill(in: ctx)
            ctx.fill(CGRect(x: -66, y: -40, width: 132, height: 80))
            ctx.saveGState()
            ctx.translateBy(x: faceShiftX, y: -10.5 + faceShiftY)
            ctx.scaleBy(x: 0.76, y: 1.04)
            if let flameGrad = ragdollForeheadFlameGradient {
                ctx.drawRadialGradient(flameGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 23.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            ctx.saveGState()
            ctx.translateBy(x: faceShiftX, y: 1.8 + faceShiftY)
            ctx.scaleBy(x: 1.24, y: 0.86)
            if let outerGrad = ragdollMaskOuterGradient {
                ctx.drawRadialGradient(outerGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 31.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            ctx.saveGState()
            ctx.translateBy(x: faceShiftX, y: 5.4 + faceShiftY)
            ctx.scaleBy(x: 0.96, y: 0.74)
            if let coreGrad = ragdollMaskCoreGradient {
                ctx.drawRadialGradient(coreGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 18.2, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
            RGBA.hex(0xFAF9F6, 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 11.5, y: 15.8 + faceShiftY, width: 23.0, height: 9.6))
        } else if isGougou {
            RGBA.hex(0x424750).setFill(in: ctx)
            ctx.fill(CGRect(x: -66, y: -40, width: 132, height: 80))
            RGBA.hex(0x535964, 0.25).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 24.0, y: hTop + 1.0, width: 48.0, height: 14.0))
            let bBlaze = CGMutablePath()
            bBlaze.move(to: CGPoint(x: faceShiftX - 0.4, y: -10.2 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX - 3.4, y: -2.0 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX - 6.2, y: 4.4 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX - 17.8, y: 11.6 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX - 33.5, y: 17.6 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: -leftW - muzzleOut - 6.0, y: 16.8 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: -leftW - muzzleOut - 6.0, y: 34.0))
            bBlaze.addLine(to: CGPoint(x: rightW + muzzleOut + 6.0, y: 34.0))
            bBlaze.addLine(to: CGPoint(x: rightW + muzzleOut + 6.0, y: 18.6 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX + 32.0, y: 19.2 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX + 16.2, y: 12.4 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX + 5.2, y: 4.8 + faceShiftY))
            bBlaze.addLine(to: CGPoint(x: faceShiftX + 2.9, y: -2.0 + faceShiftY))
            bBlaze.closeSubpath()
            RGBA.hex(0xF8F8F6, 0.99).setFill(in: ctx)
            ctx.addPath(bBlaze); ctx.fillPath()
        } else if isDevon, let grad = devonRexBodyGradient {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            let dLeftBean = CGMutablePath()
            dLeftBean.move(to: CGPoint(x: -leftW - 4.0, y: hTop - 4.0))
            dLeftBean.addLine(to: CGPoint(x: faceShiftX - 3.2, y: hTop - 4.0))
            dLeftBean.addQuadCurve(to: CGPoint(x: faceShiftX - 8.0, y: -13.2 + faceShiftY), control: CGPoint(x: faceShiftX - 3.8, y: -18.0))
            dLeftBean.addQuadCurve(to: CGPoint(x: faceShiftX - 26.0, y: -11.6 + faceShiftY), control: CGPoint(x: faceShiftX - 17.5, y: -10.8))
            dLeftBean.addQuadCurve(to: CGPoint(x: -leftW - 4.0, y: -7.0 + faceShiftY), control: CGPoint(x: -leftW + 6.0, y: -11.2))
            dLeftBean.closeSubpath()
            RGBA.hex(0x4E3624, 0.96).setFill(in: ctx)
            ctx.addPath(dLeftBean); ctx.fillPath()

            let dRightMonocle = CGMutablePath()
            dRightMonocle.move(to: CGPoint(x: faceShiftX + 2.6, y: hTop - 4.0))
            dRightMonocle.addLine(to: CGPoint(x: rightW + 4.0, y: hTop - 4.0))
            dRightMonocle.addLine(to: CGPoint(x: rightW + 4.0, y: 12.8 + faceShiftY))
            dRightMonocle.addQuadCurve(to: CGPoint(x: faceShiftX + 20.5, y: 14.0 + faceShiftY), control: CGPoint(x: faceShiftX + 31.0, y: 16.2 + faceShiftY))
            dRightMonocle.addQuadCurve(to: CGPoint(x: faceShiftX + 4.4, y: 2.2 + faceShiftY), control: CGPoint(x: faceShiftX + 8.8, y: 10.6 + faceShiftY))
            dRightMonocle.addQuadCurve(to: CGPoint(x: faceShiftX + 2.6, y: hTop - 4.0), control: CGPoint(x: faceShiftX + 1.8, y: -13.5))
            dRightMonocle.closeSubpath()
            RGBA.hex(0x4E3624, 0.97).setFill(in: ctx)
            ctx.addPath(dRightMonocle); ctx.fillPath()
            RGBA.hex(0x3B2618, 0.56).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX + 9.5, y: -16.5 + faceShiftY, width: 27.0, height: 22.5))

            let dParting = CGMutablePath()
            dParting.move(to: CGPoint(x: faceShiftX - 3.2, y: hTop - 2.0))
            dParting.addLine(to: CGPoint(x: faceShiftX + 2.6, y: hTop - 2.0))
            dParting.addQuadCurve(to: CGPoint(x: faceShiftX + 3.4, y: -6.2 + faceShiftY), control: CGPoint(x: faceShiftX + 1.8, y: -15.2))
            dParting.addLine(to: CGPoint(x: faceShiftX - 5.8, y: -6.2 + faceShiftY))
            dParting.closeSubpath()
            RGBA.hex(0xF8F5EF, 0.98).setFill(in: ctx)
            ctx.addPath(dParting); ctx.fillPath()
        } else if isOrange {
            // Warm ginger crown & temples over plush snow-cream muzzle/cheeks with crisp inverted-V white blaze!
            if let gGrad = orangeWhiteStretchGradient {
                ctx.drawLinearGradient(gGrad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            } else {
                RGBA.hex(0xDF9349).setFill(in: ctx)
                ctx.fill(CGRect(x: -58, y: -38, width: 116, height: 74))
            }
            // Subtle ginger tabby forehead wisps
            RGBA.hex(0xA65B22, 0.56).setStroke(in: ctx)
            ctx.setLineWidth(2.4)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-15.0, -7.5, 0.0, 7.5, 15.0] {
                ctx.move(to: CGPoint(x: faceShiftX + dx, y: -27.5))
                ctx.addLine(to: CGPoint(x: faceShiftX + dx * 0.78, y: -13.0))
            }
            ctx.strokePath()
            // Inverted-V snow-cream blaze & peanut lower cheeks
            let oBlaze = CGMutablePath()
            oBlaze.move(to: CGPoint(x: faceShiftX, y: -12.0 + faceShiftY))
            oBlaze.addQuadCurve(to: CGPoint(x: faceShiftX - 16.0, y: 6.5 + faceShiftY), control: CGPoint(x: faceShiftX - 6.0, y: -1.0 + faceShiftY))
            oBlaze.addQuadCurve(to: CGPoint(x: -leftW - muzzleOut - 6.0, y: 12.0 + faceShiftY), control: CGPoint(x: faceShiftX - 28.0, y: 12.0 + faceShiftY))
            oBlaze.addLine(to: CGPoint(x: -leftW - muzzleOut - 6.0, y: 34.0))
            oBlaze.addLine(to: CGPoint(x: rightW + muzzleOut + 6.0, y: 34.0))
            oBlaze.addLine(to: CGPoint(x: rightW + muzzleOut + 6.0, y: 12.5 + faceShiftY))
            oBlaze.addQuadCurve(to: CGPoint(x: faceShiftX + 16.0, y: 6.5 + faceShiftY), control: CGPoint(x: faceShiftX + 28.0, y: 12.0 + faceShiftY))
            oBlaze.addQuadCurve(to: CGPoint(x: faceShiftX, y: -12.0 + faceShiftY), control: CGPoint(x: faceShiftX + 6.0, y: -1.0 + faceShiftY))
            oBlaze.closeSubpath()
            RGBA.hex(0xFAF8F3, 0.98).setFill(in: ctx)
            ctx.addPath(oBlaze); ctx.fillPath()
        } else if isSiamese {
            siameseCreamRGBA.setFill(in: ctx)
            ctx.fill(CGRect(x: -66, y: -40, width: 132, height: 80))
            ctx.saveGState()
            ctx.translateBy(x: faceShiftX, y: 2.0 + faceShiftY)
            ctx.scaleBy(x: 1.24, y: 0.92)
            if let maskGrad = siameseMaskGradient {
                ctx.drawRadialGradient(maskGrad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 28.0, options: [.drawsBeforeStartLocation])
            }
            ctx.restoreGState()
        } else if isSlim || isNaonao || isExotic || coat == .shorthair {
            if let bGrad = poseBodyGradient(coat) {
                ctx.drawLinearGradient(bGrad, start: CGPoint(x: 0, y: hTop - 2), end: CGPoint(x: 0, y: hBot + 4), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            } else {
                bodyRGBA(coat).setFill(in: ctx)
                ctx.fill(CGRect(x: -58, y: -38, width: 116, height: 74))
            }
            // Soft ivory eye spectacles + cream muzzle pads + white chin puff
            RGBA.hex(0xF4EFE6, isExotic ? 0.52 : 0.74).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 26.0, y: -11.0 + faceShiftY, width: 19.0, height: 16.5))
            ctx.fillEllipse(in: CGRect(x: faceShiftX + 7.0, y: -11.0 + faceShiftY, width: 19.0, height: 16.5))
            RGBA.hex(0xF5F1E8, isExotic ? 0.84 : 0.96).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: faceShiftX - 18.0, y: 5.5 + faceShiftY, width: 36.0, height: 19.0))
            // 5-stroke forehead M + cheek tabby ribbons
            (poseStripeColor(coat) ?? RGBA.hex(0x28231D, 0.68)).setStroke(in: ctx)
            ctx.setLineWidth(2.4)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-14.0, -7.0, 0.0, 7.0, 14.0] {
                ctx.move(to: CGPoint(x: faceShiftX + dx, y: -27.5))
                ctx.addLine(to: CGPoint(x: faceShiftX + dx * 0.78, y: -12.0))
            }
            for sign: CGFloat in [-1, 1] {
                for dy: CGFloat in [2.0, 8.5] {
                    ctx.move(to: CGPoint(x: faceShiftX + sign * 24.0, y: dy + faceShiftY))
                    ctx.addQuadCurve(to: CGPoint(x: faceShiftX + sign * 42.0, y: dy + 3.0 + faceShiftY), control: CGPoint(x: faceShiftX + sign * 33.0, y: dy - 1.5 + faceShiftY))
                }
            }
            ctx.strokePath()
        } else {
            bodyRGBA(coat).setFill(in: ctx)
            ctx.fill(CGRect(x: -66, y: -40, width: 132, height: 80))
        }
        ctx.restoreGState()

        // 4. Crisp upper crown & cheek contour rim (leaving bottom chin — and back nape in 3/4 view — softly open!)
        if !isDarkRim {
            let crownArc: CGMutablePath
            if let openRim = threeQuarterRimArc {
                crownArc = openRim
            } else {
                let arc = CGMutablePath()
                arc.move(to: CGPoint(x: -leftW * 0.88, y: 16.5))
                arc.addCurve(to: CGPoint(x: -leftW, y: 6.5), control1: CGPoint(x: -leftW * 0.96, y: 13.5), control2: CGPoint(x: -leftW + 0.5, y: 10.5))
                arc.addCurve(to: CGPoint(x: faceShiftX * 0.25, y: hTop), control1: CGPoint(x: -leftW - 1.5, y: -13.5), control2: CGPoint(x: -leftW * 0.65, y: hTop))
                arc.addCurve(to: CGPoint(x: rightW, y: 6.5), control1: CGPoint(x: rightW * 0.65, y: hTop), control2: CGPoint(x: rightW + 1.5, y: -13.5))
                arc.addCurve(to: CGPoint(x: rightW * 0.88, y: 16.5), control1: CGPoint(x: rightW - 0.5, y: 10.5), control2: CGPoint(x: rightW * 0.96, y: 13.5))
                crownArc = arc
            }
            outerRimCol.setStroke(in: ctx)
            ctx.setLineWidth(1.22)
            ctx.setLineCap(.round)
            ctx.addPath(crownArc)
            ctx.strokePath()
        }

        // 5. Longhair feathered crown loft & sweeping cheek ruffs for Yige & Tagore!
        if isYige || isTagore {
            ctx.saveGState()
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            drawLonghairCrownLoft(
                in: ctx,
                isYige: isYige,
                hasHat: physics.assignedHat != .none,
                crownY: hTop,
                shiftX: crownX,
                curveCoeff: 0.009,
                mapPoint: { CGPoint(x: $0, y: $1) }
            )
            let cheekTufts: [(yT: CGFloat, yTip: CGFloat, yB: CGFloat, reach: CGFloat)] = isYige
                ? [(-2.0, 5.0, 10.2, 9.8), (4.2, 11.8, 17.2, 12.6), (11.0, 18.2, 22.0, 9.8)]
                : [(-1.0, 5.5, 11.0, 5.8), (5.0, 12.2, 18.0, 7.2), (11.8, 18.4, 22.5, 5.4)]
            for sign: CGFloat in [-1, 1] {
                let isNapeSide = (mP > 0.01) && ((facingLeft && sign > 0) || (!facingLeft && sign < 0))
                let isFacingSide = (mP > 0.01) && !isNapeSide
                let sideW = (sign < 0 ? leftW : rightW) + (isFacingSide ? muzzleOut * 0.65 : 0.0)
                let depthS = (sign < 0 ? (1.0 + yawSin * 0.25) : (1.0 - yawSin * 0.25)) * (isNapeSide ? (1.0 - 0.45 * mP) : 1.0)
                for (idx, tc) in cheekTufts.enumerated() {
                    let r = tc.reach * max(0.45, depthS)
                    let p0 = CGPoint(x: sign * (sideW - 4.2), y: tc.yT)
                    let pTip = CGPoint(x: sign * (sideW + r), y: tc.yTip)
                    let p2 = CGPoint(x: sign * (sideW - 3.8), y: tc.yB)
                    let c0 = CGPoint(x: sign * (sideW + r * 0.56), y: tc.yT + 1.8)
                    let c2 = CGPoint(x: sign * (sideW + r * 0.36), y: tc.yB + 1.0)
                    let lf = CGMutablePath()
                    lf.move(to: p0); lf.addQuadCurve(to: pTip, control: c0); lf.addQuadCurve(to: p2, control: c2); lf.closeSubpath()
                    let fillC: RGBA = isYige
                        ? (idx % 2 == 0 ? RGBA.hex(0xFFFFFF, 0.99) : RGBA.hex(0xF5F8FC, 0.99))
                        : (idx % 2 == 0 ? RGBA.hex(0xE8DFD3, 0.97) : RGBA.hex(0xDFD3C3, 0.97))
                    fillC.setFill(in: ctx); ctx.addPath(lf); ctx.fillPath()
                    let le = CGMutablePath()
                    le.move(to: p0); le.addQuadCurve(to: pTip, control: c0); le.addQuadCurve(to: p2, control: c2)
                    (isYige ? RGBA.hex(0xB4BECC, 0.44) : RGBA.hex(0xA6927E, 0.30)).setStroke(in: ctx)
                    ctx.setLineWidth(0.90); ctx.addPath(le); ctx.strokePath()
                }
            }
            ctx.restoreGState()
        }

        // 6. Soft rosy cheek blushes (omitted on Yige/Tagore; asymmetric on Devon's monocle)
        if !isYige && !isTagore {
            for sign: CGFloat in [-1, 1] {
                let bx = faceShiftX + sign * (isDevon ? 24.5 : 26.5) * (sign < 0 ? (1.0 + yawSin * 0.24) : (1.0 - yawSin * 0.24))
                let by: CGFloat = 8.4 + faceShiftY
                let bAlpha: CGFloat = isDevon ? (sign > 0 ? 0.16 : 0.38) : 0.40
                drawRadialGlow(in: ctx, center: CGPoint(x: bx, y: by), radius: 11.0, color: RGBA.hex(0xFF9EB5, bAlpha * 0.56))
                RGBA.hex(0xFF9EB5, bAlpha).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: bx - 7.4, y: by - 4.0, width: 14.8, height: 8.0))
            }
        }

        // 7. Expressive 3/4 eyelids (peaceful sleeping crescents OR blissful squeezed stretch crescents!)
        let eyeSpread: CGFloat = isExotic ? 18.6 : (isDatou ? 19.0 : (isYige ? 18.4 : (isDevon ? 17.2 : 17.6)))
        let lidCol: RGBA = poseClosedLidRGBA(coat, eyeTheme: eyeTheme)
        for isLeft in [true, false] {
            let sign: CGFloat = isLeft ? -1.0 : 1.0
            let eyeCompress: CGFloat = 0.22 + 0.10 * mP
            let eyeScaleX = max(mP > 0.01 ? 0.60 : 0.68, isLeft ? (1.0 + yawSin * eyeCompress) : (1.0 - yawSin * eyeCompress))
            let ex = faceShiftX + sign * eyeSpread * eyeScaleX
            let ey = -1.6 + faceShiftY

            ctx.saveGState()
            ctx.translateBy(x: ex, y: ey)
            ctx.scaleBy(x: eyeScaleX, y: 1.0)
            let bHalfW: CGFloat = isExotic ? 8.8 : 11.0
            lidCol.setStroke(in: ctx)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)

            switch expression {
            case .peacefulSleep:
                ctx.setLineWidth(isExotic ? 2.25 : 2.55)
                ctx.move(to: CGPoint(x: -bHalfW, y: 0.4))
                ctx.addQuadCurve(to: CGPoint(x: bHalfW, y: 0.4), control: CGPoint(x: 0, y: isExotic ? 5.2 : 6.2))
                ctx.strokePath()
                // Delicate outer lash flick
                ctx.setLineWidth(1.55)
                ctx.move(to: CGPoint(x: sign * (bHalfW - 0.5), y: 0.4))
                ctx.addLine(to: CGPoint(x: sign * (bHalfW + 2.4), y: -0.9))
                ctx.strokePath()
            case .blissfulStretch(let pulse):
                // Happy-squeezed upward crescent eyelids with subtle lower cheek-squeeze dimple (NO harsh `< <` chevrons!)
                ctx.setLineWidth(2.65)
                ctx.move(to: CGPoint(x: -bHalfW, y: 2.2))
                ctx.addQuadCurve(to: CGPoint(x: bHalfW, y: 2.2), control: CGPoint(x: 0, y: -4.8 - pulse * 1.2))
                ctx.strokePath()
                lidCol.withAlpha(0.42).setStroke(in: ctx)
                ctx.setLineWidth(1.35)
                ctx.move(to: CGPoint(x: sign * (bHalfW * 0.25), y: 5.0))
                ctx.addQuadCurve(to: CGPoint(x: sign * (bHalfW + 1.5), y: 3.4), control: CGPoint(x: sign * (bHalfW * 0.72), y: 5.2))
                ctx.strokePath()
            }
            ctx.restoreGState()
        }

        // 8. Coat-accurate sculpted heart/triangle nose + Datou beauty mole + sweet `:3` (`ω`) mouth!
        ctx.saveGState()
        ctx.translateBy(x: faceShiftX, y: faceShiftY)
        if isNaonao {
            RGBA.hex(0xF7B2BE, 0.38).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -7.2, y: 5.0, width: 14.4, height: 8.8))
        }
        let nHalfW: CGFloat = isNaonao ? 4.2 : (isYige ? 3.2 : 2.9)
        let nTopY: CGFloat = isYige ? 5.2 : (isNaonao ? 7.0 : 7.2)
        let nBotY: CGFloat = isYige ? 8.2 : (isNaonao ? 11.4 : 10.6)
        let nosePath = CGMutablePath()
        nosePath.move(to: CGPoint(x: -nHalfW, y: nTopY))
        nosePath.addQuadCurve(to: CGPoint(x: nHalfW, y: nTopY), control: CGPoint(x: 0, y: nTopY - (isNaonao ? 1.1 : 0.7)))
        nosePath.addQuadCurve(to: CGPoint(x: 0, y: nBotY), control: CGPoint(x: nHalfW * 0.78, y: nBotY - 1.0))
        nosePath.addQuadCurve(to: CGPoint(x: -nHalfW, y: nTopY), control: CGPoint(x: -nHalfW * 0.78, y: nBotY - 1.0))
        nosePath.closeSubpath()
        poseNoseRGBA(coat).setFill(in: ctx)
        ctx.addPath(nosePath); ctx.fillPath()
        if coat != .classicBlack {
            let rimColN: RGBA = isNaonao ? RGBA.hex(0xC46E7B, 0.88) : (isDevon ? RGBA.hex(0xA65E65, 0.86) : (isGougou ? RGBA.hex(0x8E636C, 0.84) : (isYige ? RGBA.hex(0x1D1F21, 0.94) : (isDobby ? RGBA.hex(0x221F1E, 0.90) : (isTagore ? RGBA.hex(0x0D0C0C, 0.90) : RGBA.hex(0x36393E, 0.85))))))
            rimColN.setStroke(in: ctx)
            ctx.setLineWidth(isYige ? 1.15 : 0.95)
            ctx.addPath(nosePath); ctx.strokePath()
        }
        if isDatou {
            // Crisp signature dark beauty mole on upper-left edge of Datou's sakura-pink nose!
            RGBA.hex(0x35261E, 0.98).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -3.5, y: 5.9, width: 2.9, height: 2.9))
        } else if isTagore {
            RGBA.hex(0x4E4A4A, 0.90).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.8, y: nTopY + 0.4, width: 3.4, height: 1.2))
        } else if isGougou || isDevon {
            RGBA.hex(0xFAD4DA, 0.72).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -1.8, y: nTopY + 0.35, width: 3.4, height: 1.15))
        }

        // Sweet upturned `:3` (`ω`) smile curves (high-contrast cream over Tagore's seal mask!)
        let mouthStroke: RGBA = (coat == .classicBlack)
            ? RGBA(0.84, 0.86, 0.88, 0.82)
            : (isTagore ? RGBA.hex(0xDDD1C5, 0.92) : (isDevon ? RGBA.hex(0x8C656A, 0.82) : (isDobby ? RGBA.hex(0x58524C, 0.82) : RGBA.hex(0x52555B, 0.86))))
        mouthStroke.setStroke(in: ctx)
        ctx.setLineWidth(isTagore ? 1.55 : 1.38)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: CGPoint(x: 0, y: 10.6)); ctx.addLine(to: CGPoint(x: 0, y: 12.8))
        ctx.move(to: CGPoint(x: -6.8, y: 12.6))
        ctx.addQuadCurve(to: CGPoint(x: 0, y: 12.8), control: CGPoint(x: -3.4, y: 16.2))
        ctx.addQuadCurve(to: CGPoint(x: 6.8, y: 12.6), control: CGPoint(x: 3.4, y: 16.2))
        ctx.strokePath()

        // Cute rosy mouth peek / sleeping tongue blep drawn AFTER `:3` so it stays unmistakably crisp!
        switch expression {
        case .blissfulStretch(let pulse):
            let peekH: CGFloat = 2.8 + pulse * 1.8
            let peek = CGMutablePath()
            peek.move(to: CGPoint(x: -2.9, y: 13.6))
            peek.addQuadCurve(to: CGPoint(x: 2.9, y: 13.6), control: CGPoint(x: 0, y: 13.6 + peekH * 1.55))
            peek.closeSubpath()
            RGBA.hex(0xF08297, 0.94).setFill(in: ctx)
            ctx.addPath(peek); ctx.fillPath()
        case .peacefulSleep(let showTinyBlep):
            if showTinyBlep {
                let blep = CGMutablePath()
                blep.move(to: CGPoint(x: -3.8, y: 13.8))
                blep.addCurve(to: CGPoint(x: 3.8, y: 13.8), control1: CGPoint(x: -3.4, y: 20.8), control2: CGPoint(x: 3.4, y: 20.8))
                blep.closeSubpath()
                RGBA.hex(0xF27D98, 0.96).setFill(in: ctx)
                ctx.addPath(blep); ctx.fillPath()
                RGBA.hex(0xC95672, 0.72).setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.addPath(blep); ctx.strokePath()
                // Tiny glossy tongue shine dot
                RGBA.white.withAlpha(0.65).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -1.4, y: 15.2, width: 2.0, height: 1.3))
            }
        }

        // 9. Whiskers (crinkled S-curve on Devon Rex, bilateral curved whiskers on all others!)
        if isDevon {
            RGBA.hex(0xFAF7F2, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.setLineCap(.round)
            for sign: CGFloat in [-1, 1] {
                let ws = max(0.65, sign < 0 ? (1.0 + yawSin * 0.28) : (1.0 - yawSin * 0.28))
                for (y0, xEnd, yEnd, wave): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                    ( 9.4, 27.0,  7.4, -1.7),
                    (12.2, 29.0, 11.4,  1.7),
                    (15.0, 25.5, 16.2, -1.5)
                ] {
                    let p0 = CGPoint(x: sign * 15.5 * ws, y: y0)
                    let p3 = CGPoint(x: sign * xEnd * ws, y: yEnd)
                    let c1 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.36, y: p0.y + wave)
                    let c2 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.80, y: p3.y - wave * 1.2)
                    ctx.move(to: p0); ctx.addCurve(to: p3, control1: c1, control2: c2)
                }
            }
            ctx.strokePath()
        } else {
            let whiskerCol: RGBA = (coat == .classicBlack || isSlim || isNaonao || isExotic || isTagore || isYige || isDobby || isDatou || isGougou)
                ? RGBA.hex((isTagore || isGougou) ? 0xFFFFFF : 0xF5F7F7, isTagore ? 0.94 : (isGougou ? 0.92 : 0.85))
                : RGBA.hex(0x787E86, 0.58)
            whiskerCol.setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.setLineCap(.round)
            for sign: CGFloat in [-1, 1] {
                let ws = max(0.62, sign < 0 ? (1.0 + yawSin * 0.28) : (1.0 - yawSin * 0.28))
                for (y0, xEnd, yEnd): (CGFloat, CGFloat, CGFloat) in [
                    ( 9.2, 41.0,  6.8),
                    (12.6, 42.5, 12.4),
                    (16.0, 40.0, 17.8)
                ] {
                    ctx.move(to: CGPoint(x: sign * 24.5 * ws, y: y0))
                    ctx.addQuadCurve(
                        to: CGPoint(x: sign * xEnd * ws, y: yEnd),
                        control: CGPoint(x: sign * ((24.5 + xEnd) * 0.5) * ws, y: (y0 + yEnd) * 0.5 - 0.8)
                    )
                }
            }
            ctx.strokePath()
        }
        ctx.restoreGState()

        // 10. Wearable 2.5D Hat
        if physics.assignedHat != .none {
            drawHatGraphic(
                in: ctx,
                hat: physics.assignedHat,
                coat: coat,
                yawRad: yawRad,
                pitchRad: pitchRad,
                centerOffset: .zero,
                bounceY: 0,
                scale: 0.94,
                time: physics.time,
                headTilt: physics.headTilt.value
            )
        }
        ctx.restoreGState()
    }

    /// Bespoke 3-bean front mitten paw (matching `drawBellyUpBuddy` coat-accurate beans & Yige toe tufts!)
    static func drawPoseMittenPaw(
        in ctx: CGContext,
        at pt: CGPoint,
        angle: CGFloat,
        scale: CGFloat = 1.0,
        coat: CatCoatTheme
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)
        let pawFill: RGBA = isDarkRim ? catBlackRGBA : pawRGBA(coat)
        let pawRim: RGBA = isYige ? RGBA.hex(0xB4BECC, 0.50) : poseOuterRimRGBA(coat)
        let beans = posePawBeanColors(coat)

        ctx.saveGState()
        ctx.translateBy(x: pt.x, y: pt.y)
        ctx.rotate(by: angle)
        ctx.scaleBy(x: scale, y: scale)

        let rect = CGRect(x: -9.8, y: -8.0, width: 19.6, height: 16.8)
        pawFill.setFill(in: ctx)
        ctx.fillEllipse(in: rect)
        pawRim.setStroke(in: ctx)
        ctx.setLineWidth(isDarkRim ? 1.5 : 1.05)
        ctx.strokeEllipse(in: rect)

        if isYige {
            RGBA.hex(0xFFFFFF, 0.98).setFill(in: ctx)
            for sDir: CGFloat in [-1.0, 1.0] {
                let tw = CGMutablePath()
                tw.move(to: CGPoint(x: sDir * 8.2, y: -2.0))
                tw.addQuadCurve(to: CGPoint(x: sDir * 12.2, y: -0.5), control: CGPoint(x: sDir * 10.6, y: -1.8))
                tw.addQuadCurve(to: CGPoint(x: sDir * 8.0, y: 1.4), control: CGPoint(x: sDir * 10.0, y: 1.0))
                tw.closeSubpath()
                ctx.addPath(tw); ctx.fillPath()
            }
        }

        beans.shade.setFill(in: ctx)
        ctx.fillEllipse(in: isYige ? CGRect(x: -3.7, y: -1.2, width: 7.4, height: 5.5) : CGRect(x: -3.3, y: -0.4, width: 6.6, height: 4.8))
        if isYige {
            for (bx, by): (CGFloat, CGFloat) in [(-4.4, -3.6), (0.0, -4.6), (4.4, -3.6)] {
                ctx.fillEllipse(in: CGRect(x: bx - 2.05, y: by - 1.95, width: 4.1, height: 3.9))
            }
        }
        beans.fill.setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -3.0, y: -0.6, width: 6.0, height: 4.3))
        for (bx, by): (CGFloat, CGFloat) in [(-4.4, -3.6), (0.0, -4.6), (4.4, -3.6)] {
            ctx.fillEllipse(in: CGRect(x: bx - 1.55, y: by - 1.45, width: 3.1, height: 2.9))
        }
        ctx.restoreGState()
    }

    /// Bespoke 4-bean elongated bunny hind foot (`后jiojio`, matching `drawBellyUpBuddy` lines 10972-11010!)
    static func drawPoseHindBunnyFoot(
        in ctx: CGContext,
        at pt: CGPoint,
        angle: CGFloat,
        scale: CGFloat = 1.0,
        coat: CatCoatTheme
    ) {
        let isDarkRim = (coat == .classicBlack)
        let isYige = (coat == .chinchillaYige)
        let pawFill: RGBA = isDarkRim ? catBlackRGBA : pawRGBA(coat)
        let pawRim: RGBA = isYige ? RGBA.hex(0xB4BECC, 0.50) : poseOuterRimRGBA(coat)
        let beans = posePawBeanColors(coat)

        ctx.saveGState()
        ctx.translateBy(x: pt.x, y: pt.y)
        ctx.rotate(by: angle)
        ctx.scaleBy(x: scale, y: scale)

        let footRect = CGRect(x: -9.8, y: -12.0, width: 19.6, height: 24.0)
        pawFill.setFill(in: ctx)
        ctx.fillEllipse(in: footRect)
        pawRim.setStroke(in: ctx)
        ctx.setLineWidth(isDarkRim ? 1.5 : 1.10)
        ctx.strokeEllipse(in: footRect)

        beans.shade.setFill(in: ctx)
        ctx.fillEllipse(in: isYige ? CGRect(x: -4.4, y: -0.1, width: 8.8, height: 6.8) : CGRect(x: -4.1, y: 0.8, width: 8.2, height: 6.0))
        if isYige {
            for (bx, by, rotB): (CGFloat, CGFloat, CGFloat) in [
                (-5.0, -3.4, -0.28), (-1.7, -5.8, -0.08), (1.7, -5.8, 0.08), (5.0, -3.4, 0.28)
            ] {
                ctx.saveGState(); ctx.translateBy(x: bx, y: by); ctx.rotate(by: rotB)
                ctx.fillEllipse(in: CGRect(x: -2.15, y: -2.55, width: 4.3, height: 5.1))
                ctx.restoreGState()
            }
        }
        beans.fill.setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -3.7, y: 0.6, width: 7.4, height: 5.4))
        for (bx, by, rotB): (CGFloat, CGFloat, CGFloat) in [
            (-5.0, -3.4, -0.28), (-1.7, -5.8, -0.08), (1.7, -5.8, 0.08), (5.0, -3.4, 0.28)
        ] {
            ctx.saveGState(); ctx.translateBy(x: bx, y: by); ctx.rotate(by: rotB)
            ctx.fillEllipse(in: CGRect(x: -1.65, y: -2.05, width: 3.3, height: 4.1))
            ctx.restoreGState()
        }
        ctx.restoreGState()
    }

    static func drawPoseCurvedTail(
        in ctx: CGContext,
        root: CGPoint,
        c1: CGPoint,
        c2: CGPoint,
        tip: CGPoint,
        width: CGFloat,
        coat: CatCoatTheme
    ) {
        if coat == .chinchillaYige || coat == .ragdollTagore {
            // Zero-self-intersection scalloped plush cloud plume tail (clean around tight `?` hairpin bends & tip!)
            let isYige = (coat == .chinchillaYige)
            let rimCol: RGBA = isYige ? RGBA.hex(0xB4BECC, 0.56) : RGBA.hex(0x231711, 0.72)
            let fillCol: RGBA = isYige ? RGBA.hex(0xFAFBFD, 0.99) : RGBA.hex(0x36261E, 0.98)
            let innerGlow: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.92) : RGBA.hex(0x4E392D, 0.52)

            func cubicPt(_ t: CGFloat) -> CGPoint {
                let u = 1.0 - t
                return CGPoint(
                    x: u*u*u*root.x + 3*u*u*t*c1.x + 3*u*t*t*c2.x + t*t*t*tip.x,
                    y: u*u*u*root.y + 3*u*u*t*c1.y + 3*u*t*t*c2.y + t*t*t*tip.y
                )
            }
            let puffCount = 13
            var puffs: [(pt: CGPoint, r: CGFloat)] = []
            puffs.reserveCapacity(puffCount + 1)
            for i in 0...puffCount {
                let t = CGFloat(i) / CGFloat(puffCount)
                let pt = cubicPt(t)
                // Full fluffy plume silhouette swelling smoothly toward mid-tip and tapering softly at the very tip
                let env: CGFloat = sin(min(1.0, t * 0.86 + 0.14) * .pi)
                let scallop: CGFloat = 1.0 + sin(t * .pi * 9.0) * 0.08
                let r = (width * (0.62 + 0.34 * env)) * scallop
                puffs.append((pt, r))
            }

            ctx.saveGState()
            // Pass 1: Soft outer rim around overlapping puffs
            rimCol.setFill(in: ctx)
            for pf in puffs {
                let rr = pf.r + 1.15
                ctx.fillEllipse(in: CGRect(x: pf.pt.x - rr, y: pf.pt.y - rr, width: rr * 2.0, height: rr * 2.0))
            }
            // Pass 2: Seamless fluffy core fill
            fillCol.setFill(in: ctx)
            for pf in puffs {
                ctx.fillEllipse(in: CGRect(x: pf.pt.x - pf.r, y: pf.pt.y - pf.r, width: pf.r * 2.0, height: pf.r * 2.0))
            }
            // Pass 3: Soft volumetric fur sheen down centerline (no offset self-intersection!)
            innerGlow.setStroke(in: ctx)
            ctx.setLineWidth(width * 0.42)
            ctx.setLineCap(.round)
            ctx.move(to: cubicPt(0.12))
            ctx.addCurve(to: cubicPt(0.88), control1: c1, control2: c2)
            ctx.strokePath()
            ctx.restoreGState()
            return
        }
        let isDarkRim = (coat == .classicBlack)
        let tailBase: RGBA = (coat == .orangeWhite) ? RGBA.hex(0xD88D45) : earTailRGBA(coat)

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        if isDarkRim {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(width + blackOutlineWidth * 2.0)
            ctx.move(to: root)
            ctx.addCurve(to: tip, control1: c1, control2: c2)
            ctx.strokePath()
        } else {
            poseOuterRimRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(width + 1.8)
            ctx.move(to: root)
            ctx.addCurve(to: tip, control1: c1, control2: c2)
            ctx.strokePath()
        }

        tailBase.setStroke(in: ctx)
        ctx.setLineWidth(width)
        ctx.move(to: root)
        ctx.addCurve(to: tip, control1: c1, control2: c2)
        ctx.strokePath()

        // Zero-clip flush tail stripes/ripples + rounded tip cap (eliminates per-frame `copy(strokingWithWidth:)` + `ctx.clip()`)
        if let strokeCol = poseStripeColor(coat) {
            strokeCol.setStroke(in: ctx)
            ctx.setLineWidth(3.4)
            ctx.setLineCap(.butt)
            let halfRing = width * 0.465
            for rt: CGFloat in [0.20, 0.40, 0.60, 0.78] {
                let u = 1.0 - rt
                let p = CGPoint(
                    x: u*u*u*root.x + 3*u*u*rt*c1.x + 3*u*rt*rt*c2.x + rt*rt*rt*tip.x,
                    y: u*u*u*root.y + 3*u*u*rt*c1.y + 3*u*rt*rt*c2.y + rt*rt*rt*tip.y
                )
                let dx = 3*u*u*(c1.x - root.x) + 6*u*rt*(c2.x - c1.x) + 3*rt*rt*(tip.x - c2.x)
                let dy = 3*u*u*(c1.y - root.y) + 6*u*rt*(c2.y - c1.y) + 3*rt*rt*(tip.y - c2.y)
                let len = max(0.001, hypot(dx, dy))
                let tx = dx / len, ty = dy / len
                let nx = -ty * halfRing, ny = tx * halfRing
                ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                ctx.addQuadCurve(
                    to: CGPoint(x: p.x - nx, y: p.y - ny),
                    control: CGPoint(x: p.x + tx * 0.8, y: p.y + ty * 0.8)
                )
            }
            ctx.strokePath()
        } else if coat == .devonRex {
            // 3 subtle wavy rex ripples along Devon Rex's slender cocoa-taupe whip tail!
            RGBA.hex(0x4E3B2E, 0.34).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.setLineCap(.round)
            for rt: CGFloat in [0.28, 0.52, 0.74] {
                let u = 1.0 - rt
                let p = CGPoint(
                    x: u*u*u*root.x + 3*u*u*rt*c1.x + 3*u*rt*rt*c2.x + rt*rt*rt*tip.x,
                    y: u*u*u*root.y + 3*u*u*rt*c1.y + 3*u*rt*rt*c2.y + rt*rt*rt*tip.y
                )
                let dx = 3*u*u*(c1.x - root.x) + 6*u*rt*(c2.x - c1.x) + 3*rt*rt*(tip.x - c2.x)
                let dy = 3*u*u*(c1.y - root.y) + 6*u*rt*(c2.y - c1.y) + 3*rt*rt*(tip.y - c2.y)
                let len = max(0.001, hypot(dx, dy))
                let tx = dx / len, ty = dy / len
                let nx = -ty * (width * 0.42), ny = tx * (width * 0.42)
                ctx.move(to: CGPoint(x: p.x - nx, y: p.y - ny))
                ctx.addCurve(
                    to: CGPoint(x: p.x + nx, y: p.y + ny),
                    control1: CGPoint(x: p.x - nx * 0.35 - tx * 1.4, y: p.y - ny * 0.35 - ty * 1.4),
                    control2: CGPoint(x: p.x + nx * 0.35 + tx * 1.4, y: p.y + ny * 0.35 + ty * 1.4)
                )
            }
            ctx.strokePath()
        }

        // Coat-accurate rounded tail-tip cap!
        let tipCapCol: RGBA?
        let tipBackFrac: CGFloat
        switch coat {
        case .goldenDatou:     tipCapCol = RGBA.hex(0x1B1714, 0.96); tipBackFrac = 0.28
        case .blueWhiteGougou: tipCapCol = RGBA.hex(0x2A2E36, 0.94); tipBackFrac = 0.22
        case .devonRex:        tipCapCol = RGBA.hex(0x4B382B, 0.94); tipBackFrac = 0.20
        case .exoticMimi:      tipCapCol = RGBA.hex(0x1F1A15, 0.94); tipBackFrac = 0.24
        case .tabbyMittens, .tabbyNaonao: tipCapCol = RGBA.hex(0x181716, 0.92); tipBackFrac = 0.20
        case .munchkinDobby:   tipCapCol = RGBA.hex(0x635C55, 0.84); tipBackFrac = 0.20
        case .orangeWhite:     tipCapCol = RGBA.hex(0xFAF8F2, 0.94); tipBackFrac = 0.22
        case .silverShaded:    tipCapCol = RGBA.hex(0x636870, 0.50); tipBackFrac = 0.20
        case .silverWuhua:     tipCapCol = RGBA.hex(0x787E87, 0.44); tipBackFrac = 0.20
        default:               tipCapCol = nil; tipBackFrac = 0.20
        }
        if let tipCapCol {
            let tdx = tip.x - c2.x
            let tdy = tip.y - c2.y
            let tLen = max(0.001, hypot(tdx, tdy))
            let backPt = CGPoint(
                x: tip.x - (tdx / tLen) * (width * tipBackFrac),
                y: tip.y - (tdy / tLen) * (width * tipBackFrac)
            )
            tipCapCol.setStroke(in: ctx)
            ctx.setLineWidth(width * 0.98)
            ctx.setLineCap(.round)
            ctx.move(to: backPt)
            ctx.addLine(to: tip)
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

}

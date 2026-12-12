import AppKit
import CoreGraphics
import CoreText

extension CatRenderer {

    // MARK: - Keyboard Legend Fonts & Colors

    private static let fontKeyLegendSingle = NSFont.systemFont(ofSize: 5.2, weight: .semibold) as CTFont
    private static let fontKeyLegendMulti  = NSFont.systemFont(ofSize: 4.2, weight: .semibold) as CTFont
    private static let cgColorKeyLegendDark      = RGBA(0.14, 0.14, 0.16, 0.78).cgColor
    private static let cgColorKeyLegendLight     = RGBA(0.88, 0.90, 0.92, 0.82).cgColor
    private static let cgColorKeyLegendHollyGold = RGBA.hex(0xE8C66A, 0.94).cgColor
    private static let cgColorKeyLegendHollyDark = RGBA.hex(0x2C221A, 0.86).cgColor

    /// Draws ONLY pointer device (mini mouse or 2.5D Magic Trackpad) in active logical canvas coordinates.
    static func drawPointerLayer(
        in ctx: CGContext,
        physics: CatPhysics,
        isDuo: Bool,
        flipped: Bool
    ) {
        ctx.saveGState()
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)

        let settings = CatSettings.shared
        let spacing = settings.duoSpacing.points
        let kbDuoOffsetX: CGFloat = 4.0 + spacing * 0.5
        let canvasWidth = isDuo ? CatPhysics.duoCanvasSize.width : CatPhysics.soloCanvasSize.width
        if flipped {
            ctx.translateBy(x: canvasWidth, y: 0)
            ctx.scaleBy(x: -1, y: 1)
        }

        let kbOffsetX: CGFloat = isDuo ? kbDuoOffsetX : 0.0
        if kbOffsetX != 0 {
            ctx.translateBy(x: kbOffsetX, y: 0)
        }
        if settings.effectiveUsesTrackpad {
            drawTrackpad(in: ctx, physics: physics, theme: settings.keyboardTheme, eyeTheme: settings.eyeTheme)
        } else {
            drawMouse(in: ctx, physics: physics, theme: settings.keyboardTheme)
        }
        ctx.restoreGState()
    }

    /// Draws angled 65% mechanical keyboard (+ festive/night desk props, and optionally pointer device)
    /// in active logical canvas coordinates (`360x320` solo, `(368+spacing)x320` duo), handling `flipped` mirror and `kbOffsetX` identically to `draw`.
    static func drawDeskLayer(
        in ctx: CGContext,
        physics: CatPhysics,
        isDuo: Bool,
        flipped: Bool,
        includePointer: Bool = true,
        skipKeyGlow: Bool = false
    ) {
        ctx.saveGState()
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)

        let settings = CatSettings.shared
        let spacing = settings.duoSpacing.points
        let kbDuoOffsetX: CGFloat = 4.0 + spacing * 0.5
        let canvasWidth = isDuo ? CatPhysics.duoCanvasSize.width : CatPhysics.soloCanvasSize.width
        if flipped {
            ctx.translateBy(x: canvasWidth, y: 0)
            ctx.scaleBy(x: -1, y: 1)
        }

        let kbOffsetX: CGFloat = isDuo ? kbDuoOffsetX : 0.0
        if kbOffsetX != 0 {
            ctx.translateBy(x: kbOffsetX, y: 0)
        }
        if includePointer {
            let usesTrackpad = settings.effectiveUsesTrackpad
            if usesTrackpad {
                drawTrackpad(in: ctx, physics: physics, theme: settings.keyboardTheme, eyeTheme: settings.eyeTheme)
            } else {
                drawMouse(in: ctx, physics: physics, theme: settings.keyboardTheme)
            }
        }
        drawKeyboard(
            in: ctx,
            physics: physics,
            theme: settings.keyboardTheme,
            eyeTheme: settings.eyeTheme,
            showLegends: settings.showKeyLegends,
            flipped: flipped,
            marquee: physics.isMarqueeAnimating,
            skipKeyGlow: skipKeyGlow
        )
        if settings.effectiveChristmasActive && settings.christmasDeskDecor {
            ChristmasStageRenderer.drawDeskFestiveProps(
                in: ctx,
                controller: ChristmasStageController.shared,
                physics: physics,
                isDuo: isDuo
            )
        }
        if NightCompanionRenderer.isVisible(settings: settings) {
            let steamAlpha = NightCompanionRenderer.effectiveNightSteamAlpha(
                idleSeconds: physics.lastIdleSeconds,
                isDeeplySettled: physics.isDeeplySettled
            )
            NightCompanionRenderer.draw(
                in: ctx,
                time: physics.time,
                steamAlpha: steamAlpha,
                isDuo: isDuo,
                duoSpacing: spacing,
                flipped: flipped
            )
        }
        ctx.restoreGState()
    }


    // MARK: - Mini White Mouse

    private static func drawMouse(in ctx: CGContext, physics: CatPhysics, theme: KeyboardTheme) {
        let center = CGPoint(
            x: CatPhysics.mouseBaseCenter.x + physics.mouseOffset.point.x,
            y: CatPhysics.mouseBaseCenter.y + physics.mouseOffset.point.y
        )
        let midPress = max(0, min(1, physics.mousePressMiddle.value))
        let pressShift = max(physics.mousePressLeft.value, max(physics.mousePressRight.value, midPress)) * 1.6

        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y + pressShift)
        ctx.rotate(by: 0.22) // angled naturally for the cat's right paw (facing the cat!)

        // Soft underside shadow
        ctx.setFillColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.24)
        ctx.fillEllipse(in: CGRect(x: -13.5, y: -13.5 + 4.0, width: 27, height: 31))

        let bodyRect = CGRect(x: -13.5, y: -16.5, width: 27, height: 33)
        let bodyColor: RGBA
        let borderColor: RGBA
        let wheelColor: RGBA
        switch theme {
        case .classicMilk:
            bodyColor = RGBA(0.955, 0.950, 0.925, 1.0)
            borderColor = RGBA(0.14, 0.14, 0.16, 1.0)
            wheelColor = RGBA(0.96, 0.69, 0.16, 1.0)
        case .midnightHacker:
            bodyColor = RGBA(0.20, 0.21, 0.24, 1.0)
            borderColor = RGBA(0.08, 0.08, 0.10, 1.0)
            wheelColor = RGBA(0.78, 0.95, 0.25, 1.0)
        case .retroCream:
            bodyColor = RGBA(0.89, 0.87, 0.82, 1.0)
            borderColor = RGBA(0.20, 0.19, 0.18, 1.0)
            wheelColor = RGBA(0.88, 0.42, 0.24, 1.0)
        case .christmasHolly:
            bodyColor = RGBA.hex(0xF7F3E8)
            borderColor = RGBA.hex(0x183626)
            wheelColor = RGBA.hex(0xB8292F)
        }

        // Mouse body (palm-rest dome toward cat at top, click buttons & scroll wheel away from cat at bottom!)
        bodyColor.setFill(in: ctx)
        ctx.fillEllipse(in: bodyRect)

        // Subtle click flash highlight (cat-facing: left button = inner right side, right button = outer left side!)
        let clickFlashRGBA = (theme == .christmasHolly) ? RGBA.hex(0xE8C66A, 0.45) : RGBA(0.79, 0.95, 0.25, 0.38)
        if physics.mousePressLeft.value > 0.05 {
            ctx.saveGState()
            ctx.addEllipse(in: bodyRect)
            ctx.clip()
            clickFlashRGBA.withAlpha(clickFlashRGBA.a * physics.mousePressLeft.value).setFill(in: ctx)
            ctx.fill(CGRect(x: 0, y: 0, width: 14, height: 17))
            ctx.restoreGState()
        }
        if physics.mousePressRight.value > 0.05 {
            ctx.saveGState()
            ctx.addEllipse(in: bodyRect)
            ctx.clip()
            clickFlashRGBA.withAlpha(clickFlashRGBA.a * physics.mousePressRight.value).setFill(in: ctx)
            ctx.fill(CGRect(x: -14, y: 0, width: 14, height: 17))
            ctx.restoreGState()
        }

        // Button split seam pointing forward (bottom, away from cat!)
        borderColor.withAlpha(0.32).setStroke(in: ctx)
        ctx.setLineWidth(1.05)
        ctx.move(to: CGPoint(x: 0, y: 16))
        ctx.addLine(to: CGPoint(x: 0, y: 1.5))
        ctx.strokePath()

        // Signature amber scroll wheel on the front (bottom) half facing away from cat
        let wheelRect = CGRect(x: -1.9, y: 2.5 + midPress * 1.3, width: 3.8, height: max(5.6, 8.5 - midPress * 1.4))
        let wheelPath = CGPath(roundedRect: wheelRect, cornerWidth: 1.9, cornerHeight: 1.9, transform: nil)
        let activeWheelColor = midPress > 0.05 ? wheelColor.blended(with: .white, t: midPress * 0.45) : wheelColor
        activeWheelColor.setFill(in: ctx)
        ctx.addPath(wheelPath)
        ctx.fillPath()
        if midPress > 0.05 {
            let wheelRing = (theme == .christmasHolly) ? RGBA.hex(0xE8C66A, 0.88 * midPress) : RGBA(0.79, 0.95, 0.25, 0.85 * midPress)
            wheelRing.setStroke(in: ctx)
            ctx.setLineWidth(1.2)
            ctx.addPath(wheelPath)
            ctx.strokePath()
        }

        // Outer crisp outline
        borderColor.setStroke(in: ctx)
        ctx.setLineWidth(1.7)
        ctx.strokeEllipse(in: bodyRect)

        ctx.restoreGState()
    }

    // MARK: - Sleek 2.5D Glass Magic Trackpad

    private struct TrackpadCacheKey: Equatable {
        let theme: KeyboardTheme
        let scale: CGSize
    }

    private struct TrackpadArtwork {
        let key: TrackpadCacheKey
        let bitmap: KeyboardBitmap
        let glassPath: CGPath
    }

    // Cached BGRA8888 Magic Trackpad base keyed by (theme, scale) — zero per-frame vector cost when idle!
    private static var trackpadArtwork: TrackpadArtwork?
    private static let trackpadCenter = CGPoint(x: 76.0, y: 255.0)

    private static func trackpadDeckPoint(u: CGFloat, v: CGFloat) -> CGPoint {
        let tl = CGPoint(x: 56.5, y: 237.0)
        let tr = CGPoint(x: 98.5, y: 240.5)
        let bl = CGPoint(x: 52.5, y: 269.5)
        let br = CGPoint(x: 96.5, y: 273.0)
        let topX = tl.x + (tr.x - tl.x) * u
        let topY = tl.y + (tr.y - tl.y) * u
        let botX = bl.x + (br.x - bl.x) * u
        let botY = bl.y + (br.y - bl.y) * u
        return CGPoint(x: topX + (botX - topX) * v, y: topY + (botY - topY) * v)
    }

    private static func currentRasterScale(in ctx: CGContext) -> CGSize {
        let transform = ctx.userSpaceToDeviceSpaceTransform
        func snap(_ value: CGFloat) -> CGFloat { min(4, max(1, (value * 4).rounded(.up) / 4)) }
        return CGSize(width: snap(hypot(transform.a, transform.b)),
                      height: snap(hypot(transform.c, transform.d)))
    }

    private static func makeTrackpadArtwork(key: TrackpadCacheKey) -> TrackpadArtwork? {
        // Sleek rectangular 1.42:1 Apple Magic Trackpad housing & edge-to-edge glass deck beside the 65% board
        let rTL = trackpadDeckPoint(u: -0.15, v: -0.03)
        let rTR = trackpadDeckPoint(u: 1.01, v: -0.03)
        let rBR = trackpadDeckPoint(u: 1.01, v: 1.03)
        let rBL = trackpadDeckPoint(u: -0.15, v: 1.03)

        let backDepth: CGFloat = 2.4
        let frontDepth: CGFloat = 3.6
        let wTL = CGPoint(x: rTL.x, y: rTL.y + backDepth)
        let wTR = CGPoint(x: rTR.x, y: rTR.y + backDepth)
        let wBR = CGPoint(x: rBR.x, y: rBR.y + frontDepth)
        let wBL = CGPoint(x: rBL.x, y: rBL.y + frontDepth)

        let outerShadow = roundedQuadPath(
            tl: CGPoint(x: wTL.x - 0.6, y: wTL.y + 2.2),
            tr: CGPoint(x: wTR.x + 0.6, y: wTR.y + 2.2),
            br: CGPoint(x: wBR.x + 0.8, y: wBR.y + 3.0),
            bl: CGPoint(x: wBL.x - 0.8, y: wBL.y + 3.0),
            radius: 5.8
        )
        let coreShadow = roundedQuadPath(
            tl: CGPoint(x: wTL.x, y: wTL.y + 1.2),
            tr: CGPoint(x: wTR.x, y: wTR.y + 1.2),
            br: CGPoint(x: wBR.x, y: wBR.y + 1.8),
            bl: CGPoint(x: wBL.x, y: wBL.y + 1.8),
            radius: 5.2
        )
        let wedgePath = roundedQuadPath(tl: wTL, tr: wTR, br: wBR, bl: wBL, radius: 4.8)
        let rimPath = roundedQuadPath(tl: rTL, tr: rTR, br: rBR, bl: rBL, radius: 4.5)

        let gTL = trackpadDeckPoint(u: -0.095, v: 0.025)
        let gTR = trackpadDeckPoint(u: 0.960, v: 0.025)
        let gBR = trackpadDeckPoint(u: 0.960, v: 0.965)
        let gBL = trackpadDeckPoint(u: -0.095, v: 0.965)
        let glassPath = roundedQuadPath(tl: gTL, tr: gTR, br: gBR, bl: gBL, radius: 3.6)

        let wedgeTop: RGBA
        let wedgeBot: RGBA
        let wedgeBorder: RGBA
        let rimFill: RGBA
        let rimCatchlight: RGBA
        let glassTop: RGBA
        let glassBot: RGBA
        let glassSeam: RGBA
        let lusterAlpha: CGFloat

        switch key.theme {
        case .classicMilk:
            wedgeTop = RGBA(0.77, 0.79, 0.83, 1.0)
            wedgeBot = RGBA(0.58, 0.60, 0.65, 1.0)
            wedgeBorder = RGBA(0.16, 0.17, 0.20, 0.68)
            rimFill = RGBA(0.86, 0.88, 0.91, 1.0)
            rimCatchlight = RGBA(1.0, 1.0, 1.0, 0.84)
            glassTop = RGBA(0.978, 0.980, 0.986, 1.0)
            glassBot = RGBA(0.932, 0.939, 0.950, 1.0)
            glassSeam = RGBA(0.65, 0.68, 0.73, 0.56)
            lusterAlpha = 0.42
        case .midnightHacker:
            wedgeTop = RGBA(0.15, 0.16, 0.19, 1.0)
            wedgeBot = RGBA(0.07, 0.08, 0.10, 1.0)
            wedgeBorder = RGBA(0.04, 0.04, 0.06, 0.92)
            rimFill = RGBA(0.28, 0.30, 0.35, 1.0)
            rimCatchlight = RGBA(0.68, 0.72, 0.80, 0.42)
            glassTop = RGBA(0.182, 0.192, 0.222, 1.0)
            glassBot = RGBA(0.132, 0.140, 0.166, 1.0)
            glassSeam = RGBA(0.07, 0.08, 0.10, 0.86)
            lusterAlpha = 0.07
        case .retroCream:
            wedgeTop = RGBA(0.73, 0.70, 0.64, 1.0)
            wedgeBot = RGBA(0.53, 0.50, 0.45, 1.0)
            wedgeBorder = RGBA(0.20, 0.19, 0.17, 0.72)
            rimFill = RGBA(0.83, 0.80, 0.74, 1.0)
            rimCatchlight = RGBA(1.0, 0.98, 0.93, 0.74)
            glassTop = RGBA(0.942, 0.926, 0.882, 1.0)
            glassBot = RGBA(0.886, 0.866, 0.814, 1.0)
            glassSeam = RGBA(0.60, 0.57, 0.51, 0.58)
            lusterAlpha = 0.32
        case .christmasHolly:
            wedgeTop = RGBA.hex(0x183626)
            wedgeBot = RGBA.hex(0x0F2419)
            wedgeBorder = RGBA.hex(0x07130C, 0.92)
            rimFill = RGBA.hex(0x234B35)
            rimCatchlight = RGBA.hex(0xE8C66A, 0.86)
            glassTop = RGBA.hex(0x254F38)
            glassBot = RGBA.hex(0x163424)
            glassSeam = RGBA.hex(0xE8C66A, 0.46)
            lusterAlpha = 0.16
        }

        let bounds = outerShadow.boundingBoxOfPath.union(rimPath.boundingBoxOfPath).insetBy(dx: -3, dy: -3)
        guard let bitmap = KeyboardBitmap(bounds: bounds, scale: key.scale, draw: { tctx in
            // 1. Soft dual-layer drop shadow
            tctx.setFillColor(red: 0, green: 0, blue: 0, alpha: 0.12)
            tctx.addPath(outerShadow)
            tctx.fillPath()
            tctx.setFillColor(red: 0, green: 0, blue: 0, alpha: 0.18)
            tctx.addPath(coreShadow)
            tctx.fillPath()

            // 2. Anodized aluminum lower wedge housing
            tctx.saveGState()
            tctx.addPath(wedgePath)
            tctx.clip()
            if let wGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [wedgeTop.cgColor, wedgeBot.cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                tctx.drawLinearGradient(
                    wGrad,
                    start: CGPoint(x: rTL.x, y: rTL.y),
                    end: CGPoint(x: wBR.x, y: wBR.y),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            }
            tctx.restoreGState()

            wedgeBorder.setStroke(in: tctx)
            tctx.setLineWidth(1.05)
            tctx.addPath(wedgePath)
            tctx.strokePath()

            // 3. Brushed aluminum chamfered upper rim + specular top catchlight
            rimFill.setFill(in: tctx)
            tctx.addPath(rimPath)
            tctx.fillPath()

            wedgeBorder.withAlpha((key.theme == .midnightHacker || key.theme == .christmasHolly) ? 0.82 : 0.45).setStroke(in: tctx)
            tctx.setLineWidth(0.85)
            tctx.addPath(rimPath)
            tctx.strokePath()

            rimCatchlight.setStroke(in: tctx)
            tctx.setLineWidth(0.75)
            tctx.setLineCap(.round)
            tctx.move(to: CGPoint(x: rTL.x + 3.2, y: rTL.y + 0.45))
            tctx.addLine(to: CGPoint(x: rTR.x - 3.2, y: rTR.y + 0.45))
            tctx.strokePath()

            // 4. Frosted silver-white / matte space-black multi-touch glass deck
            tctx.saveGState()
            tctx.addPath(glassPath)
            tctx.clip()
            if let gGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [glassTop.cgColor, glassBot.cgColor] as CFArray,
                locations: [0.0, 1.0]
            ) {
                tctx.drawLinearGradient(
                    gGrad,
                    start: gTL,
                    end: gBR,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            }
            // Subtle diagonal frosted glass sheen band
            if let sheenGrad = CGGradient(
                colorsSpace: sharedRGBSpace,
                colors: [
                    RGBA(1, 1, 1, lusterAlpha).cgColor,
                    RGBA(1, 1, 1, 0.0).cgColor
                ] as CFArray,
                locations: [0.0, 1.0]
            ) {
                tctx.drawLinearGradient(
                    sheenGrad,
                    start: gTL,
                    end: CGPoint(x: (gTL.x + gBR.x) * 0.54, y: (gTL.y + gBR.y) * 0.56),
                    options: []
                )
            }
            tctx.restoreGState()

            glassSeam.setStroke(in: tctx)
            tctx.setLineWidth(0.70)
            tctx.addPath(glassPath)
            tctx.strokePath()
        }) else {
            return nil
        }

        return TrackpadArtwork(key: key, bitmap: bitmap, glassPath: glassPath)
    }

    private static func drawTrackpad(
        in ctx: CGContext,
        physics: CatPhysics,
        theme: KeyboardTheme,
        eyeTheme: EyeColorTheme
    ) {
        let scale = currentRasterScale(in: ctx)
        let key = TrackpadCacheKey(theme: theme, scale: scale)
        if trackpadArtwork?.key != key {
            trackpadArtwork = makeTrackpadArtwork(key: key)
        }
        guard let artwork = trackpadArtwork else { return }

        let leftPress = max(0, min(1, physics.mousePressLeft.value))
        let rightPress = max(0, min(1, physics.mousePressRight.value))
        let midPress = max(0, min(1, physics.mousePressMiddle.value))
        let pressMax = max(leftPress, max(rightPress, midPress))
        let offset = physics.mouseOffset.point
        let moveMag = hypot(offset.x, offset.y)
        let moveEnergy = min(1.0, moveMag / 7.5)

        ctx.saveGState()
        if pressMax > 0.005 {
            // Subtle tactile Force-Touch deck dip on click
            ctx.translateBy(x: 0, y: pressMax * 0.95)
        }
        artwork.bitmap.draw(in: ctx)

        // Responsive touch/click glow ripple on the glass under the paw when clicking or gliding!
        let touchEnergy = max(moveEnergy * 0.82, pressMax)
        if physics.leftPawOnMouse && touchEnergy > 0.02 {
            let rawTouch = CGPoint(
                x: trackpadCenter.x + offset.x,
                y: trackpadCenter.y + offset.y
            )
            let touchPt = CGPoint(
                x: max(53.5, min(93.5, rawTouch.x)),
                y: max(240.5, min(269.5, rawTouch.y))
            )

            let baseEye = eyePrimaryRGBA(eyeTheme)
            let baseGlow: RGBA
            switch theme {
            case .midnightHacker:
                baseGlow = baseEye.blended(with: RGBA(0.76, 0.96, 0.28, 1.0), t: 0.35)
            case .classicMilk:
                baseGlow = baseEye.blended(with: RGBA(0.20, 0.62, 0.96, 1.0), t: 0.58)
            case .retroCream:
                baseGlow = baseEye.blended(with: RGBA(0.90, 0.48, 0.22, 1.0), t: 0.52)
            case .christmasHolly:
                baseGlow = baseEye.blended(with: RGBA.hex(0xF5D06A), t: 0.78)
            }
            let clickTint = rightPress > leftPress
                ? baseGlow.blended(with: (theme == .christmasHolly ? RGBA.hex(0xE8534A) : RGBA(0.96, 0.52, 0.24, 1.0)), t: 0.45)
                : baseGlow

            let touchAlphaBase: CGFloat = (theme == .midnightHacker || theme == .christmasHolly) ? 0.36 : 0.24

            ctx.saveGState()
            ctx.addPath(artwork.glassPath)
            ctx.clip()

            drawRadialGlow(
                in: ctx,
                center: touchPt,
                radius: 9.0 + moveEnergy * 2.5 + pressMax * 5.2,
                color: clickTint.withAlpha(touchAlphaBase * touchEnergy)
            )

            if pressMax > 0.02 {
                let rippleRadius = 4.8 + pressMax * 7.4
                let ringAlpha = ((theme == .midnightHacker || theme == .christmasHolly) ? 0.72 : 0.50) * pressMax
                clickTint.withAlpha(ringAlpha).setStroke(in: ctx)
                ctx.setLineWidth(1.2)
                ctx.strokeEllipse(in: CGRect(
                    x: touchPt.x - rippleRadius,
                    y: touchPt.y - rippleRadius * 0.78,
                    width: rippleRadius * 2.0,
                    height: rippleRadius * 1.56
                ))
            }

            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

    // MARK: - Mini Angled 65% Mechanical Keyboard (facing the cat!)

    private struct KeyboardBitmap {
        let image: CGImage
        let bounds: CGRect

        init?(bounds: CGRect, scale: CGSize, draw: (CGContext) -> Void) {
            let pixels = CGRect(x: bounds.minX * scale.width, y: bounds.minY * scale.height,
                                width: bounds.width * scale.width, height: bounds.height * scale.height).integral
            let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
            guard let ctx = CGContext(data: nil, width: Int(pixels.width), height: Int(pixels.height),
                                      bitsPerComponent: 8, bytesPerRow: Int(pixels.width) * 4, space: CatRenderer.sharedRGBSpace,
                                      bitmapInfo: bitmapInfo) else { return nil }
            ctx.translateBy(x: -pixels.minX, y: pixels.maxY)
            ctx.scaleBy(x: scale.width, y: -scale.height)
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)
            draw(ctx)
            guard let image = ctx.makeImage() else { return nil }
            self.image = image
            self.bounds = CGRect(x: pixels.minX / scale.width, y: pixels.minY / scale.height,
                                 width: pixels.width / scale.width, height: pixels.height / scale.height)
        }

        func draw(in ctx: CGContext) {
            ctx.saveGState()
            ctx.translateBy(x: bounds.minX, y: bounds.maxY)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(image, in: CGRect(origin: .zero, size: bounds.size))
            ctx.restoreGState()
        }
    }

    private struct KeyboardStyle: Equatable {
        let theme: KeyboardTheme
        let showLegends: Bool
        let flipped: Bool
        let scale: CGSize
    }

    private struct KeyLegendLayout {
        let line: CTLine
        let width: CGFloat
        let ascent: CGFloat
        let descent: CGFloat
        let transform: CGAffineTransform

        func draw(in ctx: CGContext) {
            ctx.saveGState()
            ctx.concatenate(transform)
            ctx.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
            ctx.textPosition = CGPoint(x: -width * 0.5, y: (ascent - descent) * 0.5)
            CTLineDraw(line, ctx)
            ctx.restoreGState()
        }
    }

    private struct KeyboardKeyArtwork {
        let key: PhysicalKey
        let center: CGPoint
        let path: CGPath
        let fill: RGBA
        let border: RGBA
        let legend: KeyLegendLayout?
        let su0: CGFloat
        let su1: CGFloat
        let sv0: CGFloat
        let sv1: CGFloat
    }

    private struct KeyboardArtwork {
        let style: KeyboardStyle
        let chassis: KeyboardBitmap?
        let idle: KeyboardBitmap?
        let keys: [KeyboardKeyArtwork]
        let keyIndexByKey: [PhysicalKey: Int]
        let deckCGColor: CGColor
        let deckPath: CGPath
        let deckStart: CGPoint
        let deckEnd: CGPoint
    }

    // Keep only the currently displayed keyboard (just 2 bitmaps: chassis + idle!).
    private static var keyboardArtwork: KeyboardArtwork?
    private static let marqueeTrailLocations: [CGFloat] = [0.0, 0.40, 0.70, 0.88, 1.0]
    private static var marqueeBandCache: [Int: CGGradient] = [:]

    private static func snappedKeyboardScale(_ raw: CGFloat) -> CGFloat {
        min(4.0, max(1.0, (raw * 4.0).rounded(.up) / 4.0))
    }

    private static func cachedMarqueeBandGradient(phase: CGFloat) -> CGGradient? {
        let buckets = 36
        var bucket = Int((phase * CGFloat(buckets)).rounded()) % buckets
        if bucket < 0 { bucket += buckets }
        if let hit = marqueeBandCache[bucket] { return hit }
        let hue = (CGFloat(bucket) / CGFloat(buckets)) + 0.52
        let base = hsvRGBA(hue: hue, saturation: 0.55, value: 1.0)
        let peakAlpha: CGFloat = 200.0 / 255.0
        let colors: [CGColor] = marqueeTrailLocations.map { s in
            let alpha = s <= 0.001 ? 0.0 : exp(-(1.0 - s) / 0.125) * peakAlpha
            return base.withAlpha(alpha).cgColor
        }
        guard let grad = CGGradient(
            colorsSpace: sharedRGBSpace,
            colors: colors as CFArray,
            locations: marqueeTrailLocations
        ) else { return nil }
        marqueeBandCache[bucket] = grad
        return grad
    }

    struct KeyGlowSprite {
        let image: CGImage
        let localRect: CGRect
    }

    private struct KeyGlowCacheStyle: Equatable {
        let theme: KeyboardTheme
        let eyeTheme: EyeColorTheme
        let showLegends: Bool
        let flipped: Bool
        let scale: CGFloat
    }

    private static var keyGlowSpriteCache: [PhysicalKey: KeyGlowSprite] = [:]
    private static var keyGlowCacheStyle: KeyGlowCacheStyle?

    /// Pre-renders a single depressed + backlit glowing keycap sprite (including its soft chartreuse halo)
    /// so `OverlayWindow` can composite active keys at 60 FPS purely on the GPU with 0% `deskLayer` CPU!
    static func cachedKeyGlowSprite(
        for key: PhysicalKey,
        theme: KeyboardTheme,
        eyeTheme: EyeColorTheme,
        showLegends: Bool,
        flipped: Bool,
        rasterScale: CGFloat
    ) -> KeyGlowSprite? {
        let scale = snappedKeyboardScale(rasterScale)
        let targetStyle = KeyGlowCacheStyle(
            theme: theme,
            eyeTheme: eyeTheme,
            showLegends: showLegends,
            flipped: flipped,
            scale: scale
        )
        if keyGlowCacheStyle != targetStyle {
            keyGlowSpriteCache.removeAll(keepingCapacity: true)
            keyGlowCacheStyle = targetStyle
        }
        if let hit = keyGlowSpriteCache[key] {
            return hit
        }
        if keyGlowSpriteCache.count >= 48 {
            keyGlowSpriteCache.removeAll(keepingCapacity: true)
        }

        let kbStyle = KeyboardStyle(
            theme: theme,
            showLegends: showLegends,
            flipped: flipped,
            scale: CGSize(width: scale, height: scale)
        )
        if keyboardArtwork?.style != kbStyle {
            keyboardArtwork = makeKeyboardArtwork(style: kbStyle)
        }
        guard let artwork = keyboardArtwork,
              let idx = artwork.keyIndexByKey[key] else { return nil }

        let keyArt = artwork.keys[idx]
        let center = KeyboardLayout.canvasPoint(for: key)
        let haloRadius: CGFloat = 23.0
        let rawBox = keyArt.path.boundingBoxOfPath
            .insetBy(dx: -2.0, dy: -2.0)
            .union(CGRect(x: center.x - haloRadius - 1.0, y: center.y - haloRadius - 1.0,
                          width: (haloRadius + 1.0) * 2.0, height: (haloRadius + 1.0) * 2.0))
        let minX = floor(rawBox.minX)
        let minY = floor(rawBox.minY)
        let maxX = ceil(rawBox.maxX)
        let maxY = ceil(rawBox.maxY)
        let localRect = CGRect(x: minX, y: minY, width: max(1.0, maxX - minX), height: max(1.0, maxY - minY))

        let pw = max(1, Int(ceil(localRect.width * scale)))
        let ph = max(1, Int(ceil(localRect.height * scale)))
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        let bytesPerRow = ((pw * 4) + 63) & ~63
        guard let bctx = CGContext(
            data: nil,
            width: pw,
            height: ph,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: sharedRGBSpace,
            bitmapInfo: bitmapInfo
        ) else { return nil }

        bctx.setAllowsAntialiasing(true)
        bctx.setShouldAntialias(true)
        bctx.translateBy(x: 0, y: CGFloat(ph))
        bctx.scaleBy(x: scale, y: -scale)
        if flipped {
            bctx.translateBy(x: localRect.width, y: 0)
            bctx.scaleBy(x: -1, y: 1)
        }
        bctx.translateBy(x: -localRect.minX, y: -localRect.minY)

        let baseGlowRGBA = eyeGlowRGBA(eyeTheme)
        let glowRGBA = (theme == .christmasHolly)
            ? baseGlowRGBA.blended(with: RGBA.hex(0xF5D26E, 0.90), t: 0.50)
            : baseGlowRGBA

        // Mask the idle keycap skirt cleanly so the depressed top face reads crisply on top of static deskLayer
        bctx.saveGState()
        bctx.setFillColor(artwork.deckCGColor)
        bctx.setStrokeColor(artwork.deckCGColor)
        bctx.setLineWidth(0.8)
        bctx.addPath(keyArt.path)
        bctx.drawPath(using: .fillStroke)
        bctx.restoreGState()

        drawKeyboardKey(keyArt, in: bctx, glow: 1.0, glowRGBA: glowRGBA, backlight: nil)
        drawRadialGlow(in: bctx, center: center, radius: haloRadius, color: glowRGBA.withAlpha(0.36))

        guard let img = bctx.makeImage() else { return nil }
        let sprite = KeyGlowSprite(image: img, localRect: localRect)
        keyGlowSpriteCache[key] = sprite
        return sprite
    }

    private static func drawKeyboard(
        in ctx: CGContext,
        physics: CatPhysics,
        theme: KeyboardTheme,
        eyeTheme: EyeColorTheme,
        showLegends: Bool,
        flipped: Bool,
        marquee: Bool,
        skipKeyGlow: Bool = false
    ) {
        let transform = ctx.userSpaceToDeviceSpaceTransform
        // Round up in quarter steps with isotropic max(sx, sy) matching `cachedKeyGlowSprite` so they never thrash `keyboardArtwork`.
        let isotropicScale = snappedKeyboardScale(max(hypot(transform.a, transform.b), hypot(transform.c, transform.d)))
        let scale = CGSize(width: isotropicScale, height: isotropicScale)
        let style = KeyboardStyle(theme: theme, showLegends: showLegends, flipped: flipped, scale: scale)
        if keyboardArtwork?.style != style {
            keyboardArtwork = makeKeyboardArtwork(style: style)
        }
        guard let artwork = keyboardArtwork else { return }

        let baseGlowRGBA = eyeGlowRGBA(eyeTheme)
        let glowRGBA = (theme == .christmasHolly)
            ? baseGlowRGBA.blended(with: RGBA.hex(0xF5D26E, 0.90), t: 0.50)
            : baseGlowRGBA
        if !marquee {
            if let idle = artwork.idle {
                idle.draw(in: ctx)
                if !skipKeyGlow && !physics.keyGlow.isEmpty {
                    var activeIndices: [Int] = []
                    activeIndices.reserveCapacity(physics.keyGlow.count)
                    for (k, g) in physics.keyGlow where g > 0.001 {
                        if let idx = artwork.keyIndexByKey[k] {
                            activeIndices.append(idx)
                        }
                    }
                    if activeIndices.count > 1 { activeIndices.sort() }
                    ctx.saveGState()
                    ctx.setFillColor(artwork.deckCGColor)
                    ctx.setStrokeColor(artwork.deckCGColor)
                    ctx.setLineWidth(0.8)
                    for idx in activeIndices {
                        ctx.addPath(artwork.keys[idx].path)
                        ctx.drawPath(using: .fillStroke)
                    }
                    ctx.restoreGState()
                    for idx in activeIndices {
                        let key = artwork.keys[idx]
                        drawKeyboardKey(key, in: ctx, glow: physics.keyGlow[key.key] ?? 0,
                                        glowRGBA: glowRGBA, backlight: nil)
                    }
                }
            } else {
                artwork.chassis?.draw(in: ctx)
                for key in artwork.keys {
                    drawKeyboardKey(key, in: ctx, glow: skipKeyGlow ? 0 : (physics.keyGlow[key.key] ?? 0),
                                    glowRGBA: glowRGBA, backlight: nil)
                }
            }
        } else {
            artwork.chassis?.draw(in: ctx)
            let rawPhase = physics.marqueePhase
            let phase = rawPhase.truncatingRemainder(dividingBy: 1)
            let requestedMode = CatSettings.shared.marqueeMode
            let effectiveMode: KeyboardMarqueeMode
            if requestedMode == .all {
                let cycleIdx = Int(floor(rawPhase / 1.5)) % 3
                effectiveMode = cycleIdx == 0 ? .sweep : (cycleIdx == 1 ? .loop : .ripple)
            } else {
                effectiveMode = requestedMode
            }
            let backlight = KeyboardMarquee(
                phase: phase,
                mode: effectiveMode,
                color: hsvRGBA(hue: phase + 0.52, saturation: 0.55, value: 1),
                start: artwork.deckStart,
                end: artwork.deckEnd
            )
            drawMarquee(backlight, in: ctx, clippedTo: artwork.deckPath)
            for key in artwork.keys {
                drawKeyboardKey(key, in: ctx, glow: physics.keyGlow[key.key] ?? 0,
                                glowRGBA: glowRGBA, backlight: backlight)
            }
        }

        // Signature soft chartreuse backlit glow halos on active keys!
        if !skipKeyGlow || marquee {
            for (key, glow) in physics.keyGlow where glow > 0.05 {
                let center = KeyboardLayout.canvasPoint(for: key)
                drawRadialGlow(in: ctx, center: center, radius: 17.0 + glow * 6.0,
                               color: glowRGBA.withAlpha(0.36 * glow))
            }
        }
    }

    private static func makeKeyboardArtwork(style: KeyboardStyle) -> KeyboardArtwork {
        let tl = KeyboardLayout.screenQuadPoint(su: -0.012, sv: -0.04)
        let tr = KeyboardLayout.screenQuadPoint(su: 1.012, sv: -0.04)
        let bl = KeyboardLayout.screenQuadPoint(su: -0.016, sv: 1.04)
        let br = KeyboardLayout.screenQuadPoint(su: 1.016, sv: 1.04)

        let caseDepth: CGFloat = 6.0 // deeper case reads as a chunky 3D mechanical board

        let shadowPath = roundedQuadPath(
            tl: CGPoint(x: tl.x, y: tl.y + caseDepth + 2),
            tr: CGPoint(x: tr.x, y: tr.y + caseDepth + 2),
            br: CGPoint(x: br.x, y: br.y + caseDepth + 3),
            bl: CGPoint(x: bl.x, y: bl.y + caseDepth + 3),
            radius: 6
        )

        let baseColor: RGBA
        let deckColor: RGBA
        let keyColor: RGBA
        let keyBorderColor: RGBA
        let accentColor: RGBA

        switch style.theme {
        case .classicMilk:
            baseColor = RGBA(0.10, 0.10, 0.12, 1.0)
            deckColor = RGBA(0.14, 0.14, 0.16, 1.0)
            keyColor = RGBA(0.968, 0.964, 0.942, 1.0)
            keyBorderColor = RGBA(0.60, 0.59, 0.56, 0.82)
            accentColor = RGBA(0.97, 0.70, 0.16, 1.0)
        case .midnightHacker:
            baseColor = RGBA(0.06, 0.06, 0.08, 1.0)
            deckColor = RGBA(0.10, 0.11, 0.13, 1.0)
            keyColor = RGBA(0.21, 0.22, 0.25, 1.0)
            keyBorderColor = RGBA(0.10, 0.10, 0.12, 0.95)
            accentColor = RGBA(0.77, 0.94, 0.25, 1.0)
        case .retroCream:
            baseColor = RGBA(0.25, 0.24, 0.22, 1.0)
            deckColor = RGBA(0.38, 0.36, 0.33, 1.0)
            keyColor = RGBA(0.90, 0.88, 0.82, 1.0)
            keyBorderColor = RGBA(0.52, 0.49, 0.45, 0.86)
            accentColor = RGBA(0.88, 0.42, 0.24, 1.0)
        case .christmasHolly:
            baseColor = RGBA.hex(0x0F2419)
            deckColor = RGBA.hex(0x183626)
            keyColor = RGBA.hex(0xF7F3E8)
            keyBorderColor = RGBA.hex(0x0C1C13, 0.88)
            accentColor = RGBA.hex(0xB8292F)
        }
        let hollyModifierColor = RGBA.hex(0x234B35)

        let lowerChassis = roundedQuadPath(
            tl: CGPoint(x: tl.x, y: tl.y + caseDepth),
            tr: CGPoint(x: tr.x, y: tr.y + caseDepth),
            br: CGPoint(x: br.x, y: br.y + caseDepth),
            bl: CGPoint(x: bl.x, y: bl.y + caseDepth),
            radius: 5.5
        )
        let topChassis = roundedQuadPath(tl: tl, tr: tr, br: br, bl: bl, radius: 5.0)
        let bounds = shadowPath.boundingBoxOfPath.union(lowerChassis.boundingBoxOfPath)
            .union(topChassis.boundingBoxOfPath).insetBy(dx: -2, dy: -2)
        let deckCG = deckColor.cgColor
        let chassis = KeyboardBitmap(bounds: bounds, scale: style.scale) { ctx in
            ctx.setFillColor(red: 0, green: 0, blue: 0, alpha: 0.22)
            ctx.addPath(shadowPath)
            ctx.fillPath()
            baseColor.setFill(in: ctx)
            ctx.addPath(lowerChassis)
            ctx.fillPath()
            if style.theme == .christmasHolly {
                // Deep pine-forest anodized aluminum chassis gradient + festive warm-gold specular rim highlight!
                ctx.saveGState()
                ctx.addPath(topChassis)
                ctx.clip()
                if let deckGrad = CGGradient(
                    colorsSpace: sharedRGBSpace,
                    colors: [RGBA.hex(0x1F4430).cgColor, deckColor.cgColor, baseColor.cgColor] as CFArray,
                    locations: [0.0, 0.55, 1.0]
                ) {
                    ctx.drawLinearGradient(
                        deckGrad,
                        start: tl,
                        end: br,
                        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                    )
                } else {
                    deckColor.setFill(in: ctx)
                    ctx.fill(bounds)
                }
                ctx.restoreGState()

                // Champagne-gold anodized rim bevel around top deck
                RGBA.hex(0xE8C66A, 0.68).setStroke(in: ctx)
                ctx.setLineWidth(1.15)
                ctx.addPath(topChassis)
                ctx.strokePath()

                // Crisp top-edge warm-gold specular catchlight
                RGBA.hex(0xF8E196, 0.86).setStroke(in: ctx)
                ctx.setLineWidth(0.90)
                ctx.setLineCap(.round)
                ctx.move(to: CGPoint(x: tl.x + 5.0, y: tl.y + 0.55))
                ctx.addLine(to: CGPoint(x: tr.x - 5.0, y: tr.y + 0.55))
                ctx.strokePath()
            } else {
                deckColor.setFill(in: ctx)
                ctx.addPath(topChassis)
                ctx.fillPath()
            }
        }

        // Individual 3D mechanical keycaps — vector paths + cached CoreText CTLine legends (zero per-key bitmaps!)
        let padU: CGFloat = 0.0028
        let padV: CGFloat = 0.014
        let border = keyBorderColor

        var indexMap: [PhysicalKey: Int] = [:]
        indexMap.reserveCapacity(KeyboardLayout.keycaps.count)

        let keys: [KeyboardKeyArtwork] = KeyboardLayout.keycaps.enumerated().map { idx, cap in
            indexMap[cap.key] = idx
            let su0 = (1.0 - (cap.xUnits + cap.widthUnits)) + padU
            let su1 = (1.0 - cap.xUnits) - padU
            let sv0 = (1.0 - CGFloat(cap.row + 1) / 5.0) + padV
            let sv1 = (1.0 - CGFloat(cap.row) / 5.0) - padV

            let kTL = KeyboardLayout.screenQuadPoint(su: su0, sv: sv0)
            let kTR = KeyboardLayout.screenQuadPoint(su: su1, sv: sv0)
            let kBR = KeyboardLayout.screenQuadPoint(su: su1, sv: sv1)
            let kBL = KeyboardLayout.screenQuadPoint(su: su0, sv: sv1)

            let kPath = roundedQuadPath(tl: kTL, tr: kTR, br: kBR, bl: kBL, radius: 1.6)
            let center = CGPoint(x: (kTL.x + kTR.x + kBR.x + kBL.x) * 0.25,
                                 y: (kTL.y + kTR.y + kBR.y + kBL.y) * 0.25)
            let isHollyModifier: Bool
            switch cap.key {
            case .backspace, .tab, .capsLock, .leftShift, .rightShift,
                 .leftControl, .leftOption, .leftCommand, .rightCommand, .rightOption,
                 .fn, .rightControl, .forwardDelete,
                 .arrowUp, .arrowLeft, .arrowDown, .arrowRight:
                isHollyModifier = true
            default:
                isHollyModifier = false
            }

            let fill: RGBA
            if cap.isAmberAccent {
                fill = accentColor
            } else if style.theme == .christmasHolly && isHollyModifier {
                fill = hollyModifierColor
            } else {
                fill = keyColor
            }

            var legendLayout: KeyLegendLayout?
            if style.showLegends {
                let isSpace = cap.key == .space
                let legend = isSpace ? "space" : keycapLegend(cap.key)
                if !legend.isEmpty {
                    var labelCenter = keycapTopCenter(su0: su0, su1: su1, sv0: sv0, sv1: sv1, press: 0)
                    if isSpace {
                        let ki = keycapInset(0)
                        labelCenter = KeyboardLayout.screenQuadPoint(
                            su: su0 + (su1 - su0) * 0.82,
                            sv: ((sv0 + ki.top) + (sv1 - ki.bottom)) * 0.5
                        )
                    }
                    let textCG: CGColor
                    if style.theme == .christmasHolly {
                        textCG = (cap.isAmberAccent || isHollyModifier) ? cgColorKeyLegendHollyGold : cgColorKeyLegendHollyDark
                    } else {
                        textCG = (cap.isAmberAccent || style.theme != .midnightHacker) ? cgColorKeyLegendDark : cgColorKeyLegendLight
                    }
                    let font = legend.count <= 1 ? fontKeyLegendSingle : fontKeyLegendMulti
                    let tlLine = makeTextLine(text: legend, font: font, color: textCG)
                    var transform = CGAffineTransform(translationX: labelCenter.x, y: labelCenter.y).rotated(by: .pi + 0.052)
                    if style.flipped { transform = transform.scaledBy(x: -1, y: 1) }
                    legendLayout = KeyLegendLayout(
                        line: tlLine.line,
                        width: tlLine.width,
                        ascent: tlLine.ascent,
                        descent: tlLine.descent,
                        transform: transform
                    )
                }
            }
            return KeyboardKeyArtwork(
                key: cap.key,
                center: center,
                path: kPath,
                fill: fill,
                border: border,
                legend: legendLayout,
                su0: su0,
                su1: su1,
                sv0: sv0,
                sv1: sv1
            )
        }

        let idle = KeyboardBitmap(bounds: bounds, scale: style.scale) { ctx in
            chassis?.draw(in: ctx)
            for key in keys {
                drawKeycap(
                    in: ctx,
                    path: key.path,
                    su0: key.su0,
                    su1: key.su1,
                    sv0: key.sv0,
                    sv1: key.sv1,
                    fill: key.fill,
                    press: 0,
                    border: key.border
                )
                key.legend?.draw(in: ctx)
            }
        }
        return KeyboardArtwork(
            style: style,
            chassis: chassis,
            idle: idle,
            keys: keys,
            keyIndexByKey: indexMap,
            deckCGColor: deckCG,
            deckPath: topChassis,
            deckStart: tl,
            deckEnd: br
        )
    }

    private static func drawKeyboardKey(_ key: KeyboardKeyArtwork, in ctx: CGContext, glow: CGFloat,
                                        glowRGBA: RGBA, backlight: KeyboardMarquee? = nil) {
        if backlight == nil && glow <= 0.01 {
            drawKeycap(
                in: ctx,
                path: key.path,
                su0: key.su0,
                su1: key.su1,
                sv0: key.sv0,
                sv1: key.sv1,
                fill: key.fill,
                press: 0,
                border: key.border
            )
            key.legend?.draw(in: ctx)
            return
        }

        let illumination = backlight?.illumination(at: key.center) ?? 0
        var color = key.fill
        if let backlight, illumination > 0.015 {
            let lit = backlight.color.blended(with: .white, t: illumination * illumination * 0.5)
            color = color.blended(with: lit, t: illumination * 0.88)
        }
        if glow > 0.01 {
            color = color.blended(with: glowRGBA, t: glow * 0.55)
        }

        // 3D mechanical keycap: outer skirt stays anchored on the switch plate while the inset top face sinks (~1.4 * glow pt)!
        let activePress = glow > 0.01 ? glow : 0
        if let backlight, illumination > 0.10 {
            let stroke = backlight.color.withAlpha(illumination * 215.0 / 255.0)
            drawKeycap(
                in: ctx,
                path: key.path,
                su0: key.su0,
                su1: key.su1,
                sv0: key.sv0,
                sv1: key.sv1,
                fill: color,
                press: activePress,
                border: stroke,
                borderWidth: 1.0
            )
        } else {
            drawKeycap(
                in: ctx,
                path: key.path,
                su0: key.su0,
                su1: key.su1,
                sv0: key.sv0,
                sv1: key.sv1,
                fill: color,
                press: activePress,
                border: key.border
            )
        }

        if let backlight, illumination > 0.45 {
            ctx.saveGState()
            ctx.translateBy(x: key.center.x, y: key.center.y)
            ctx.scaleBy(x: 15.0, y: 10.5)
            let bloom = (illumination - 0.45) / 0.55
            drawRadialGlow(in: ctx, center: .zero, radius: 1.0,
                           color: backlight.color.withAlpha(bloom * 135.0 / 255.0))
            ctx.restoreGState()
        }

        if let legend = key.legend {
            if activePress > 0 {
                let rest = keycapTopCenter(su0: key.su0, su1: key.su1, sv0: key.sv0, sv1: key.sv1, press: 0)
                let now = keycapTopCenter(su0: key.su0, su1: key.su1, sv0: key.sv0, sv1: key.sv1, press: activePress)
                ctx.saveGState()
                ctx.translateBy(x: now.x - rest.x, y: now.y - rest.y)
                legend.draw(in: ctx)
                ctx.restoreGState()
            } else {
                legend.draw(in: ctx)
            }
        }
    }

    // MARK: - 3D Mechanical Keycap Geometry & Shading

    /// Insets of the sculpted keycap top face inside its plate footprint, in keyboard quad units (su / sv).
    private struct KeycapInset {
        let side: CGFloat
        let top: CGFloat
        let bottom: CGFloat
    }

    private static func keycapInset(_ press: CGFloat) -> KeycapInset {
        // Resting: ~0.5pt back bevel, ~2.0pt front skirt wall. Fully pressed (press=1), top face sinks ~1.4pt down.
        let travel = max(0, min(1, press)) * 0.032
        return KeycapInset(side: 0.0042, top: 0.012 + travel, bottom: 0.046 - travel)
    }

    private static func keycapTopQuad(
        su0: CGFloat,
        su1: CGFloat,
        sv0: CGFloat,
        sv1: CGFloat,
        press: CGFloat
    ) -> (tl: CGPoint, tr: CGPoint, br: CGPoint, bl: CGPoint) {
        let ki = keycapInset(press)
        let tv0 = sv0 + ki.top
        let tv1 = sv1 - ki.bottom
        return (
            KeyboardLayout.screenQuadPoint(su: su0 + ki.side, sv: tv0),
            KeyboardLayout.screenQuadPoint(su: su1 - ki.side, sv: tv0),
            KeyboardLayout.screenQuadPoint(su: su1 - ki.side, sv: tv1),
            KeyboardLayout.screenQuadPoint(su: su0 + ki.side, sv: tv1)
        )
    }

    private static func keycapTopCenter(
        su0: CGFloat,
        su1: CGFloat,
        sv0: CGFloat,
        sv1: CGFloat,
        press: CGFloat
    ) -> CGPoint {
        let q = keycapTopQuad(su0: su0, su1: su1, sv0: sv0, sv1: sv1, press: press)
        return CGPoint(
            x: (q.tl.x + q.tr.x + q.br.x + q.bl.x) * 0.25,
            y: (q.tl.y + q.tr.y + q.br.y + q.bl.y) * 0.25
        )
    }

    /// Draws the 3D mechanical keycap outer skirt/side-wall, inset sculpted top face, and subtle top-back rim highlight.
    private static func drawKeycap(
        in ctx: CGContext,
        path: CGPath,
        su0: CGFloat,
        su1: CGFloat,
        sv0: CGFloat,
        sv1: CGFloat,
        fill: RGBA,
        press: CGFloat,
        border: RGBA,
        borderWidth: CGFloat = 0.65
    ) {
        let lum = 0.2126 * fill.r + 0.7152 * fill.g + 0.0722 * fill.b
        let dark = lum < 0.45
        // Dark caps get a subtly lifted top face so the 3D step reads crisply on dark themes.
        let top = dark ? fill.blended(with: RGBA(1, 1, 1, fill.a), t: 0.10) : fill
        let skirt = fill.blended(with: RGBA(0, 0, 0, fill.a), t: dark ? 0.30 : 0.24)

        skirt.setFill(in: ctx)
        border.setStroke(in: ctx)
        ctx.setLineWidth(borderWidth)
        ctx.addPath(path)
        ctx.drawPath(using: .fillStroke)

        let q = keycapTopQuad(su0: su0, su1: su1, sv0: sv0, sv1: sv1, press: press)
        top.setFill(in: ctx)
        ctx.addPath(roundedQuadPath(tl: q.tl, tr: q.tr, br: q.br, bl: q.bl, radius: 1.2))
        ctx.fillPath()

        ctx.setStrokeColor(red: 1, green: 1, blue: 1, alpha: dark ? 0.18 : 0.56)
        ctx.setLineWidth(0.55)
        ctx.move(to: CGPoint(x: q.tl.x + 0.4, y: q.tl.y + 0.35))
        ctx.addLine(to: CGPoint(x: q.tr.x - 0.4, y: q.tr.y + 0.35))
        ctx.strokePath()
    }

    private struct KeyboardMarquee {
        let phase: CGFloat
        let mode: KeyboardMarqueeMode
        let color: RGBA
        let start: CGPoint
        let end: CGPoint
        let center: CGPoint
        let dx: CGFloat
        let dy: CGFloat
        let halfW: CGFloat
        let halfH: CGFloat
        let lengthSquared: CGFloat

        init(phase: CGFloat, mode: KeyboardMarqueeMode, color: RGBA, start: CGPoint, end: CGPoint) {
            self.phase = phase
            self.mode = mode
            self.color = color
            self.start = start
            self.end = end
            self.center = CGPoint(x: (start.x + end.x) * 0.5, y: (start.y + end.y) * 0.5)
            dx = end.x - start.x
            dy = end.y - start.y
            halfW = max(1, abs(dx) * 0.5)
            halfH = max(1, abs(dy) * 0.5)
            lengthSquared = max(1, dx * dx + dy * dy)
        }

        func illumination(at pt: CGPoint) -> CGFloat {
            switch mode {
            case .sweep, .all:
                let t = ((pt.x - start.x) * dx + (pt.y - start.y) * dy) / lengthSquared
                return wave(at: max(0, min(1, t)), falloff: 0.125)
            case .loop:
                let nx = (pt.x - center.x) / halfW
                let ny = (pt.y - center.y) / halfH
                let ang = atan2(ny, nx)
                var u = (ang / (.pi * 2.0)).truncatingRemainder(dividingBy: 1.0)
                if u < 0 { u += 1.0 }
                let radial = min(1.0, hypot(nx, ny))
                let rimBias = 0.55 + 0.45 * radial
                return wave(at: u, falloff: 0.16) * rimBias
            case .ripple:
                let nx = (pt.x - center.x) / halfW
                let ny = (pt.y - center.y) / halfH
                let r = min(1.0, hypot(nx, ny) * 0.78)
                return wave(at: r, falloff: 0.15)
            }
        }

        func wave(at t: CGFloat, falloff: CGFloat = 0.125) -> CGFloat {
            let distance = phase - t
            return exp(-(distance < 0 ? distance + 1 : distance) / falloff)
        }
    }

    private static func drawMarquee(_ light: KeyboardMarquee, in ctx: CGContext, clippedTo deck: CGPath) {
        ctx.saveGState()
        ctx.addPath(deck)
        ctx.clip()
        switch light.mode {
        case .sweep, .all:
            if let band = cachedMarqueeBandGradient(phase: light.phase) {
                let head = CGPoint(x: light.start.x + light.dx * light.phase, y: light.start.y + light.dy * light.phase)
                let tailStart = CGPoint(x: head.x - light.dx, y: head.y - light.dy)
                ctx.drawLinearGradient(band, start: tailStart, end: head, options: [])
                if light.phase < 0.75 {
                    let wrappedEnd = CGPoint(x: head.x + light.dx, y: head.y + light.dy)
                    ctx.drawLinearGradient(band, start: head, end: wrappedEnd, options: [])
                }
            }
            let head = CGPoint(x: light.start.x + light.dx * light.phase, y: light.start.y + light.dy * light.phase)
            drawRadialGlow(in: ctx, center: head, radius: 44.0,
                           color: RGBA(240.0 / 255.0, 252.0 / 255.0, 1.0, 150.0 / 255.0))
        case .loop:
            let theta = light.phase * .pi * 2.0
            let orbitPt = CGPoint(
                x: light.center.x + cos(theta) * light.halfW * 0.78,
                y: light.center.y + sin(theta) * light.halfH * 0.78
            )
            let tailPt = CGPoint(
                x: light.center.x + cos(theta - 0.55) * light.halfW * 0.76,
                y: light.center.y + sin(theta - 0.55) * light.halfH * 0.76
            )
            drawRadialGlow(in: ctx, center: tailPt, radius: 52.0,
                           color: light.color.withAlpha(0.55))
            drawRadialGlow(in: ctx, center: orbitPt, radius: 44.0,
                           color: RGBA(240.0 / 255.0, 252.0 / 255.0, 1.0, 0.58))
        case .ripple:
            let rMax = hypot(light.halfW, light.halfH) * 1.15
            let ringR = max(6.0, light.phase * rMax)
            drawRadialGlow(in: ctx, center: light.center, radius: ringR + 28.0,
                           color: light.color.withAlpha(0.32 * (1.0 - light.phase * 0.45)))
            ctx.saveGState()
            light.color.withAlpha(0.75 * (1.0 - light.phase * 0.35)).setStroke(in: ctx)
            ctx.setLineWidth(14.0)
            ctx.strokeEllipse(in: CGRect(
                x: light.center.x - ringR,
                y: light.center.y - ringR * (light.halfH / light.halfW),
                width: ringR * 2.0,
                height: ringR * 2.0 * (light.halfH / light.halfW)
            ))
            ctx.restoreGState()
        }
        ctx.restoreGState()
    }


    // MARK: - Floating Mechanical Keycap Popups (Pre-rendered axis-aligned sprite cache)

    struct FloatingKeycapSprite {
        let image: CGImage
        let size: CGSize
    }

    private static var floatingKeycapSpriteCache: [String: FloatingKeycapSprite] = [:]
    private static var floatingKeycapSpriteScale: CGFloat = 0

    static func cachedFloatingKeycapSprite(label: String, rasterScale: CGFloat) -> FloatingKeycapSprite? {
        let scale = min(3.0, max(1.0, (rasterScale * 2.0).rounded(.up) / 2.0))
        if abs(scale - floatingKeycapSpriteScale) > 0.01 {
            floatingKeycapSpriteCache.removeAll(keepingCapacity: true)
            floatingKeycapSpriteScale = scale
        }
        if let hit = floatingKeycapSpriteCache[label] {
            return hit
        }
        if floatingKeycapSpriteCache.count >= 64 {
            floatingKeycapSpriteCache.removeAll(keepingCapacity: true)
        }

        let styleID = label.count <= 1 ? 0 : 1
        let tl = cachedTextLine(label, styleID: styleID)
        let w: CGFloat = max(23, ceil(tl.width) + 12)
        let h: CGFloat = 22
        // Symmetric around (0, 0) so CALayer anchorPoint (0.5, 0.5) aligns exactly with badge.position!
        let spriteSize = CGSize(width: ceil(w) + 6.0, height: h + 10.0)
        let pw = max(1, Int(ceil(spriteSize.width * scale)))
        let ph = max(1, Int(ceil(spriteSize.height * scale)))
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        let bytesPerRow = ((pw * 4) + 63) & ~63
        guard let bctx = CGContext(
            data: nil,
            width: pw,
            height: ph,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: sharedRGBSpace,
            bitmapInfo: bitmapInfo
        ) else { return nil }

        bctx.setAllowsAntialiasing(true)
        bctx.setShouldAntialias(true)
        bctx.translateBy(x: 0, y: CGFloat(ph))
        bctx.scaleBy(x: scale, y: -scale)
        bctx.translateBy(x: spriteSize.width * 0.5, y: spriteSize.height * 0.5)

        // 3D bottom keycap edge / shadow
        let baseRect = CGRect(x: -w * 0.5, y: -h * 0.5 + 2.5, width: w, height: h)
        let basePath = CGPath(roundedRect: baseRect, cornerWidth: 5.5, cornerHeight: 5.5, transform: nil)
        bctx.setFillColor(red: 0.15, green: 0.15, blue: 0.17, alpha: 0.95)
        bctx.addPath(basePath)
        bctx.fillPath()

        // Crisp white mechanical keycap top face
        let faceRect = CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: h)
        let facePath = CGPath(roundedRect: faceRect, cornerWidth: 5.2, cornerHeight: 5.2, transform: nil)
        bctx.setFillColor(red: 0.975, green: 0.972, blue: 0.952, alpha: 1.0)
        bctx.addPath(facePath)
        bctx.fillPath()

        bctx.setStrokeColor(red: 0.16, green: 0.16, blue: 0.18, alpha: 1.0)
        bctx.setLineWidth(1.45)
        bctx.addPath(facePath)
        bctx.strokePath()

        // Axis-aligned CoreText glyph rasterization (fast glyph bitmap cache, zero Clipper2Lib!)
        drawCenteredTextLine(tl, in: bctx, centerX: 0, centerY: 0, yOffset: -0.5)

        guard let image = bctx.makeImage() else { return nil }
        let sprite = FloatingKeycapSprite(image: image, size: spriteSize)
        floatingKeycapSpriteCache[label] = sprite
        return sprite
    }

    static func drawFloatingKeycaps(in ctx: CGContext, physics: CatPhysics) {
        let isFlipped = CatSettings.shared.flipHorizontal
        let transform = ctx.userSpaceToDeviceSpaceTransform
        let rasterScale = max(hypot(transform.a, transform.b), hypot(transform.c, transform.d))
        for badge in physics.floatingKeycaps {
            let progress = badge.age / badge.lifetime
            // Spring pop-in scale (starts crisp and readable immediately!)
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

            let alpha: CGFloat = progress < 0.62 ? 1.0 : max(0, 1.0 - (progress - 0.62) / 0.38)
            guard let sprite = cachedFloatingKeycapSprite(label: badge.label, rasterScale: rasterScale) else { continue }

            ctx.saveGState()
            ctx.setAlpha(alpha)
            ctx.translateBy(x: badge.position.x, y: badge.position.y)
            ctx.rotate(by: badge.rotation)
            // Negative Y scale counteracts the flipped canvas CTM so CGImage draws upright
            ctx.scaleBy(x: isFlipped ? -scale : scale, y: -scale)
            ctx.draw(sprite.image, in: CGRect(
                x: -sprite.size.width * 0.5,
                y: -sprite.size.height * 0.5,
                width: sprite.size.width,
                height: sprite.size.height
            ))
            ctx.restoreGState()
        }
    }


    // MARK: - Desk & Keyboard Geometry / Color Helpers

    private static func keycapLegend(_ key: PhysicalKey) -> String {
        switch key {
        case .escape: return "ESC"
        case .tab: return "⇥"
        case .capsLock: return "⇪"
        case .leftShift, .rightShift: return "⇧"
        case .leftControl, .rightControl: return "⌃"
        case .leftOption, .rightOption: return "⌥"
        case .leftCommand, .rightCommand: return "⌘"
        case .backspace: return "⌫"
        case .enter: return "↵"
        case .space: return ""
        default: return key.badgeLabel
        }
    }


    private static func roundedQuadPath(
        tl: CGPoint, tr: CGPoint, br: CGPoint, bl: CGPoint, radius: CGFloat
    ) -> CGPath {
        let p = CGMutablePath()
        let midTop = CGPoint(x: (tl.x + tr.x) * 0.5, y: (tl.y + tr.y) * 0.5)
        p.move(to: midTop)
        p.addArc(tangent1End: tr, tangent2End: br, radius: radius)
        p.addArc(tangent1End: br, tangent2End: bl, radius: radius)
        p.addArc(tangent1End: bl, tangent2End: tl, radius: radius)
        p.addArc(tangent1End: tl, tangent2End: tr, radius: radius)
        p.closeSubpath()
        return p
    }

    /// HSV → RGBA, used by the keyboard marquee for its one-hue-cycle-per-sweep backlight.
    private static func hsvRGBA(hue h: CGFloat, saturation s: CGFloat, value v: CGFloat) -> RGBA {
        var hue = h.truncatingRemainder(dividingBy: 1.0)
        if hue < 0 { hue += 1 }
        let c = v * s
        let x = c * (1 - abs((hue * 6.0).truncatingRemainder(dividingBy: 2.0) - 1))
        let m = v - c
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        switch Int(hue * 6.0) % 6 {
        case 0: r = c; g = x
        case 1: r = x; g = c
        case 2: g = c; b = x
        case 3: g = x; b = c
        case 4: r = x; b = c
        default: r = c; b = x
        }
        return RGBA(r + m, g + m, b + m, 1.0)
    }

}

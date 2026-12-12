import Foundation
import CoreGraphics

// MARK: - Late-Night Desk Companion Calendar & Renderer (23:00–05:00 local time)

enum NightCompanionCalendar {
    /// Debug / QA override to preview the late-night tea cup outside 23:00–05:00.
    static var debugForceVisible: Bool = false

    private static let cacheLock = NSLock()
    private static var cachedWindowResult: Bool?
    private static var cachedWindowTimestamp: TimeInterval = 0
    private static let cacheTTL: TimeInterval = 30.0

    /// Clears the cached 30-second late-night window evaluation (e.g. on wake/midnight/timezone change).
    static func invalidateCache() {
        cacheLock.lock()
        cachedWindowResult = nil
        cachedWindowTimestamp = 0
        cacheLock.unlock()
    }

    private static func gregorianHour(for date: Date, preservingTimeZoneOf calendar: Calendar?) -> Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = calendar?.timeZone ?? .autoupdatingCurrent
        return cal.component(.hour, from: date)
    }

    /// Returns `true` during the cozy late-night desk window (23:00–05:00 local time) or when forced for previews.
    static func isLateNightWindow(_ date: Date? = nil, calendar: Calendar? = nil) -> Bool {
        if debugForceVisible {
            return true
        }
        if let explicitDate = date {
            let hour = gregorianHour(for: explicitDate, preservingTimeZoneOf: calendar)
            return hour >= 23 || hour < 5
        }
        if let explicitCalendar = calendar {
            let hour = gregorianHour(for: Date(), preservingTimeZoneOf: explicitCalendar)
            return hour >= 23 || hour < 5
        }

        let nowTs = CFAbsoluteTimeGetCurrent()
        cacheLock.lock()
        if let cached = cachedWindowResult, (nowTs - cachedWindowTimestamp) < cacheTTL {
            cacheLock.unlock()
            return cached
        }
        cacheLock.unlock()

        let hour = gregorianHour(for: Date(), preservingTimeZoneOf: nil)
        let result = hour >= 23 || hour < 5

        cacheLock.lock()
        cachedWindowResult = result
        cachedWindowTimestamp = nowTs
        cacheLock.unlock()
        return result
    }
}

enum NightCompanionRenderer {
    private static let rgbSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()

    private static let haloGradient: CGGradient? = CGGradient(
        colorsSpace: rgbSpace,
        colors: [
            CGColor(colorSpace: rgbSpace, components: [1.0, 0.80, 0.40, 0.25])!,
            CGColor(colorSpace: rgbSpace, components: [1.0, 0.70, 0.28, 0.11])!,
            CGColor(colorSpace: rgbSpace, components: [1.0, 0.62, 0.20, 0.0])!
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )

    private static let saucerGradient: CGGradient? = CGGradient(
        colorsSpace: rgbSpace,
        colors: [
            CGColor(colorSpace: rgbSpace, components: [0.95, 0.91, 0.84, 1.0])!,
            CGColor(colorSpace: rgbSpace, components: [0.87, 0.81, 0.72, 1.0])!,
            CGColor(colorSpace: rgbSpace, components: [0.76, 0.68, 0.59, 1.0])!
        ] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )

    private static let cupGradient: CGGradient? = CGGradient(
        colorsSpace: rgbSpace,
        colors: [
            CGColor(colorSpace: rgbSpace, components: [0.96, 0.92, 0.86, 1.0])!,
            CGColor(colorSpace: rgbSpace, components: [0.89, 0.83, 0.74, 1.0])!,
            CGColor(colorSpace: rgbSpace, components: [0.75, 0.67, 0.57, 1.0])!
        ] as CFArray,
        locations: [0.0, 0.56, 1.0]
    )

    private static let teaGradient: CGGradient? = CGGradient(
        colorsSpace: rgbSpace,
        colors: [
            CGColor(colorSpace: rgbSpace, components: [0.87, 0.56, 0.18, 1.0])!,
            CGColor(colorSpace: rgbSpace, components: [0.62, 0.31, 0.09, 1.0])!
        ] as CFArray,
        locations: [0.0, 1.0]
    )

    /// Late-night tea cup is shown only when enabled, Christmas decor is NOT active, and we are inside 23:00–05:00.
    static func isVisible(settings: CatSettings = .shared, now: Date? = nil) -> Bool {
        settings.nightCompanionEnabled
            && !settings.effectiveChristmasActive
            && NightCompanionCalendar.isLateNightWindow(now)
    }

    /// Steam opacity (`1 -> 0` smoothly over `30...45s` idle; hard `0` once deeply settled or `idleSeconds >= 45`)
    /// so the app reliably drops to 0% CPU `.paused` idle sleep with zero stray steam redraws.
    static func effectiveNightSteamAlpha(idleSeconds: CGFloat, isDeeplySettled: Bool) -> CGFloat {
        if isDeeplySettled || idleSeconds >= 45.0 {
            return 0
        }
        if idleSeconds <= 30.0 {
            return 1.0
        }
        let t = (idleSeconds - 30.0) / 15.0
        let u = max(0, min(1, 1.0 - t))
        return u * u * (3.0 - 2.0 * u)
    }

    /// Draws a warm minimalist stoneware ceramic tea cup on a small saucer with a soft amber desk-lamp glow
    /// in shared desk coordinate space (matching `ChristmasStageRenderer.drawDeskFestiveProps` inside `drawDeskLayer`,
    /// where `flipped` and Duo `kbOffsetX` are already applied on `ctx`).
    static func draw(
        in ctx: CGContext,
        time: CGFloat,
        steamAlpha: CGFloat,
        isDuo: Bool,
        duoSpacing: CGFloat,
        flipped: Bool
    ) {
        _ = isDuo
        _ = duoSpacing
        _ = flipped

        // Same clean, non-overlapping right-desk corner as the Christmas hot cocoa mug (x: 318..354, baseY: 232)
        let cx: CGFloat = 333.5
        let baseY: CGFloat = 232.0

        ctx.saveGState()
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        // 1. Soft warm amber desk-lamp ambient glow halo (kept inside x <= 358.5 to avoid right-edge clip)
        let haloCenter = CGPoint(x: cx - 1.5, y: baseY - 11.0)
        if let haloGrad = haloGradient {
            ctx.drawRadialGradient(
                haloGrad,
                startCenter: haloCenter,
                startRadius: 1.5,
                endCenter: haloCenter,
                endRadius: 26.0,
                options: []
            )
        }

        // Subtle warm desk reflection under saucer
        ctx.setFillColor(red: 1.0, green: 0.76, blue: 0.36, alpha: 0.13)
        ctx.fillEllipse(in: CGRect(x: cx - 18.0, y: baseY - 2.2, width: 36.0, height: 8.8))

        // 2. Saucer contact shadow & minimalist stoneware saucer
        ctx.setFillColor(red: 0, green: 0, blue: 0, alpha: 0.21)
        ctx.fillEllipse(in: CGRect(x: cx - 15.2, y: baseY - 0.6, width: 30.8, height: 6.2))

        let saucerRect = CGRect(x: cx - 15.0, y: baseY - 2.6, width: 30.0, height: 7.2)
        ctx.saveGState()
        ctx.addEllipse(in: saucerRect)
        ctx.clip()
        if let saucerGrad = saucerGradient {
            ctx.drawLinearGradient(
                saucerGrad,
                start: CGPoint(x: saucerRect.minX, y: saucerRect.midY),
                end: CGPoint(x: saucerRect.maxX, y: saucerRect.midY),
                options: []
            )
        }
        ctx.restoreGState()

        ctx.setStrokeColor(red: 0.54, green: 0.45, blue: 0.36, alpha: 0.78)
        ctx.setLineWidth(0.85)
        ctx.strokeEllipse(in: saucerRect)

        // Saucer inner recess
        ctx.setFillColor(red: 0.74, green: 0.65, blue: 0.55, alpha: 0.40)
        ctx.fillEllipse(in: CGRect(x: cx - 10.0, y: baseY - 1.3, width: 20.0, height: 4.2))

        // 3. Stoneware tea cup handle on right side
        let topY: CGFloat = baseY - 17.5
        let botY: CGFloat = baseY + 0.5
        let topHalfW: CGFloat = 10.5
        let botHalfW: CGFloat = 7.6
        let midY: CGFloat = (topY + botY) * 0.5

        let handlePath = CGMutablePath()
        handlePath.addArc(
            center: CGPoint(x: cx + 9.4, y: midY + 0.2),
            radius: 5.0,
            startAngle: -.pi * 0.44,
            endAngle: .pi * 0.44,
            clockwise: false
        )
        ctx.setStrokeColor(red: 0.55, green: 0.45, blue: 0.35, alpha: 0.96)
        ctx.setLineWidth(3.6)
        ctx.addPath(handlePath)
        ctx.strokePath()
        ctx.setStrokeColor(red: 0.90, green: 0.85, blue: 0.77, alpha: 1.0)
        ctx.setLineWidth(2.0)
        ctx.addPath(handlePath)
        ctx.strokePath()

        // 4. Tapered handmade stoneware ceramic tea cup body
        let cupPath = CGMutablePath()
        cupPath.move(to: CGPoint(x: cx - topHalfW, y: topY))
        cupPath.addQuadCurve(
            to: CGPoint(x: cx - botHalfW, y: botY),
            control: CGPoint(x: cx - topHalfW - 0.3, y: botY - 4.2)
        )
        cupPath.addQuadCurve(
            to: CGPoint(x: cx + botHalfW, y: botY),
            control: CGPoint(x: cx, y: botY + 2.4)
        )
        cupPath.addQuadCurve(
            to: CGPoint(x: cx + topHalfW, y: topY),
            control: CGPoint(x: cx + topHalfW + 0.3, y: botY - 4.2)
        )
        cupPath.closeSubpath()

        ctx.saveGState()
        ctx.addPath(cupPath)
        ctx.clip()

        if let cupGrad = cupGradient {
            ctx.drawLinearGradient(
                cupGrad,
                start: CGPoint(x: cx - topHalfW, y: midY),
                end: CGPoint(x: cx + topHalfW, y: midY),
                options: []
            )
        }

        // Warm unglazed clay foot band along bottom of stoneware cup
        ctx.setFillColor(red: 0.71, green: 0.55, blue: 0.42, alpha: 0.72)
        ctx.fill(CGRect(x: cx - topHalfW, y: botY - 2.6, width: topHalfW * 2.0, height: 5.5))

        // Soft vertical ceramic glaze catchlight on left
        ctx.setFillColor(red: 1.0, green: 0.98, blue: 0.94, alpha: 0.38)
        ctx.fillEllipse(in: CGRect(x: cx - 7.8, y: topY + 3.2, width: 3.1, height: 10.6))

        // Tiny artisan stoneware speckles
        ctx.setFillColor(red: 0.50, green: 0.40, blue: 0.31, alpha: 0.32)
        for (sx, sy): (CGFloat, CGFloat) in [(-2.6, midY + 2.8), (4.4, midY - 1.2), (1.8, midY + 4.4)] {
            ctx.fillEllipse(in: CGRect(x: cx + sx - 0.6, y: sy - 0.6, width: 1.2, height: 1.2))
        }
        ctx.restoreGState()

        // Crisp ceramic cup contour
        ctx.setStrokeColor(red: 0.48, green: 0.39, blue: 0.31, alpha: 0.80)
        ctx.setLineWidth(0.95)
        ctx.addPath(cupPath)
        ctx.strokePath()

        // Delicate warm crescent-moon glaze stamp on cup front
        ctx.saveGState()
        let moonCenter = CGPoint(x: cx - 0.2, y: midY + 1.4)
        let moonOuter = CGMutablePath()
        moonOuter.addArc(center: moonCenter, radius: 3.0, startAngle: 0.45, endAngle: 2.0 * .pi - 0.75, clockwise: false)
        moonOuter.addArc(
            center: CGPoint(x: moonCenter.x + 1.3, y: moonCenter.y - 0.5),
            radius: 2.3,
            startAngle: 2.0 * .pi - 0.85,
            endAngle: 0.55,
            clockwise: true
        )
        moonOuter.closeSubpath()
        ctx.setFillColor(red: 0.72, green: 0.52, blue: 0.28, alpha: 0.58)
        ctx.addPath(moonOuter)
        ctx.fillPath()
        ctx.restoreGState()

        // 5. Cream ceramic rim & steeped warm amber tea surface
        let rimRect = CGRect(x: cx - topHalfW - 0.3, y: topY - 2.5, width: (topHalfW + 0.3) * 2.0, height: 5.2)
        ctx.setFillColor(red: 0.97, green: 0.94, blue: 0.89, alpha: 1.0)
        ctx.fillEllipse(in: rimRect)
        ctx.setStrokeColor(red: 0.54, green: 0.44, blue: 0.35, alpha: 0.74)
        ctx.setLineWidth(0.8)
        ctx.strokeEllipse(in: rimRect)

        let teaRect = rimRect.insetBy(dx: 1.8, dy: 1.05)
        ctx.saveGState()
        ctx.addEllipse(in: teaRect)
        ctx.clip()
        if let teaGrad = teaGradient {
            ctx.drawRadialGradient(
                teaGrad,
                startCenter: CGPoint(x: teaRect.midX - 2.2, y: teaRect.midY - 0.4),
                startRadius: 0.8,
                endCenter: CGPoint(x: teaRect.midX, y: teaRect.midY),
                endRadius: teaRect.width * 0.56,
                options: [.drawsAfterEndLocation]
            )
        }
        // Soft golden liquid specular sheen
        ctx.setFillColor(red: 1.0, green: 0.91, blue: 0.68, alpha: 0.52)
        ctx.fillEllipse(in: CGRect(x: teaRect.minX + 2.4, y: teaRect.midY - 0.9, width: 5.4, height: 1.4))
        ctx.restoreGState()

        // 6. Two delicate rising translucent steam curls (strictly omitted when steamAlpha <= 0.02!)
        let clampedSteam = max(0, min(1, steamAlpha))
        if clampedSteam > 0.02 {
            for idx in 0..<2 {
                let offset = CGFloat(idx) * 2.25
                let sx = cx - 3.6 + CGFloat(idx) * 6.2
                let drift = sin(time * 1.35 + offset) * 2.3
                let wispAlpha = min(0.68, (0.28 + 0.10 * sin(time * 1.85 + offset)) * clampedSteam)
                let wisp = CGMutablePath()
                wisp.move(to: CGPoint(x: sx, y: topY - 3.0))
                wisp.addCurve(
                    to: CGPoint(x: sx + drift * 0.55, y: topY - 20.5),
                    control1: CGPoint(x: sx - 4.0 + drift, y: topY - 9.0),
                    control2: CGPoint(x: sx + 4.2 - drift, y: topY - 15.0)
                )
                ctx.setStrokeColor(red: 1.0, green: 0.96, blue: 0.88, alpha: wispAlpha)
                ctx.setLineWidth(1.75)
                ctx.addPath(wisp)
                ctx.strokePath()
            }
        }

        ctx.restoreGState()
    }
}

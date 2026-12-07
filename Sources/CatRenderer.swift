import Foundation
import CoreGraphics
import CoreText
import AppKit

enum CatHitZone {
    case none
    case head
    case body
    case permissionPill
    case christmasGift
    case christmasTree
    case christmasMug
}

enum CatRenderer {
    static let sharedRGBSpace = CGColorSpaceCreateDeviceRGB()
    private static let sharedGraySpace = CGColorSpaceCreateDeviceGray()

    struct RGBA {
        var r: CGFloat
        var g: CGFloat
        var b: CGFloat
        var a: CGFloat

        init(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) {
            self.r = r
            self.g = g
            self.b = b
            self.a = a
        }

        static let white = RGBA(1, 1, 1, 1)

        static func hex(_ hex: Int, _ alpha: CGFloat = 1.0) -> RGBA {
            RGBA(
                CGFloat((hex >> 16) & 255) / 255.0,
                CGFloat((hex >> 8) & 255) / 255.0,
                CGFloat(hex & 255) / 255.0,
                alpha
            )
        }

        func withAlpha(_ newAlpha: CGFloat) -> RGBA {
            RGBA(r, g, b, newAlpha)
        }

        func blended(with other: RGBA, t: CGFloat) -> RGBA {
            let c = max(0, min(1, t))
            return RGBA(
                r + (other.r - r) * c,
                g + (other.g - g) * c,
                b + (other.b - b) * c,
                a + (other.a - a) * c
            )
        }

        var cgColor: CGColor {
            var comps: [CGFloat] = [r, g, b, a]
            return CGColor(colorSpace: CatRenderer.sharedRGBSpace, components: &comps)!
        }

        func setFill(in ctx: CGContext) {
            ctx.setFillColor(red: r, green: g, blue: b, alpha: a)
        }

        func setStroke(in ctx: CGContext) {
            ctx.setStrokeColor(red: r, green: g, blue: b, alpha: a)
        }
    }

    static func patterned(_ coat: CatCoatTheme) -> Bool {
        coat == .shorthair || coat == .orangeWhite || coat == .silverShaded || coat == .silverWuhua || coat == .tabbyMittens || coat == .tabbyNaonao || coat == .exoticMimi || coat == .chinchillaYige || coat == .munchkinDobby || coat == .goldenDatou || coat == .ragdollTagore || coat == .blueWhiteGougou || coat == .devonRex
    }
    static func isCustomHomeCat(_ coat: CatCoatTheme) -> Bool {
        coat == .silverWuhua || coat == .silverShaded || coat == .tabbyMittens || coat == .tabbyNaonao || coat == .exoticMimi || coat == .chinchillaYige || coat == .munchkinDobby || coat == .goldenDatou || coat == .ragdollTagore || coat == .blueWhiteGougou || coat == .devonRex
    }
    static func bodyRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .silverWuhua:    return .hex(0xEBECED)
        case .silverShaded:   return .hex(0xC6CBD1)
        case .tabbyMittens:   return .hex(0x585147)
        case .tabbyNaonao:    return .hex(0x6F6554)
        case .exoticMimi:     return .hex(0x8B6441)
        case .shorthair:      return .hex(0xC2C5C1)
        case .orangeWhite:    return .hex(0xF2EEE4)
        case .chinchillaYige: return .hex(0xFAFBFD)
        case .munchkinDobby:  return .hex(0xDCD7CE)
        case .goldenDatou:    return .hex(0xDFB07A)
        case .ragdollTagore:  return .hex(0xEAE3D9)
        case .blueWhiteGougou: return .hex(0xF8F8F6)
        case .devonRex:        return .hex(0xF5F1EA)
        default:              return catBlackRGBA
        }
    }
    static func limbRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .silverWuhua:    return .hex(0xF3F2EE)
        case .silverShaded:   return .hex(0xD8DCE0)
        case .tabbyMittens:   return .hex(0x4E473E)
        case .tabbyNaonao:    return .hex(0x6B6150)
        case .exoticMimi:     return .hex(0x865F3D)
        case .orangeWhite:    return .hex(0xD8AA73)
        case .chinchillaYige: return .hex(0xFAFBFD)
        case .munchkinDobby:  return .hex(0xD4CEC3)
        case .goldenDatou:    return .hex(0xE7BF8E)
        case .ragdollTagore:   return .hex(0x4A3528)
        case .blueWhiteGougou: return .hex(0xF8F8F6)
        case .devonRex:        return .hex(0xF4EFE8)
        default:              return bodyRGBA(coat)
        }
    }
    static func pawRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .silverWuhua:    return .hex(0xFBFBF8)
        case .silverShaded:   return .hex(0xF6F6F3)
        case .tabbyMittens:   return .hex(0xF8F7F3)
        case .tabbyNaonao:    return .hex(0xFAF9F5)
        case .exoticMimi:     return .hex(0xA8825C)
        case .shorthair, .orangeWhite: return .hex(0xF2EEE4)
        case .chinchillaYige: return .hex(0xFFFFFF)
        case .munchkinDobby:  return .hex(0xF9F8F5)
        case .goldenDatou:    return .hex(0xDFC199)
        case .ragdollTagore:  return .hex(0xF6F1EA)
        case .blueWhiteGougou: return .hex(0xFAFBFD)
        case .devonRex:        return .hex(0xF8F5F0)
        case .siamese:        return siamesePointRGBA
        case .classicBlack:   return catBlackRGBA
        }
    }
    static func earTailRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .silverWuhua:    return .hex(0xD6D8DC)
        case .silverShaded:   return .hex(0xBFC0C3)
        case .tabbyMittens:   return .hex(0x453F37)
        case .tabbyNaonao:    return .hex(0x5B5243)
        case .exoticMimi:     return .hex(0x6D4B2F)
        case .chinchillaYige: return .hex(0xF6F8FB)
        case .munchkinDobby:  return .hex(0xC4BDB1)
        case .goldenDatou:    return .hex(0xD9A76E)
        case .ragdollTagore:  return .hex(0x36261E)
        case .blueWhiteGougou: return .hex(0x363B43)
        case .devonRex:        return .hex(0x665040)
        case .siamese:        return siamesePointRGBA
        default:              return limbRGBA(coat)
        }
    }
    static func creaseRGBA(_ coat: CatCoatTheme) -> RGBA {
        switch coat {
        case .silverWuhua:    return .hex(0x9BA0A8, 0.50)
        case .silverShaded:   return .hex(0x858B94, 0.56)
        case .tabbyMittens:   return .hex(0x23211E, 0.68)
        case .tabbyNaonao:    return .hex(0x2D241B, 0.64)
        case .exoticMimi:     return .hex(0x2B231D, 0.64)
        case .chinchillaYige: return .hex(0xB4BECC, 0.48)
        case .munchkinDobby:  return .hex(0x8A8379, 0.52)
        case .goldenDatou:    return .hex(0x8D7050, 0.54)
        case .ragdollTagore:  return .hex(0x463326, 0.62)
        case .blueWhiteGougou: return .hex(0x8D94A0, 0.56)
        case .devonRex:        return .hex(0xA6988D, 0.52)
        case .shorthair, .orangeWhite: return .hex(0x8B8171, 0.60)
        default:              return contourMintRGBA
        }
    }

    static func eyePrimaryRGBA(_ theme: EyeColorTheme) -> RGBA {
        switch theme {
        case .wuhuaEmerald:    return RGBA(0.35, 0.56, 0.48, 1.0)
        case .emeraldSilver:   return RGBA(0.60, 0.63, 0.53, 1.0)
        case .oliveMeadow:     return RGBA(0.70, 0.80, 0.39, 1.0)
        case .naonaoJadeGreen: return .hex(0xA6CC7E)
        case .mimiCopperAmber: return .hex(0xC87422)
        case .neonChartreuse:  return RGBA(0.79, 0.95, 0.25, 1.0)
        case .siameseBlue:     return RGBA(0.69, 0.855, 0.95, 1.0)
        case .warmAmber:       return RGBA(0.98, 0.76, 0.22, 1.0)
        case .iceCyan:         return RGBA(0.45, 0.92, 0.96, 1.0)
        case .referenceHazel:  return RGBA(218.0 / 255.0, 178.0 / 255.0, 87.0 / 255.0, 1.0)
        case .yigeEmerald:     return .hex(0xCBE3DB)
        case .dobbySeafoam:    return .hex(0x9FD1BF)
        case .datouLakeGreen:  return .hex(0x76B29E)
        case .tagoreOceanBlue: return .hex(0x3572A6)
        case .gougouGoldenAmber: return .hex(0xECA82E)
        case .devonOliveAmber:   return .hex(0xC49A3A)
        }
    }

    private static func eyeGlowRGBA(_ theme: EyeColorTheme) -> RGBA {
        switch theme {
        case .wuhuaEmerald:    return RGBA(0.42, 0.66, 0.56, 0.85)
        case .emeraldSilver:   return RGBA(0.62, 0.66, 0.55, 0.85)
        case .oliveMeadow:     return RGBA(0.72, 0.84, 0.38, 0.85)
        case .naonaoJadeGreen: return .hex(0xB8DC8E, 0.85)
        case .mimiCopperAmber: return .hex(0xD4822A, 0.85)
        case .neonChartreuse:  return RGBA(0.77, 0.95, 0.24, 0.85)
        case .siameseBlue:     return RGBA(0.68, 0.85, 0.95, 0.80)
        case .warmAmber:       return RGBA(0.98, 0.74, 0.20, 0.85)
        case .iceCyan:         return RGBA(0.42, 0.90, 0.98, 0.85)
        case .referenceHazel:  return RGBA(218.0 / 255.0, 178.0 / 255.0, 87.0 / 255.0, 0.85)
        case .yigeEmerald:     return .hex(0xE3F4EE, 0.85)
        case .dobbySeafoam:    return .hex(0xC4E9DA, 0.85)
        case .datouLakeGreen:  return .hex(0xA5D6C5, 0.85)
        case .tagoreOceanBlue: return .hex(0x63A4D4, 0.85)
        case .gougouGoldenAmber: return .hex(0xFFD166, 0.85)
        case .devonOliveAmber:   return .hex(0xDEC054, 0.85)
        }
    }

    static let catBlack = NSColor(calibratedRed: 0.085, green: 0.085, blue: 0.095, alpha: 1.0)
    static let blackOutlineWidth: CGFloat = 1.6
    static let contourMint = NSColor(calibratedRed: 0.82, green: 0.92, blue: 0.89, alpha: 0.76)
    static let whiskerColor = NSColor(calibratedRed: 0.88, green: 0.90, blue: 0.92, alpha: 0.72)

    // Siamese Seal-Point Palette (小豆泥风暖奶白躯干 + 柔和丝绒焦糖可可重点色)
    static let siameseCream    = NSColor(calibratedRed: 0.965, green: 0.937, blue: 0.894, alpha: 1.0) // #F6EFE4
    static let siameseLatte    = NSColor(calibratedRed: 0.918, green: 0.859, blue: 0.784, alpha: 1.0) // #EADBC8
    static let siameseMocha    = NSColor(calibratedRed: 0.416, green: 0.314, blue: 0.255, alpha: 1.0) // #6A5041
    static let siamesePoint    = NSColor(calibratedRed: 0.208, green: 0.149, blue: 0.122, alpha: 1.0) // #35261F
    static let siameseInnerEar = NSColor(calibratedRed: 0.365, green: 0.275, blue: 0.228, alpha: 1.0) // #5D463A
    static let siameseOutline  = NSColor(calibratedRed: 0.68,  green: 0.59,  blue: 0.50,  alpha: 0.42) // soft plush rim
    static let siameseCrease   = NSColor(calibratedRed: 0.553, green: 0.471, blue: 0.404, alpha: 0.54) // #8D7867
    static let siameseWhisker  = NSColor(calibratedRed: 0.478, green: 0.388, blue: 0.325, alpha: 0.62) // #7A6353

    static let catBlackRGBA        = RGBA(0.085, 0.085, 0.095, 1.0)
    static let blackOutlineRGBA    = RGBA(1.0, 1.0, 1.0, 0.94)
    static let contourMintRGBA     = RGBA(0.82, 0.92, 0.89, 0.76)
    static let whiskerRGBA         = RGBA(0.88, 0.90, 0.92, 0.72)
    static let siameseCreamRGBA    = RGBA(0.965, 0.937, 0.894, 1.0)
    static let siameseLatteRGBA    = RGBA(0.918, 0.859, 0.784, 1.0)
    static let siameseMochaRGBA    = RGBA(0.416, 0.314, 0.255, 1.0)
    static let siamesePointRGBA    = RGBA(0.208, 0.149, 0.122, 1.0)
    static let siameseInnerEarRGBA = RGBA(0.365, 0.275, 0.228, 1.0)
    static let siameseOutlineRGBA  = RGBA(0.68,  0.59,  0.50,  0.42)
    static let siameseCreaseRGBA   = RGBA(0.553, 0.471, 0.404, 0.54)
    static let siameseWhiskerRGBA  = RGBA(0.478, 0.388, 0.325, 0.62)

    // Pre-allocated Siamese CGGradients (zero per-frame gradient or colorspace allocations!)
    static let siameseBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [siameseCreamRGBA.cgColor, siameseLatteRGBA.cgColor] as CFArray,
        locations: [0.15, 1.0]
    )
    static let siameseMaskGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            siamesePointRGBA.cgColor,
            siamesePointRGBA.withAlpha(0.92).cgColor,
            siameseMochaRGBA.withAlpha(0.62).cgColor,
            siameseMochaRGBA.withAlpha(0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.42, 0.74, 1.0]
    )
    static let siameseMuzzleGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            siamesePointRGBA.cgColor,
            siamesePointRGBA.withAlpha(0.85).cgColor,
            siamesePointRGBA.withAlpha(0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )
    static let siameseIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA(0.56, 0.77, 0.90, 1.0).cgColor,
            RGBA(0.71, 0.87, 0.96, 1.0).cgColor,
            RGBA(0.86, 0.945, 0.99, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )
    static let siameseLegGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            siameseCreamRGBA.withAlpha(0.0).cgColor,
            siameseMochaRGBA.withAlpha(0.75).cgColor,
            siamesePointRGBA.cgColor
        ] as CFArray,
        locations: [0.05, 0.50, 0.82]
    )
    static let siameseLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            siameseCreamRGBA.withAlpha(0.0).cgColor,
            siameseCreamRGBA.cgColor,
            siameseMochaRGBA.cgColor,
            siamesePointRGBA.cgColor
        ] as CFArray,
        locations: [0.0, 0.16, 0.48, 0.78]
    )
    static let silverShadedBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xBEBFC2).cgColor,
            RGBA.hex(0xDCDBD8).cgColor,
            RGBA.hex(0xF1F0EC).cgColor
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )
    static let emeraldIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x464A3D).cgColor, // Upper-lid smoky olive-charcoal shadow
            RGBA.hex(0x7A806B).cgColor, // Mid muted sage-olive iris
            RGBA.hex(0xA6AC96).cgColor, // Translucent celadon-sage lower glass glow
            RGBA.hex(0xB8BEAA).cgColor  // Crisp lower rim catchlight
        ] as CFArray,
        locations: [0.0, 0.34, 0.76, 1.0]
    )
    static let wuhuaBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xD7D9DE).cgColor, // Airy light silver-mist crown
            RGBA.hex(0xF1F0EC).cgColor, // Soft snow-milk neck & shoulders
            RGBA.hex(0xF9F8F4).cgColor  // Pure fluffy cream-white lower chest
        ] as CFArray,
        locations: [0.0, 0.42, 1.0]
    )
    static let silverWuhuaLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF3F2EE, 0.0).cgColor,
            RGBA.hex(0xF3F2EE, 1.0).cgColor,
            RGBA.hex(0xFBFBF8, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.32, 0.72]
    )
    static let silverShadedLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xD8DCE0, 0.0).cgColor,
            RGBA.hex(0xD8DCE0, 1.0).cgColor,
            RGBA.hex(0xD8DCE0, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.32, 1.0]
    )
    static let tabbyMittensLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x4E473E, 0.0).cgColor,
            RGBA.hex(0x4E473E, 1.0).cgColor,
            RGBA.hex(0x4E473E, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.32, 1.0]
    )
    static let tabbyMittensCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF8F7F3, 0.0).cgColor,
            RGBA.hex(0xF8F7F3, 1.0).cgColor
        ] as CFArray,
        locations: [0.60, 0.77]
    )
    static let silverShadedCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF6F6F3, 0.0).cgColor,
            RGBA.hex(0xF6F6F3, 1.0).cgColor
        ] as CFArray,
        locations: [0.62, 0.78]
    )
    static let silverWuhuaCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFBFBF8, 0.0).cgColor,
            RGBA.hex(0xFBFBF8, 1.0).cgColor
        ] as CFArray,
        locations: [0.62, 0.78]
    )
    static let classicMittenCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF2EEE4, 0.0).cgColor,
            RGBA.hex(0xF2EEE4, 1.0).cgColor
        ] as CFArray,
        locations: [0.62, 0.78]
    )
    static let tabbyNaonaoBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x7A6F5C).cgColor, // Natural neutral olive-taupe Dragon Li crown
            RGBA.hex(0x6F6554).cgColor, // Balanced olive-taupe Dragon Li mid-torso
            RGBA.hex(0x635949).cgColor  // Deep olive-taupe Dragon Li base
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )
    static let tabbyNaonaoLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x6B6150, 0.0).cgColor,
            RGBA.hex(0x6B6150, 1.0).cgColor,
            RGBA.hex(0x746A58, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.30, 1.0]
    )
    static let exoticMimiBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x9E754E).cgColor, // Rich warm cinnamon-chestnut crown & shoulders
            RGBA.hex(0x8B6441).cgColor, // Warm toasted chestnut plush torso
            RGBA.hex(0x755133).cgColor  // Deep warm roasted-chestnut base
        ] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )
    static let exoticMimiLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x865F3D, 0.0).cgColor,
            RGBA.hex(0x865F3D, 1.0).cgColor,
            RGBA.hex(0xA8825C, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.28, 0.88]
    )
    private static let mimiCopperIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x8A420E).cgColor, // Deep toasted chestnut upper-lid shadow
            RGBA.hex(0x9E5014).cgColor, // Rich copper-amber mid-upper iris
            RGBA.hex(0xD4822A).cgColor, // Luminous toasted copper-amber lower iris
            RGBA.hex(0xE4983E).cgColor  // Warm honey-copper lower crescent rim
        ] as CFArray,
        locations: [0.0, 0.34, 0.76, 1.0]
    )
    private static let mimiCopperLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xD4822A, 0.0).cgColor,
            RGBA.hex(0x5C3312, 0.36).cgColor,
            RGBA.hex(0x2B190B, 0.88).cgColor
        ] as CFArray,
        locations: [0.0, 0.76, 1.0]
    )
    private static let naonaoJadeIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x5B854B).cgColor, // Soft pine-jade upper shadow
            RGBA.hex(0x7AA665).cgColor, // Clear crystal jade mid-iris
            RGBA.hex(0xC4DF9A).cgColor, // Luminous pale mint-jade lower glow
            RGBA.hex(0xD8EEB5).cgColor  // Bright crystal-celadon lower rim
        ] as CFArray,
        locations: [0.0, 0.34, 0.78, 1.0]
    )
    private static let naonaoLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xC4DF9A, 0.0).cgColor,
            RGBA.hex(0x3D5432, 0.34).cgColor,
            RGBA.hex(0x192215, 0.86).cgColor
        ] as CFArray,
        locations: [0.0, 0.77, 1.0]
    )
    static func isLonghairCoat(_ coat: CatCoatTheme) -> Bool {
        coat == .chinchillaYige || coat == .ragdollTagore
    }

    // 4 New Photo-Accurate Cats: Body, Limb, Cuff, Iris & Limbal Gradients (zero per-frame allocations!)
    static let chinchillaYigeBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFFFFF).cgColor, // Pure radiant snow-white Persian crown
            RGBA.hex(0xFAFBFD).cgColor, // Airy snow-white plush mid ruff
            RGBA.hex(0xF0F4F9).cgColor  // Soft luminous snow-pearl lower coat
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )
    static let chinchillaYigeLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFAFBFD, 0.0).cgColor,
            RGBA.hex(0xFFFFFF, 1.0).cgColor,
            RGBA.hex(0xF7FAFD, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.28, 1.0]
    )
    static let yigeTailPlumeGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFFFFF).cgColor,
            RGBA.hex(0xF2F6FA).cgColor
        ] as CFArray,
        locations: [0.0, 1.0]
    )
    static let munchkinDobbyBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xDFDBD2).cgColor, // Pale frosted silver-cream crown
            RGBA.hex(0xD5CFC4).cgColor, // Soft frosted cream-silver mid torso
            RGBA.hex(0xC9C2B6).cgColor  // Grounded pale stone lower flanks
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )
    static let munchkinDobbyLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xD4CEC3, 0.0).cgColor,
            RGBA.hex(0xD4CEC3, 1.0).cgColor,
            RGBA.hex(0xDDD8CF, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.28, 1.0]
    )
    static let munchkinDobbyCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF9F8F5, 0.0).cgColor,
            RGBA.hex(0xF9F8F5, 1.0).cgColor
        ] as CFArray,
        locations: [0.58, 0.76]
    )
    static let goldenDatouBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xDFB07A).cgColor, // Warm toasted apricot-honey crown
            RGBA.hex(0xE7BF8E).cgColor, // Soft honey-gold chonky torso
            RGBA.hex(0xF6EFE2).cgColor  // Vanilla-cream lower belly
        ] as CFArray,
        locations: [0.0, 0.44, 1.0]
    )
    static let goldenDatouLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xE7BF8E, 0.0).cgColor,
            RGBA.hex(0xE7BF8E, 1.0).cgColor,
            RGBA.hex(0xDFC199, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.28, 0.88]
    )
    static let ragdollTagoreBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xEDE5DA).cgColor, // Airy frosted oatmeal-cream crown/temples
            RGBA.hex(0xDFD2C1).cgColor, // Warm creamy-oatmeal cheeks & upper neck
            RGBA.hex(0xB89F88).cgColor, // Soft smoky-fawn upper shoulders (zero horizontal step!)
            RGBA.hex(0x785E4B).cgColor, // Warm milk-chocolate mid-flanks
            RGBA.hex(0x4E382A).cgColor  // Deep walnut-seal lower haunches
        ] as CFArray,
        locations: [0.0, 0.24, 0.46, 0.74, 1.0]
    )
    static let ragdollTagoreLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x8C735F, 0.0).cgColor,  // Melts softly out from underneath creamy chest ruff
            RGBA.hex(0x68503F, 0.95).cgColor, // Warm cocoa-taupe upper arm
            RGBA.hex(0x4A3528, 1.0).cgColor,  // Rich solid Seal Mitted mid-forearm
            RGBA.hex(0x3B281E, 1.0).cgColor   // Deep seal-espresso wrist before white mitten
        ] as CFArray,
        locations: [0.0, 0.18, 0.48, 0.74]
    )
    static let ragdollTagoreCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF6F1EA, 0.0).cgColor,
            RGBA.hex(0xF6F1EA, 1.0).cgColor
        ] as CFArray,
        locations: [0.72, 0.84]
    )
    // Pre-allocated smooth 2.5D feathered Ragdoll seal-point mask & tail plume gradients (zero per-frame allocs!)
    static let ragdollForeheadFlameGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x221915, 0.94).cgColor,
            RGBA.hex(0x4A392E, 0.76).cgColor,
            RGBA.hex(0x7A6656, 0.28).cgColor,
            RGBA.hex(0x7A6656, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.42, 0.76, 1.0]
    )
    static let ragdollMaskOuterGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x261C17, 0.95).cgColor,
            RGBA.hex(0x4B392E, 0.82).cgColor,
            RGBA.hex(0x7A6554, 0.34).cgColor,
            RGBA.hex(0x7A6554, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.45, 0.78, 1.0]
    )
    static let ragdollMaskCoreGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x110E0E, 0.98).cgColor,
            RGBA.hex(0x1C1613, 0.92).cgColor,
            RGBA.hex(0x2E221B, 0.45).cgColor,
            RGBA.hex(0x2E221B, 0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.48, 0.80, 1.0]
    )
    static let ragdollTailPlumeGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x382820).cgColor,
            RGBA.hex(0x241914).cgColor
        ] as CFArray,
        locations: [0.0, 1.0]
    )
    private static let yigeEmeraldIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xADCBC1).cgColor, // Frosted icy celadon upper tone
            RGBA.hex(0xCBE3DB).cgColor, // Pale water-glass silver-celadon body
            RGBA.hex(0xE3F4EE).cgColor, // Crystalline pale aqua-celadon
            RGBA.hex(0xF4FCFA).cgColor  // Luminous water-glass highlight around pupil
        ] as CFArray,
        locations: [0.0, 0.34, 0.72, 1.0]
    )
    private static let yigeEmeraldLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xE3F4EE, 0.0).cgColor,
            RGBA.hex(0x8AB0A4, 0.14).cgColor,
            RGBA.hex(0x4A695F, 0.50).cgColor
        ] as CFArray,
        locations: [0.0, 0.85, 1.0]
    )
    private static let dobbySeafoamIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x78B09D).cgColor,
            RGBA.hex(0x9FD1BF).cgColor,
            RGBA.hex(0xC4E9DA).cgColor,
            RGBA.hex(0xE4F8EF).cgColor
        ] as CFArray,
        locations: [0.0, 0.34, 0.74, 1.0]
    )
    private static let dobbySeafoamLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xC4E9DA, 0.0).cgColor,
            RGBA.hex(0x639684, 0.18).cgColor,
            RGBA.hex(0x35574C, 0.60).cgColor
        ] as CFArray,
        locations: [0.0, 0.83, 1.0]
    )
    private static let datouLakeGreenIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x4A7D6E).cgColor,
            RGBA.hex(0x76B29E).cgColor,
            RGBA.hex(0xA5D6C5).cgColor,
            RGBA.hex(0xCDEEE2).cgColor
        ] as CFArray,
        locations: [0.0, 0.34, 0.74, 1.0]
    )
    private static let datouLakeGreenLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xA5D6C5, 0.0).cgColor,
            RGBA.hex(0x427062, 0.24).cgColor,
            RGBA.hex(0x24423A, 0.70).cgColor
        ] as CFArray,
        locations: [0.0, 0.80, 1.0]
    )
    private static let tagoreOceanBlueIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x1C436B).cgColor,
            RGBA.hex(0x3572A6).cgColor,
            RGBA.hex(0x63A4D4).cgColor,
            RGBA.hex(0x93C7EB).cgColor
        ] as CFArray,
        locations: [0.0, 0.34, 0.74, 1.0]
    )
    private static let tagoreOceanBlueLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x63A4D4, 0.0).cgColor,
            RGBA.hex(0x1C436B, 0.38).cgColor,
            RGBA.hex(0x0F243B, 0.90).cgColor
        ] as CFArray,
        locations: [0.0, 0.74, 1.0]
    )
    // Gougou (狗狗 · 英短蓝白) Pure Snow-White Limb & Luminous British Copper-Amber Iris Gradients
    static let blueWhiteGougouLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF8F8F6, 0.0).cgColor,
            RGBA.hex(0xF8F8F6, 1.0).cgColor,
            RGBA.hex(0xFAFBFD, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.06, 1.0]
    )
    private static let gougouGoldenAmberIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xD67F1F).cgColor, // Rich British copper-amber
            RGBA.hex(0xECA82E).cgColor, // Luminous golden-honey
            RGBA.hex(0xD9A236).cgColor, // Warm golden mid-iris
            RGBA.hex(0xB88E32).cgColor  // Brassy olive-ochre pupillary collar
        ] as CFArray,
        locations: [0.0, 0.42, 0.78, 1.0]
    )
    private static let gougouGoldenAmberLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xECA82E, 0.0).cgColor,
            RGBA.hex(0x6E471B, 0.34).cgColor,
            RGBA.hex(0x3B2814, 0.90).cgColor
        ] as CFArray,
        locations: [0.0, 0.76, 1.0]
    )
    // 15th Companion: Devon Rex Kitten (德文卷毛猫) Warm Ivory-Lambskin Body, Limb, Translucent Shell-Rose Ear & Olive-Amber Iris Gradients
    static let devonRexBodyGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF8F5EF).cgColor, // Warm ivory-lambskin crown
            RGBA.hex(0xF2E6E4).cgColor, // Subtle baby-pink kitten skin undertone at throat
            RGBA.hex(0xEFEAE1).cgColor  // Lambskin cream lower coat
        ] as CFArray,
        locations: [0.0, 0.42, 1.0]
    )
    static let devonRexLimbGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF4EFE8, 0.0).cgColor,
            RGBA.hex(0xF4EFE8, 1.0).cgColor,
            RGBA.hex(0xF8F5F0, 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.22, 1.0]
    )
    static let devonRexCuffGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF8F5F0, 0.0).cgColor,
            RGBA.hex(0xF8F5F0, 1.0).cgColor
        ] as CFArray,
        locations: [0.58, 0.76]
    )
    static let devonInnerEarGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xF0B8B5, 0.88).cgColor,
            RGBA.hex(0xDF9596, 0.88).cgColor,
            RGBA.hex(0xC47478, 0.88).cgColor
        ] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )
    private static let devonOliveAmberIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x524723).cgColor,
            RGBA.hex(0x8F7D34).cgColor,
            RGBA.hex(0xC99E3B).cgColor,
            RGBA.hex(0xE3BE58).cgColor
        ] as CFArray,
        locations: [0.0, 0.34, 0.74, 1.0]
    )
    private static let devonOliveAmberLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xC99E3B, 0.0).cgColor,
            RGBA.hex(0x5E4A22, 0.38).cgColor,
            RGBA.hex(0x2A2112, 0.88).cgColor
        ] as CFArray,
        locations: [0.0, 0.76, 1.0]
    )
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
    static let wuhuaIrisGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x224238).cgColor, // Deep sea-pine upper rim shadow
            RGBA.hex(0x467967).cgColor, // Photo-4 cool blue-green jade emerald
            RGBA.hex(0x74A893).cgColor, // Clear sea-glass emerald lower glow
            RGBA.hex(0x96C2B0).cgColor  // Bright lower crescent rim
        ] as CFArray,
        locations: [0.0, 0.35, 0.76, 1.0]
    )
    private static let emeraldLimbalGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x9EA48E, 0.0).cgColor,
            RGBA.hex(0x464A3D, 0.32).cgColor,
            RGBA.hex(0x1E201B, 0.82).cgColor
        ] as CFArray,
        locations: [0.0, 0.78, 1.0]
    )
    private static let yarnBallGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFB3A7).cgColor, // Subtle warm-peach upper highlight
            RGBA.hex(0xF27D72).cgColor, // Rich warm coral-pink body
            RGBA.hex(0xC8564D).cgColor  // Deeper coral-rose rim
        ] as CFArray,
        locations: [0.0, 0.56, 1.0]
    )
    private static let festiveYarnBallGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xEE525B).cgColor, // Warm velvet crimson upper highlight
            RGBA.hex(0xC9242E).cgColor, // Rich holiday crimson body
            RGBA.hex(0x8A141C).cgColor  // Deep berry-crimson rim
        ] as CFArray,
        locations: [0.0, 0.54, 1.0]
    )
    private static let butterflyUpperWingGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0x9AD4FF, 0.96).cgColor, // Soft sky-blue outer wing
            RGBA.hex(0xC7B8FF, 0.94).cgColor  // Pastel lavender inner wing
        ] as CFArray,
        locations: [0.0, 1.0]
    )
    private static let butterflyLowerWingGradient: CGGradient? = CGGradient(
        colorsSpace: sharedRGBSpace,
        colors: [
            RGBA.hex(0xFFE27A, 0.96).cgColor, // Warm pastel gold
            RGBA.hex(0xFFC86B, 0.94).cgColor  // Soft honey-amber edge
        ] as CFArray,
        locations: [0.0, 1.0]
    )
    private static let referenceHazelCollarGradient: CGGradient? = {
        func collarColor(t: CGFloat, alpha: CGFloat = 1.0) -> CGColor {
            let mix = t * t * (3.0 - 2.0 * t)
            return RGBA(
                (218.0 - 77.0 * mix) / 255.0,
                (178.0 - 33.0 * mix) / 255.0,
                (87.0 + 41.0 * mix) / 255.0,
                alpha
            ).cgColor
        }
        let colors: [CGColor] = [
            collarColor(t: 1.0, alpha: 1.0),
            collarColor(t: 0.75, alpha: 1.0),
            collarColor(t: 0.50, alpha: 1.0),
            collarColor(t: 0.25, alpha: 1.0),
            collarColor(t: 0.0, alpha: 0.0)
        ]
        let locations: [CGFloat] = [0.0, 0.25, 0.50, 0.75, 1.0]
        return CGGradient(colorsSpace: sharedRGBSpace, colors: colors as CFArray, locations: locations)
    }()

    // Pre-rendered @4x (104x104 BGRA8888) unclipped iris base sprite cache keyed by EyeColorTheme
    private static var irisSpriteCache: [EyeColorTheme: CGImage] = [:]

    private static func cachedIrisSprite(for theme: EyeColorTheme) -> CGImage? {
        if let hit = irisSpriteCache[theme] { return hit }
        let pxSize = 104 // 26x26pt @4x Retina
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        guard let bctx = CGContext(
            data: nil,
            width: pxSize,
            height: pxSize,
            bitsPerComponent: 8,
            bytesPerRow: pxSize * 4,
            space: sharedRGBSpace,
            bitmapInfo: bitmapInfo
        ) else { return nil }

        let half = CGFloat(pxSize) * 0.5
        bctx.translateBy(x: half, y: half)
        bctx.scaleBy(x: half, y: -half)
        bctx.setAllowsAntialiasing(true)
        bctx.setShouldAntialias(true)

        eyePrimaryRGBA(theme).setFill(in: bctx)
        bctx.fill(CGRect(x: -1.0, y: -1.0, width: 2.0, height: 2.0))

        if theme == .siameseBlue, let irisGrad = siameseIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else if theme == .wuhuaEmerald, let irisGrad = wuhuaIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = emeraldLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.0 / 11.5)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .emeraldSilver, let irisGrad = emeraldIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = emeraldLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.2 / 11.5)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .mimiCopperAmber, let irisGrad = mimiCopperIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = mimiCopperLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 9.0 / 8.2)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .naonaoJadeGreen, let irisGrad = naonaoJadeIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = naonaoLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.2 / 11.5)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .yigeEmerald, let irisGrad = yigeEmeraldIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = yigeEmeraldLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.0 / 11.4)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .dobbySeafoam, let irisGrad = dobbySeafoamIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = dobbySeafoamLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.0 / 11.4)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .datouLakeGreen, let irisGrad = datouLakeGreenIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = datouLakeGreenLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.1 / 11.5)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .tagoreOceanBlue, let irisGrad = tagoreOceanBlueIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = tagoreOceanBlueLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 12.0 / 11.4)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .gougouGoldenAmber, let irisGrad = gougouGoldenAmberIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = gougouGoldenAmberLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 11.6 / 11.0)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        } else if theme == .devonOliveAmber, let irisGrad = devonOliveAmberIrisGradient {
            bctx.drawLinearGradient(
                irisGrad,
                start: CGPoint(x: 0, y: -1.0),
                end: CGPoint(x: 0, y: 1.0),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            if let limbalGrad = devonOliveAmberLimbalGradient {
                bctx.saveGState()
                bctx.scaleBy(x: 1.0, y: 11.6 / 11.0)
                bctx.drawRadialGradient(
                    limbalGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 1.0,
                    options: [.drawsAfterEndLocation]
                )
                bctx.restoreGState()
            }
        }

        guard let img = bctx.makeImage() else { return nil }
        irisSpriteCache[theme] = img
        return img
    }

    // Pre-cached static CoatMark head/skull metadata & depths (zero per-frame heap array allocations!)
    private struct PreparedCoatMark {
        let mark: CoatMark
        let minY: CGFloat
        let depths: [CGFloat]
    }

    private struct PreparedCoatPattern {
        let marks: [PreparedCoatMark]
        let bibIndex: Int?
    }

    private static let preparedCoatPatterns: [CatCoatTheme: PreparedCoatPattern] = {
        var dict: [CatCoatTheme: PreparedCoatPattern] = [:]
        for coat in CatCoatTheme.allCases {
            let rawMarks = CoatPatterns.marks(for: coat)
            guard !rawMarks.isEmpty else { continue }
            var bibIdx: Int? = nil
            var prepared: [PreparedCoatMark] = []
            prepared.reserveCapacity(rawMarks.count)
            for (idx, rawMark) in rawMarks.enumerated() {
                let m: CoatMark
                if coat == .tabbyNaonao {
                    let xScale: CGFloat = rawMark.head ? 0.86 : 1.04
                    m = CoatMark(
                        head: rawMark.head,
                        skull: rawMark.skull,
                        clipToBib: rawMark.clipToBib,
                        width: rawMark.width,
                        rgb: rawMark.rgb,
                        alpha: rawMark.alpha,
                        points: rawMark.points.map { CGPoint(x: $0.x * xScale, y: $0.y) }
                    )
                } else {
                    m = rawMark
                }
                if bibIdx == nil && m.head && !m.skull && m.rgb == 0xF2EEE4 && m.points.contains(where: { abs($0.x) > 46 }) {
                    bibIdx = idx
                }
                var minY: CGFloat = .greatestFiniteMagnitude
                for pt in m.points where pt.y < minY {
                    minY = pt.y
                }
                if minY == .greatestFiniteMagnitude { minY = 0 }

                var depths: [CGFloat] = []
                if m.head && !m.skull && !m.clipToBib {
                    let whiteSurface = (m.rgb == 0xF2EEE4)
                    depths.reserveCapacity(m.points.count)
                    for pt in m.points {
                        if coat == .orangeWhite {
                            let radius = max(0, 1.0 - (pt.x / 46.0) * (pt.x / 46.0) - (pt.y / 40.0) * (pt.y / 40.0))
                            let surface = whiteSurface ? radius * radius * (3.0 - 2.0 * radius) : sqrt(radius)
                            depths.append(29.6 * surface)
                        } else {
                            depths.append(27.5)
                        }
                    }
                }
                prepared.append(PreparedCoatMark(mark: m, minY: minY, depths: depths))
            }
            dict[coat] = PreparedCoatPattern(marks: prepared, bibIndex: bibIdx)
        }
        return dict
    }()

    private static let tabbyTailRings: [CGFloat]        = [0.30, 0.50, 0.68, 0.85]
    private static let naonaoTailRings: [CGFloat]       = [0.26, 0.46, 0.65, 0.83]
    private static let exoticMimiTailRings: [CGFloat]   = [0.22, 0.42, 0.61, 0.80]
    private static let dobbyTailRings: [CGFloat]        = [0.24, 0.44, 0.64, 0.82]
    private static let wuhuaTailRings: [CGFloat]        = [0.54, 0.76]
    private static let silverShadedTailRings: [CGFloat] = [0.46, 0.68, 0.86]
    private static let defaultTailRings: [CGFloat]      = [0.50, 0.78]

    // Pre-rendered 64x64 grayscale radial falloff mask for zero-allocation radial glows of any color/radius
    private static let radialGlowMask: CGImage? = {
        let size = 64
        let center = CGFloat(size) * 0.5
        let maxR = center - 1.0
        var pixels = [UInt8](repeating: 0, count: size * size)
        for y in 0..<size {
            let dy = (CGFloat(y) + 0.5) - center
            for x in 0..<size {
                let dx = (CGFloat(x) + 0.5) - center
                let dist = hypot(dx, dy) / maxR
                if dist < 1.0 {
                    pixels[y * size + x] = UInt8((1.0 - dist) * 255.0 + 0.5)
                }
            }
        }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(
            width: size,
            height: size,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: size,
            space: sharedGraySpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
    }()

    // Lightweight CoreText line cache replacing per-frame NSGraphicsContext + NSAttributedString allocations
    private static let fontKeyLegendSingle = NSFont.systemFont(ofSize: 5.2, weight: .semibold) as CTFont
    private static let fontKeyLegendMulti  = NSFont.systemFont(ofSize: 4.2, weight: .semibold) as CTFont
    private static let fontBadgeSingle     = NSFont.systemFont(ofSize: 11.5, weight: .bold) as CTFont
    private static let fontBadgeMulti      = NSFont.systemFont(ofSize: 10.0, weight: .bold) as CTFont
    private static let fontEditButton      = NSFont.systemFont(ofSize: 10.5, weight: .semibold) as CTFont
    private static let fontEditScale       = NSFont.monospacedDigitSystemFont(ofSize: 9.5, weight: .semibold) as CTFont
    private static let fontSleepZ          = NSFont.systemFont(ofSize: 12.0, weight: .bold) as CTFont
    private static let fontScarfBadge      = NSFont.systemFont(ofSize: 7.4, weight: .bold) as CTFont
    private static let fontFuCollarGlyph   = NSFont.systemFont(ofSize: 6.4, weight: .bold) as CTFont

    private static let cgColorWhite          = RGBA.white.cgColor
    private static let cgColorBadgeText      = RGBA(0.12, 0.12, 0.14, 1.0).cgColor
    private static let cgColorPermissionText = RGBA(0.95, 0.97, 0.90, 1.0).cgColor
    private static let cgColorKeyLegendDark      = RGBA(0.14, 0.14, 0.16, 0.78).cgColor
    private static let cgColorKeyLegendLight     = RGBA(0.88, 0.90, 0.92, 0.82).cgColor
    private static let cgColorKeyLegendHollyGold = RGBA.hex(0xE8C66A, 0.94).cgColor
    private static let cgColorKeyLegendHollyDark = RGBA.hex(0x2C221A, 0.86).cgColor
    private static let cgColorScarfGold      = RGBA.hex(0xF6D87E).cgColor
    private static let cgColorScarfShadow    = RGBA.hex(0x6B0A10, 0.86).cgColor
    private static let cgColorFuGold         = RGBA.hex(0xF0C54A).cgColor
    private static let cgColorFuGoldShadow   = RGBA.hex(0xC48F1B, 0.82).cgColor

    private struct TextCacheKey: Hashable {
        let text: String
        let styleID: Int
    }

    private struct CachedTextLine {
        let line: CTLine
        let width: CGFloat
        let ascent: CGFloat
        let descent: CGFloat
        let leading: CGFloat
        var height: CGFloat { ascent + descent + leading }
    }

    private static var textLineCache: [TextCacheKey: CachedTextLine] = [:]

    private static func makeTextLine(text: String, font: CTFont, color: CGColor?, useContextColor: Bool = false) -> CachedTextLine {
        var attrs: [CFString: Any] = [kCTFontAttributeName: font]
        if useContextColor {
            attrs[kCTForegroundColorFromContextAttributeName] = kCFBooleanTrue
        } else if let color {
            attrs[kCTForegroundColorAttributeName] = color
        }
        let attrStr = CFAttributedStringCreate(nil, text as CFString, attrs as CFDictionary)!
        let line = CTLineCreateWithAttributedString(attrStr)
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
        return CachedTextLine(line: line, width: width, ascent: ascent, descent: descent, leading: leading)
    }

    private static func cachedTextLine(_ text: String, styleID: Int) -> CachedTextLine {
        let key = TextCacheKey(text: text, styleID: styleID)
        if let hit = textLineCache[key] { return hit }
        if textLineCache.count >= 64 {
            textLineCache.removeAll(keepingCapacity: true)
        }
        let created: CachedTextLine
        switch styleID {
        case 0: created = makeTextLine(text: text, font: fontBadgeSingle, color: cgColorBadgeText)
        case 1: created = makeTextLine(text: text, font: fontBadgeMulti, color: cgColorBadgeText)
        case 2: created = makeTextLine(text: text, font: fontEditButton, color: cgColorWhite)
        case 3: created = makeTextLine(text: text, font: fontEditScale, color: cgColorWhite)
        case 4: created = makeTextLine(text: text, font: fontEditButton, color: cgColorPermissionText)
        case 6: created = makeTextLine(text: text, font: fontScarfBadge, color: cgColorScarfGold)
        case 7: created = makeTextLine(text: text, font: fontScarfBadge, color: cgColorScarfShadow)
        case 8: created = makeTextLine(text: text, font: fontFuCollarGlyph, color: cgColorFuGold)
        case 9: created = makeTextLine(text: text, font: fontFuCollarGlyph, color: cgColorFuGoldShadow)
        default: created = makeTextLine(text: text, font: fontSleepZ, color: nil, useContextColor: true)
        }
        textLineCache[key] = created
        return created
    }

    private static func drawCenteredTextLine(_ tl: CachedTextLine, in ctx: CGContext, centerX: CGFloat, centerY: CGFloat, yOffset: CGFloat = 0) {
        ctx.saveGState()
        ctx.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        ctx.textPosition = CGPoint(
            x: centerX - tl.width * 0.5,
            y: centerY + (tl.ascent - tl.descent) * 0.5 + yOffset
        )
        CTLineDraw(tl.line, ctx)
        ctx.restoreGState()
    }

    static var permissionPillRect: CGRect {
        let w = CatPhysics.activeCanvasSize.width
        return CGRect(x: (w - 176) * 0.5, y: 294, width: 176, height: 22)
    }
    static var editFlipButtonRect: CGRect {
        let w = CatPhysics.activeCanvasSize.width
        return CGRect(x: w * 0.5 - 86, y: 12, width: 82, height: 24)
    }
    static var editDoneButtonRect: CGRect {
        let w = CatPhysics.activeCanvasSize.width
        return CGRect(x: w * 0.5 + 4, y: 12, width: 82, height: 24)
    }
    static var editCorners: [CGPoint] {
        let size = CatPhysics.activeCanvasSize
        return [
            CGPoint(x: 10, y: 10),                   // 0: top-left
            CGPoint(x: size.width - 10, y: 10),      // 1: top-right
            CGPoint(x: 10, y: size.height - 10),     // 2: bottom-left
            CGPoint(x: size.width - 10, y: size.height - 10) // 3: bottom-right
        ]
    }

    static func editScalePillRect(scale: CGFloat) -> CGRect {
        let size = CatPhysics.activeCanvasSize
        let scaleStr = String(format: "%.0f%%", scale * 100)
        let stl = cachedTextLine(scaleStr, styleID: 3)
        let pillW = max(40, stl.width + 14)
        let pillH = stl.height + 6
        return CGRect(x: size.width * 0.5 - pillW * 0.5, y: 298 - pillH * 0.5, width: pillW, height: pillH)
    }

    /// Edit-mode hit test in unflipped active canvas coordinates (360x320 solo, (368+spacing)x320 duo):
    /// 0..3 = corner resize handles, 10 = flip button, 11 = done button, 13 = scale reset badge, 12 = inside edit box, -1 = outside.
    static func hitTestEditOverlay(point p: CGPoint) -> Int {
        if editFlipButtonRect.insetBy(dx: -2, dy: -2).contains(p) { return 10 }
        if editDoneButtonRect.insetBy(dx: -2, dy: -2).contains(p) { return 11 }
        if editScalePillRect(scale: CatSettings.shared.scale).insetBy(dx: -4, dy: -4).contains(p) { return 13 }
        for (idx, c) in editCorners.enumerated() {
            if hypot(p.x - c.x, p.y - c.y) <= 18.0 { return idx }
        }
        let size = CatPhysics.activeCanvasSize
        if CGRect(x: 6, y: 6, width: size.width - 12, height: size.height - 12).contains(p) { return 12 }
        return -1
    }

    private static func headLift(for coat: CatCoatTheme) -> CGFloat {
        switch coat {
        case .siamese:         return -3.0
        case .devonRex:        return -1.8
        case .blueWhiteGougou: return -1.2
        case .exoticMimi:      return 4.5
        case .chinchillaYige:  return 2.8
        case .munchkinDobby:   return 10.2
        case .goldenDatou:     return 2.2
        case .ragdollTagore:   return -0.5
        default:               return 0.0
        }
    }

    private static func headHitCenter(for physics: CatPhysics, coat: CatCoatTheme) -> CGPoint {
        let cx = CatPhysics.seatAnchor.x + physics.bodyShiftX.value
        let breath = physics.breathingOffset
        return CGPoint(x: cx + physics.bodyTilt.value * 42, y: 124 + headLift(for: coat) + physics.headOffsetY.value + breath)
    }

    /// Hit test in 360x320 logical canvas coordinates for smart click-through & petting.
    static func hitTest(point p: CGPoint, physics: CatPhysics, showPermissionPill: Bool) -> CatHitZone {
        let stage = ChristmasStageController.shared
        if stage.giftPhase != .hidden {
            let stageRect = CGRect(origin: .zero, size: CatPhysics.soloCanvasSize)
            if stage.hitTestInteractiveGiftOrKeepsake(at: p, stageRect: stageRect, isDuo: false) {
                return .christmasGift
            }
        }
        if stage.hitTestMiniChristmasTree(at: p, isDuo: false, duoSpacing: 0) {
            return .christmasTree
        }
        if stage.hitTestHotCocoaMug(at: p, isDuo: false, duoSpacing: 0) {
            return .christmasMug
        }

        if showPermissionPill && permissionPillRect.insetBy(dx: -4, dy: -4).contains(p) {
            return .permissionPill
        }

        let cx = CatPhysics.seatAnchor.x + physics.bodyShiftX.value
        let isDownDog = physics.downwardDogBlend > 0.35
        let isSleepBellyUp = physics.lieIntensity.value > 0.60 && physics.sleepStyle == .bellyUpSprawl
        let isSleepCurl = physics.lieIntensity.value > 0.60 && physics.sleepStyle == .curledBall
        let isSleepSide = physics.lieIntensity.value > 0.60 && physics.sleepStyle == .sideSleeper
        let isBellyUp = physics.bellyUpBlend > 0.35 || isSleepBellyUp
        let headCenter: CGPoint
        if isDownDog {
            headCenter = CGPoint(x: cx - 56.0, y: 196.0)
        } else if isSleepBellyUp {
            headCenter = CGPoint(x: cx - 24.0, y: 162.0)
        } else if isBellyUp {
            headCenter = CGPoint(x: cx - 1.5, y: 118.5)
        } else if isSleepCurl {
            headCenter = CGPoint(x: cx - 18.0, y: 204.0)
        } else if isSleepSide {
            headCenter = CGPoint(x: cx - 42.0, y: 196.0)
        } else {
            headCenter = headHitCenter(for: physics, coat: CatSettings.shared.coatTheme)
        }

        // Head hit ellipse (strictly on the cat's head — never overlaps keyboard)
        let hRx: CGFloat = isDownDog ? 34.0 : ((isSleepCurl || isSleepSide || isSleepBellyUp) ? 32.0 : (isBellyUp ? 48.0 : 44.0))
        let hRy: CGFloat = isDownDog ? 28.0 : ((isSleepCurl || isSleepSide || isSleepBellyUp) ? 26.0 : (isBellyUp ? 34.0 : 38.0))
        let hdx = (p.x - headCenter.x) / hRx
        let hdy = (p.y - headCenter.y) / hRy
        if hdx * hdx + hdy * hdy <= 1.0 {
            return .head
        }

        // Torso + keyboard area hit check (wider plush belly hitbox when belly-up / stretching / side-sleeping!)
        let bCx: CGFloat = isDownDog ? (cx + 6.0) : cx
        let bCy: CGFloat = isDownDog ? 168.0 : ((isSleepCurl || isSleepSide || isSleepBellyUp) ? 202.0 : (isBellyUp ? 184.0 : 196.0))
        let bRx: CGFloat = isDownDog ? 76.0 : ((isSleepSide || isSleepBellyUp) ? 68.0 : (isBellyUp ? 68.0 : 58.0))
        let bRy: CGFloat = isDownDog ? 62.0 : ((isSleepCurl || isSleepSide || isSleepBellyUp) ? 42.0 : (isBellyUp ? 60.0 : 56.0))
        let bdx = (p.x - bCx) / bRx
        let bdy = (p.y - bCy) / bRy
        if bdx * bdx + bdy * bdy <= 1.0 {
            return .body
        }

        // Mini keyboard & mouse / Magic Trackpad area (allows dragging by grabbing desk devices too)
        let usesTrackpad = CatSettings.shared.effectiveUsesTrackpad
        let kbRect = CGRect(x: usesTrackpad ? 48 : 58, y: 232, width: usesTrackpad ? 246 : 236, height: 68)
        if kbRect.contains(p) {
            return .body
        }

        return .none
    }

    /// Hit test in active canvas coordinates (360x320 solo, (368+spacing)x320 duo) distinguishing Left vs Right Buddy.
    static func hitTestDuo(
        point p: CGPoint,
        leftPhysics: CatPhysics,
        rightPhysics: CatPhysics,
        showPermissionPill: Bool
    ) -> (zone: CatHitZone, isPartner: Bool) {
        let settings = CatSettings.shared
        let isDuo = settings.duoMode
        let spacing = settings.duoSpacing.points
        let stage = ChristmasStageController.shared
        if stage.giftPhase != .hidden {
            let stageRect = CGRect(origin: .zero, size: isDuo ? CatPhysics.duoCanvasSize : CatPhysics.soloCanvasSize)
            if stage.hitTestInteractiveGiftOrKeepsake(at: p, stageRect: stageRect, isDuo: isDuo) {
                return (.christmasGift, false)
            }
        }
        if stage.hitTestMiniChristmasTree(at: p, isDuo: isDuo, duoSpacing: spacing) {
            return (.christmasTree, false)
        }
        if stage.hitTestHotCocoaMug(at: p, isDuo: isDuo, duoSpacing: spacing) {
            return (.christmasMug, false)
        }

        if showPermissionPill && permissionPillRect.insetBy(dx: -4, dy: -4).contains(p) {
            return (.permissionPill, false)
        }

        guard isDuo else {
            return (hitTest(point: p, physics: leftPhysics, showPermissionPill: false), false)
        }

        let leftDuoX: CGFloat = 4.0
        let rightDuoX: CGFloat = 4.0 + spacing
        let kbDuoOffsetX: CGFloat = 4.0 + spacing * 0.5

        let leftPt = CGPoint(x: p.x - leftDuoX, y: p.y)
        let rightPt = CGPoint(x: p.x - rightDuoX, y: p.y)

        let lcx = CatPhysics.seatAnchor.x + leftPhysics.bodyShiftX.value
        let rcx = CatPhysics.seatAnchor.x + rightPhysics.bodyShiftX.value

        func duoHitBounds(
            physics: CatPhysics,
            coat: CatCoatTheme,
            cx: CGFloat,
            outwardSign: CGFloat
        ) -> (head: CGPoint, headRx: CGFloat, headRy: CGFloat, body: CGPoint, bodyRx: CGFloat, bodyRy: CGFloat) {
            if physics.downwardDogBlend > 0.35 {
                return (
                    CGPoint(x: cx + outwardSign * 66.0, y: 196.0), 34.0, 28.0,
                    CGPoint(x: cx + outwardSign * 4.0, y: 170.0), 64.0, 58.0
                )
            }
            if physics.bellyUpBlend > 0.35 {
                return (
                    CGPoint(x: cx - 1.5, y: 118.5), 48.0, 34.0,
                    CGPoint(x: cx, y: 184.0), 68.0, 60.0
                )
            }
            if physics.lieIntensity.value > 0.60 {
                switch physics.sleepStyle {
                case .bellyUpSprawl:
                    return (
                        CGPoint(x: cx + outwardSign * 34.0, y: 162.0), 38.0, 32.0,
                        CGPoint(x: cx + outwardSign * 4.0, y: 199.0), 62.0, 40.0
                    )
                case .sideSleeper:
                    return (
                        CGPoint(x: cx + outwardSign * 56.0, y: 196.0), 35.0, 29.0,
                        CGPoint(x: cx + outwardSign * 6.0, y: 202.0), 60.0, 38.0
                    )
                case .curledBall:
                    return (
                        CGPoint(x: cx + outwardSign * 22.0, y: 208.5), 32.0, 26.0,
                        CGPoint(x: cx + outwardSign * 4.0, y: 204.0), 60.0, 42.0
                    )
                case .loaf, .pawOverFace:
                    break
                }
            }
            return (
                headHitCenter(for: physics, coat: coat), 44.0, 38.0,
                CGPoint(x: cx, y: 196.0), max(58.0, coat.duoBodyHalfWidth), 56.0
            )
        }

        let lb = duoHitBounds(physics: leftPhysics, coat: settings.coatTheme, cx: lcx, outwardSign: -1.0)
        let rb = duoHitBounds(physics: rightPhysics, coat: settings.partnerCoatTheme, cx: rcx, outwardSign: 1.0)

        let lhd = pow((leftPt.x - lb.head.x) / lb.headRx, 2) + pow((leftPt.y - lb.head.y) / lb.headRy, 2)
        let rhd = pow((rightPt.x - rb.head.x) / rb.headRx, 2) + pow((rightPt.y - rb.head.y) / rb.headRy, 2)
        if lhd <= 1.0 || rhd <= 1.0 {
            return (.head, rhd < lhd)
        }

        let lbd = pow((leftPt.x - lb.body.x) / lb.bodyRx, 2) + pow((leftPt.y - lb.body.y) / lb.bodyRy, 2)
        let rbd = pow((rightPt.x - rb.body.x) / rb.bodyRx, 2) + pow((rightPt.y - rb.body.y) / rb.bodyRy, 2)
        if lbd <= 1.0 || rbd <= 1.0 {
            return (.body, rbd < lbd)
        }

        // Shared keyboard & mouse / Magic Trackpad area (centered at +kbDuoOffsetX in duo canvas)
        let usesTrackpad = settings.effectiveUsesTrackpad
        let kbRect = CGRect(x: (usesTrackpad ? 48.0 : 58.0) + kbDuoOffsetX, y: 232.0, width: usesTrackpad ? 246.0 : 236.0, height: 68.0)
        if kbRect.contains(p) {
            return (.body, false)
        }

        return (.none, false)
    }

    /// Draws ONLY pointer device (mini mouse or 2.5D Magic Trackpad) + angled 65% mechanical keyboard
    /// in active logical canvas coordinates (`360x320` solo, `(368+spacing)x320` duo), handling `flipped` mirror and `kbOffsetX` identically to `draw`.
    static func drawDeskLayer(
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
        let usesTrackpad = settings.effectiveUsesTrackpad
        if usesTrackpad {
            drawTrackpad(in: ctx, physics: physics, theme: settings.keyboardTheme, eyeTheme: settings.eyeTheme)
        } else {
            drawMouse(in: ctx, physics: physics, theme: settings.keyboardTheme)
        }
        drawKeyboard(
            in: ctx,
            physics: physics,
            theme: settings.keyboardTheme,
            eyeTheme: settings.eyeTheme,
            showLegends: settings.showKeyLegends,
            flipped: flipped,
            marquee: physics.isMarqueeAnimating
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

    /// Draws ONE buddy (`drawBuddy`) at `xOffset` (`0` solo; `4.0` left, `4.0 + spacing` right in duo)
    /// in active logical canvas coordinates, respecting `flipped` mirror identically to `draw`.
    static func drawBuddyLayer(
        in ctx: CGContext,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        xOffset: CGFloat,
        canvasWidth: CGFloat,
        flipped: Bool,
        skipOverriddenPaws: Bool
    ) {
        ctx.saveGState()
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)

        if flipped {
            ctx.translateBy(x: canvasWidth, y: 0)
            ctx.scaleBy(x: -1, y: 1)
        }
        if xOffset != 0 {
            ctx.translateBy(x: xOffset, y: 0)
        }
        drawBuddy(
            in: ctx,
            physics: physics,
            coat: coat,
            eyeTheme: eyeTheme,
            isFlipped: flipped,
            skipOverriddenPaws: skipOverriddenPaws
        )
        ctx.restoreGState()
    }

    /// Draws ONLY foreground overlay elements: overridden Duo paws, `duoSparks`, `floatingKeycaps`,
    /// `drawEditOverlay` (when `isEditMode`), and `drawPermissionPill` (when `showPermissionPill`).
    static func drawOverlayLayer(
        in ctx: CGContext,
        leftPhysics: CatPhysics,
        rightPhysics: CatPhysics?,
        duoSparks: [DuoSpark],
        showPermissionPill: Bool,
        permissionPillText: String = L10n.permissionPillNeedsPermission
    ) {
        ctx.saveGState()
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)

        let settings = CatSettings.shared
        let isDuo = settings.duoMode && rightPhysics != nil
        let spacing = settings.duoSpacing.points
        let leftDuoX: CGFloat = 4.0
        let rightDuoX: CGFloat = 4.0 + spacing
        let kbDuoOffsetX: CGFloat = 4.0 + spacing * 0.5
        let canvasSize = isDuo ? CatPhysics.duoCanvasSize : CatPhysics.soloCanvasSize
        let flipped = settings.flipHorizontal
        let kbOffsetX: CGFloat = isDuo ? kbDuoOffsetX : 0.0

        let hasOverriddenPaws = isDuo && (
            leftPhysics.duoPawOverride.left != nil
            || leftPhysics.duoPawOverride.right != nil
            || (rightPhysics?.duoPawOverride.left != nil)
            || (rightPhysics?.duoPawOverride.right != nil)
        )
        let hasMirroredOverlay = hasOverriddenPaws || !duoSparks.isEmpty || !leftPhysics.floatingKeycaps.isEmpty

        if hasMirroredOverlay {
            ctx.saveGState()
            if flipped {
                ctx.translateBy(x: canvasSize.width, y: 0)
                ctx.scaleBy(x: -1, y: 1)
            }

            if isDuo, let rightPhysics {
                if leftPhysics.duoPawOverride.left != nil || leftPhysics.duoPawOverride.right != nil {
                    ctx.saveGState()
                    ctx.translateBy(x: leftDuoX, y: 0)
                    drawOverriddenDuoPaws(in: ctx, physics: leftPhysics, coat: settings.coatTheme)
                    ctx.restoreGState()
                }
                if rightPhysics.duoPawOverride.left != nil || rightPhysics.duoPawOverride.right != nil {
                    ctx.saveGState()
                    ctx.translateBy(x: rightDuoX, y: 0)
                    drawOverriddenDuoPaws(in: ctx, physics: rightPhysics, coat: settings.partnerCoatTheme)
                    ctx.restoreGState()
                }
            }

            if !duoSparks.isEmpty {
                drawDuoSparks(in: ctx, sparks: duoSparks)
            }

            if !leftPhysics.floatingKeycaps.isEmpty {
                ctx.saveGState()
                if kbOffsetX != 0 { ctx.translateBy(x: kbOffsetX, y: 0) }
                drawFloatingKeycaps(in: ctx, physics: leftPhysics)
                ctx.restoreGState()
            }

            ctx.restoreGState()
        }

        if settings.effectiveChristmasActive || ChristmasStageController.shared.hasActiveGiftOrEffects {
            ChristmasStageRenderer.drawForegroundOverlay(
                in: ctx,
                controller: ChristmasStageController.shared,
                isDuo: isDuo,
                canvasSize: canvasSize,
                flipped: flipped
            )
        }

        if settings.isEditMode {
            drawEditOverlay(in: ctx, scale: settings.scale)
        }

        if showPermissionPill {
            drawPermissionPill(in: ctx, text: permissionPillText)
        }

        ctx.restoreGState()
    }

    /// Main 60fps draw routine in flipped active logical coordinate space (360x320 solo, (368+spacing)x320 duo).
    static func draw(
        in ctx: CGContext,
        physics: CatPhysics,
        showPermissionPill: Bool,
        permissionPillText: String = L10n.permissionPillNeedsPermission,
        partnerPhysics: CatPhysics? = nil,
        duoSparks: [DuoSpark] = []
    ) {
        let settings = CatSettings.shared
        let isDuo = settings.duoMode && partnerPhysics != nil
        let spacing = settings.duoSpacing.points
        let leftDuoX: CGFloat = 4.0
        let rightDuoX: CGFloat = 4.0 + spacing
        let kbDuoOffsetX: CGFloat = 4.0 + spacing * 0.5
        let kbOffsetX: CGFloat = isDuo ? kbDuoOffsetX : 0.0
        _ = kbOffsetX
        let canvasWidth = isDuo ? CatPhysics.duoCanvasSize.width : CatPhysics.soloCanvasSize.width
        let flipped = settings.flipHorizontal

        drawDeskLayer(in: ctx, physics: physics, isDuo: isDuo, flipped: flipped)

        if isDuo, let rightPhysics = partnerPhysics {
            drawBuddyLayer(
                in: ctx,
                physics: physics,
                coat: settings.coatTheme,
                eyeTheme: settings.eyeTheme,
                xOffset: leftDuoX,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: true
            )
            drawBuddyLayer(
                in: ctx,
                physics: rightPhysics,
                coat: settings.partnerCoatTheme,
                eyeTheme: settings.partnerEyeTheme,
                xOffset: rightDuoX,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: true
            )
        } else {
            drawBuddyLayer(
                in: ctx,
                physics: physics,
                coat: settings.coatTheme,
                eyeTheme: settings.eyeTheme,
                xOffset: 0.0,
                canvasWidth: canvasWidth,
                flipped: flipped,
                skipOverriddenPaws: false
            )
        }

        drawOverlayLayer(
            in: ctx,
            leftPhysics: physics,
            rightPhysics: isDuo ? partnerPhysics : nil,
            duoSparks: isDuo ? duoSparks : [],
            showPermissionPill: showPermissionPill,
            permissionPillText: permissionPillText
        )
    }

    private enum FrontPawDrawFilter {
        case all
        case skipOverridden
        case overriddenOnly
    }

    private static func drawBuddy(
        in ctx: CGContext,
        physics: CatPhysics,
        coat: CatCoatTheme,
        eyeTheme: EyeColorTheme,
        isFlipped: Bool,
        skipOverriddenPaws: Bool = false
    ) {
        let breath = physics.breathingOffset
        let scruff = max(0, min(1, physics.scruffDrag.value))
        let lie = max(0, min(1, physics.lieIntensity.value))
        let dizzy = max(0, min(1, physics.dizzyIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        // Dizzy has 2 stages: [0.12..0.50] upright stars + spiral eyes + wobble; [0.50..1.0] smooth sideways collapse onto keyboard!
        let dizzyFallRaw = max(0, min(1, (dizzy - 0.50) / 0.50))
        let dizzyFall = dizzyFallRaw * dizzyFallRaw * (3.0 - 2.0 * dizzyFallRaw)
        let preWobble = max(0, min(1, (dizzy - 0.12) / 0.38)) * (1.0 - dizzyFall)

        let seatX = CatPhysics.seatAnchor.x + physics.bodyShiftX.value
        let seatY = CatPhysics.seatAnchor.y - scruff * 22.0 + lieS * 10.0

        // Front-facing dangling "Long Cat" scruff-drag pose!
        if scruff > 0.15 {
            drawScruffDragBuddy(
                in: ctx,
                seatX: seatX,
                physics: physics,
                coat: coat,
                eyeTheme: eyeTheme,
                scruff: scruff,
                isFlipped: isFlipped
            )
            if !physics.sparkles.isEmpty {
                drawSparkles(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            if !physics.musicNotes.isEmpty {
                drawMusicNotes(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            return
        }

        // Photo-accurate Wake-Up Downward-Dog Stretch (exclusive to waking from deep sleep)!
        let downDogBlend = max(0, min(1, physics.downwardDogBlend))
        if downDogBlend >= 0.24 {
            drawDownwardDogStretchBuddy(
                in: ctx,
                seatX: seatX,
                physics: physics,
                coat: coat,
                eyeTheme: eyeTheme,
                blend: downDogBlend,
                isFlipped: isFlipped
            )
            if !physics.sparkles.isEmpty {
                drawSparkles(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            if !physics.musicNotes.isEmpty {
                drawMusicNotes(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            return
        }

        // Randomly rotating deep-sleep posture variants (.curledBall, .bellyUpSprawl, .sideSleeper)
        let activeSleepStyle = physics.sleepStyle
        let sleepAltBlend: CGFloat = (dizzy < 0.08 && !physics.isSoloPlaying && activeSleepStyle != .loaf && activeSleepStyle != .pawOverFace)
            ? max(0, min(1, (lieS - 0.48) / 0.38))
            : 0
        if sleepAltBlend >= 0.26 {
            switch activeSleepStyle {
            case .bellyUpSprawl:
                drawBellyUpSprawlSleepBuddy(
                    in: ctx,
                    seatX: seatX,
                    seatY: seatY,
                    physics: physics,
                    coat: coat,
                    eyeTheme: eyeTheme,
                    blend: sleepAltBlend,
                    isFlipped: isFlipped
                )
            case .curledBall:
                drawCurledBallSleepBuddy(
                    in: ctx,
                    seatX: seatX,
                    seatY: seatY,
                    physics: physics,
                    coat: coat,
                    eyeTheme: eyeTheme,
                    blend: sleepAltBlend,
                    isFlipped: isFlipped
                )
            case .sideSleeper:
                drawSideSleeperBuddy(
                    in: ctx,
                    seatX: seatX,
                    seatY: seatY,
                    physics: physics,
                    coat: coat,
                    eyeTheme: eyeTheme,
                    blend: sleepAltBlend,
                    isFlipped: isFlipped
                )
            case .loaf, .pawOverFace:
                break
            }
            if !physics.sparkles.isEmpty {
                drawSparkles(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            if !physics.musicNotes.isEmpty {
                drawMusicNotes(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            return
        }

        // Milkee signature Belly-Up Cute pose (.bellyUpCute) with smooth squash/roll transition during bellyUpBlend < 0.25!
        let bellyBlend = max(0, min(1, physics.bellyUpBlend))
        if bellyBlend >= 0.25 {
            drawBellyUpBuddy(
                in: ctx,
                seatX: seatX,
                physics: physics,
                coat: coat,
                eyeTheme: eyeTheme,
                blend: bellyBlend,
                isFlipped: isFlipped,
                isSleepingSprawl: false
            )
            if !physics.sparkles.isEmpty {
                drawSparkles(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            if !physics.musicNotes.isEmpty {
                drawMusicNotes(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
            }
            return
        }

        let isRollingIntoBelly = bellyBlend > 0.01
        let isTransitioningPose = !isRollingIntoBelly && (downDogBlend > 0.01 || sleepAltBlend > 0.01)
        if isRollingIntoBelly {
            let rollT = bellyBlend / 0.25
            let rollSmooth = rollT * rollT * (3.0 - 2.0 * rollT)
            ctx.saveGState()
            ctx.setAlpha(max(0, 1.0 - rollSmooth * 0.92))
            ctx.translateBy(x: seatX, y: seatY - 24.0)
            ctx.rotate(by: rollSmooth * 0.14)
            ctx.scaleBy(x: 1.0 + rollSmooth * 0.10, y: 1.0 - rollSmooth * 0.14)
            ctx.translateBy(x: -seatX, y: -(seatY - 24.0))
        } else if isTransitioningPose {
            let transT = max(downDogBlend / 0.24, sleepAltBlend / 0.26)
            let transS = transT * transT * (3.0 - 2.0 * transT)
            ctx.saveGState()
            ctx.setAlpha(max(0, 1.0 - transS * 0.88))
        }

        // Rigid-body wobble (pre-dizzy) -> natural sideways collapse onto the keyboard (dizzy >= 0.5)
        let fallAngle: CGFloat = -dizzyFall * 1.46 + sin(physics.time * 9.5) * 0.16 * preWobble
        let fallShiftX: CGFloat = dizzyFall * 56.0
        let fallShiftY: CGFloat = dizzyFall * 20.0
        let baseHead = headPosition(physics, coat: coat)
        let sleepHeadDrop: CGFloat = (coat == .munchkinDobby)
            ? 52.0
            : (coat == .chinchillaYige ? 57.9 : 60.0)
        let localHeadCenter = CGPoint(x: baseHead.x - lieS * 4.0, y: baseHead.y + lieS * sleepHeadDrop)
        let drawBlackRim = (coat == .classicBlack)
        let tailInFront = (physics.tailTyping.value >= 0.5) || (lieS >= 0.45)

        ctx.saveGState()
        if dizzy > 0.01 {
            ctx.translateBy(x: seatX + fallShiftX, y: seatY + fallShiftY)
            ctx.rotate(by: fallAngle)
            ctx.translateBy(x: -seatX, y: -seatY)
        }

        // Pass 1: crisp outer white outline for Classic Black Cat so it pops cleanly on dark backgrounds with zero internal seams
        if drawBlackRim {
            drawTail(in: ctx, physics: physics, coat: coat, outlineOnly: true)
            drawEarsLayer(in: ctx, center: localHeadCenter, physics: physics, coat: coat, outlineOnly: true)
            drawUnifiedSilhouette(
                in: ctx,
                seatX: seatX,
                seatY: seatY,
                headCenter: localHeadCenter,
                breath: breath,
                physics: physics,
                coat: coat,
                outlineOnly: true
            )
        }

        if !tailInFront {
            drawTail(in: ctx, physics: physics, coat: coat)
        }

        // 4. 3D-Projected Ears (behind crown silhouette so Siamese seal-point ears emerge cleanly from cream skull!)
        drawEarsLayer(in: ctx, center: localHeadCenter, physics: physics, coat: coat)

        // 5. Unified C1-Continuous Head + Neck + Pear Torso Silhouette + Siamese 2.5D Face Mask
        drawUnifiedSilhouette(
            in: ctx,
            seatX: seatX,
            seatY: seatY,
            headCenter: localHeadCenter,
            breath: breath,
            physics: physics,
            coat: coat
        )

        // 5a. Christmas Mode Cozy Sleeping Nordic Blanket over curled lower torso (head, neckwear, paws & wrapped tail stay in front!)
        if CatSettings.shared.effectiveChristmasActive && CatSettings.shared.christmasInteractions && lieS > 0.55 {
            ChristmasStageRenderer.drawSleepingNordicBlanket(
                in: ctx,
                seatX: seatX,
                seatY: seatY,
                lieS: lieS,
                bodySquash: physics.bodySquash.value,
                bodyTilt: physics.bodyTilt.value,
                coat: coat,
                headCenter: localHeadCenter
            )
        }

        // 5b. Wearable Neck Accessories (scarves & collars hugging neck under chin & whiskers!)
        if physics.assignedAccessory != .none {
            drawNeckAccessory(
                in: ctx,
                seatX: seatX,
                seatY: seatY,
                headCenter: localHeadCenter,
                breath: breath,
                physics: physics,
                coat: coat,
                isFlipped: isFlipped
            )
        }

        // 6. Hind Foot (3rd simultaneous key easter egg!)
        if physics.hindFootActive.value > 0.03 {
            drawHindFoot(in: ctx, seatX: seatX, seatY: seatY, physics: physics, coat: coat)
        }

        // 7. 2.5D Turning Head Features: Luminous Eyes & Whiskers
        drawHeadFeatures(in: ctx, center: localHeadCenter, physics: physics, eyeTheme: eyeTheme, coat: coat)

        // 7a. Wearable 2.5D Hats (tangerine, frog beanie, pom beanie, crown, straw hat!)
        if physics.assignedHat != .none {
            drawHat(in: ctx, center: localHeadCenter, physics: physics, coat: coat)
        }

        // 7b. 2.5D Cushioned Music Headphones (when system audio is playing!)
        if physics.musicHeadphoneIntensity.value > 0.02 {
            drawHeadphones(in: ctx, center: localHeadCenter, physics: physics, eyeTheme: eyeTheme, coat: coat)
        }

        // 7c. Cute pastel cat-food bowl/pouch peeking beside keyboard (behind scooping paw during .snackMunch!)
        if physics.isSoloPlaying && physics.soloPlayKind == .snackMunch {
            drawSnackMunchBowl(in: ctx, physics: physics)
        }

        // 8. Front Arms / Paws (over torso & keyboard/mouse with crisp separation outlines / Siamese chocolate socks!)
        drawFrontPaws(
            in: ctx,
            seatX: seatX,
            seatY: seatY,
            breath: breath,
            physics: physics,
            coat: coat,
            pawFilter: skipOverriddenPaws ? .skipOverridden : .all
        )

        // 8a-loaf. Sleeping Pose #1 (.loaf — 揣手趴睡 / 农民揣): plump inward-folded tucked front wrists beneath chin/chest!
        if activeSleepStyle == .loaf && lieS > 0.54 && dizzy < 0.08 && !physics.isSoloPlaying {
            drawLoafTuckedChest(
                in: ctx,
                seatX: seatX,
                seatY: seatY,
                headCenter: localHeadCenter,
                lieS: lieS,
                physics: physics,
                coat: coat
            )
        }

        // 8a. Lightweight longhair upper collar fringe draping naturally over top arm roots (Chinchilla Yige only; Tagore's seal forearms emerge cleanly below his chest plume!)
        if coat == .chinchillaYige && lieS < 0.35 && physics.assignedAccessory == .none {
            drawLonghairChestMane(
                in: ctx,
                seatX: seatX,
                seatY: seatY,
                headCenter: localHeadCenter,
                physics: physics,
                coat: coat,
                upperFringeOnly: true
            )
        }

        // 8b. Sleeping Pose #2 (.pawOverFace — 小爪捂脸睡): curved front paw draped gently across eyes/nose!
        if activeSleepStyle == .pawOverFace && lieS > 0.52 && dizzy < 0.08 && !physics.isSoloPlaying {
            let facePawBlend = max(0, min(1, (lieS - 0.52) / 0.34))
            drawFaceHugSleepingPaw(
                in: ctx,
                seatX: seatX,
                seatY: seatY,
                headCenter: localHeadCenter,
                coat: coat,
                blend: facePawBlend,
                mirrorOutward: physics.duoRole == .left
            )
        }

        if tailInFront {
            drawTail(in: ctx, physics: physics, coat: coat)
        }

        ctx.restoreGState()

        if isRollingIntoBelly {
            ctx.restoreGState()
            drawBellyUpBuddy(
                in: ctx,
                seatX: seatX,
                physics: physics,
                coat: coat,
                eyeTheme: eyeTheme,
                blend: bellyBlend,
                isFlipped: isFlipped,
                isSleepingSprawl: false
            )
        } else if isTransitioningPose {
            ctx.restoreGState()
            if downDogBlend > 0.01 {
                drawDownwardDogStretchBuddy(
                    in: ctx,
                    seatX: seatX,
                    physics: physics,
                    coat: coat,
                    eyeTheme: eyeTheme,
                    blend: downDogBlend,
                    isFlipped: isFlipped
                )
            } else if sleepAltBlend > 0.01 {
                switch activeSleepStyle {
                case .bellyUpSprawl:
                    drawBellyUpSprawlSleepBuddy(
                        in: ctx,
                        seatX: seatX,
                        seatY: seatY,
                        physics: physics,
                        coat: coat,
                        eyeTheme: eyeTheme,
                        blend: sleepAltBlend,
                        isFlipped: isFlipped
                    )
                case .curledBall:
                    drawCurledBallSleepBuddy(
                        in: ctx,
                        seatX: seatX,
                        seatY: seatY,
                        physics: physics,
                        coat: coat,
                        eyeTheme: eyeTheme,
                        blend: sleepAltBlend,
                        isFlipped: isFlipped
                    )
                case .sideSleeper:
                    drawSideSleeperBuddy(
                        in: ctx,
                        seatX: seatX,
                        seatY: seatY,
                        physics: physics,
                        coat: coat,
                        eyeTheme: eyeTheme,
                        blend: sleepAltBlend,
                        isFlipped: isFlipped
                    )
                case .loaf, .pawOverFace:
                    break
                }
            }
        }

        // Upright orbiting golden dizzy stars floating right above the head (appear FIRST before falling!)
        if dizzy > 0.10 {
            let relX = localHeadCenter.x - seatX
            let relY = localHeadCenter.y - seatY
            let worldHeadX = seatX + fallShiftX + relX * cos(fallAngle) - relY * sin(fallAngle)
            let worldHeadY = seatY + fallShiftY + relX * sin(fallAngle) + relY * cos(fallAngle)
            let dAlpha = min(1.0, (dizzy - 0.10) / 0.22)
            let starLift: CGFloat = 42.0 + dizzyFall * 10.0
            ctx.saveGState()
            ctx.translateBy(x: worldHeadX, y: worldHeadY - starLift)
            for i in 0..<3 {
                let ang = physics.dizzyPhase * 0.85 + CGFloat(i) * (.pi * 2.0 / 3.0)
                let sx = cos(ang) * 26.0
                let sy = sin(ang) * 6.5
                let r: CGFloat = 4.4 * (0.75 + 0.25 * sin(ang))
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

        // 8b. Solo Play Pure-Vector Props (Yarn Ball, Butterfly & Milkee Kibble Handful + Crumbs, drawn cleanly above keyboard & buddy)
        if physics.isSoloPlaying {
            drawSoloPlayProps(in: ctx, physics: physics, coat: coat, headCenter: localHeadCenter)
        }

        // 9. Subtle Petting Sparkles / Sleep Z & Floating Music Notes (in buddy-local space)
        if !physics.sparkles.isEmpty {
            drawSparkles(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
        }
        if !physics.musicNotes.isEmpty {
            drawMusicNotes(in: ctx, physics: physics, eyeTheme: eyeTheme, isFlipped: isFlipped)
        }
    }

    /// Overlay pass drawing ONLY active `duoPawOverride` front paw(s) on top of both buddies' bodies/heads.
    private static func drawOverriddenDuoPaws(
        in ctx: CGContext,
        physics: CatPhysics,
        coat: CatCoatTheme
    ) {
        guard physics.duoPawOverride.left != nil || physics.duoPawOverride.right != nil else { return }
        let scruff = max(0, min(1, physics.scruffDrag.value))
        guard scruff <= 0.15, physics.bellyUpBlend <= 0.25, physics.downwardDogBlend <= 0.24 else { return }

        let breath = physics.breathingOffset
        let lie = max(0, min(1, physics.lieIntensity.value))
        let dizzy = max(0, min(1, physics.dizzyIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        let dizzyFallRaw = max(0, min(1, (dizzy - 0.50) / 0.50))
        let dizzyFall = dizzyFallRaw * dizzyFallRaw * (3.0 - 2.0 * dizzyFallRaw)
        let preWobble = max(0, min(1, (dizzy - 0.12) / 0.38)) * (1.0 - dizzyFall)

        let seatX = CatPhysics.seatAnchor.x + physics.bodyShiftX.value
        let seatY = CatPhysics.seatAnchor.y - scruff * 22.0 + lieS * 10.0

        ctx.saveGState()
        if dizzy > 0.01 {
            let fallAngle: CGFloat = -dizzyFall * 1.46 + sin(physics.time * 9.5) * 0.16 * preWobble
            let fallShiftX: CGFloat = dizzyFall * 56.0
            let fallShiftY: CGFloat = dizzyFall * 20.0
            ctx.translateBy(x: seatX + fallShiftX, y: seatY + fallShiftY)
            ctx.rotate(by: fallAngle)
            ctx.translateBy(x: -seatX, y: -seatY)
        }
        drawFrontPaws(
            in: ctx,
            seatX: seatX,
            seatY: seatY,
            breath: breath,
            physics: physics,
            coat: coat,
            pawFilter: .overriddenOnly
        )
        ctx.restoreGState()
    }

    // MARK: - 2.5D Music Headphones & Floating Notes

    private static func drawHeadphones(
        in ctx: CGContext,
        center: CGPoint,
        physics: CatPhysics,
        eyeTheme: EyeColorTheme,
        coat: CatCoatTheme
    ) {
        let intensity = max(0, min(1, physics.musicHeadphoneIntensity.value))
        guard intensity > 0.02 else { return }

        let yawRad = physics.headYaw.value * 0.50
        let pitchRad = physics.headPitch.value * 0.36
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

        let spreadX: CGFloat = isDevon ? 41.2 : (isDatou ? 51.6 : (isExotic ? 45.6 : (isYige ? 49.2 : (isChubby ? 48.0 : (isTagore ? 47.6 : (isWuhua ? 45.2 : (isDobby ? 44.6 : (isGougou ? 44.4 : (isNaonao ? 38.2 : (isSlim ? 39.2 : 43.0))))))))))
        let crownY: CGFloat = isDevon ? -31.8 : (isDatou ? -37.2 : (isExotic ? -33.8 : (isYige ? -34.2 : (isDobby ? -34.8 : (isTagore || isGougou ? -35.6 : (isChubby ? -36.5 : (isWuhua ? -36.0 : (isNaonao ? -33.8 : -35.5))))))))
        let dropY = (1.0 - intensity) * -14.0
        let pulse = 0.55 + 0.45 * (0.5 + 0.5 * sin(physics.musicBeatPhase * 2.0))
        let accent = eyePrimaryRGBA(eyeTheme)
        let glow = eyeGlowRGBA(eyeTheme)

        ctx.saveGState()
        ctx.setAlpha(intensity)
        ctx.translateBy(x: center.x, y: center.y + dropY)
        ctx.rotate(by: physics.headTilt.value)

        let cupY: CGFloat = isDevon ? -3.2 : -2.0
        let leftCup = projectHead3D(x: -spreadX, y: cupY, z: 4.0, yawRad: yawRad, pitchRad: pitchRad)
        let rightCup = projectHead3D(x: spreadX, y: cupY, z: 4.0, yawRad: yawRad, pitchRad: pitchRad)
        var crownTopPt: CGPoint?
        var leftCtrlPt: CGPoint?
        var rightCtrlPt: CGPoint?

        // Omit top headband arc when wearing a hat so hats never collide with headphones!
        if physics.assignedHat == .none {
            let crownTop = projectHead3D(x: 0, y: crownY, z: 6.0, yawRad: yawRad, pitchRad: pitchRad).pt
            let leftCtrl = projectHead3D(x: -spreadX * 0.88, y: crownY * 0.92, z: 5.0, yawRad: yawRad, pitchRad: pitchRad).pt
            let rightCtrl = projectHead3D(x: spreadX * 0.88, y: crownY * 0.92, z: 5.0, yawRad: yawRad, pitchRad: pitchRad).pt
            crownTopPt = crownTop
            leftCtrlPt = leftCtrl
            rightCtrlPt = rightCtrl

            // Sleek arched headband over the crown
            let band = CGMutablePath()
            band.move(to: leftCup.pt)
            band.addQuadCurve(to: crownTop, control: leftCtrl)
            band.addQuadCurve(to: rightCup.pt, control: rightCtrl)

            RGBA.hex(0x1D1F24, 0.96).setStroke(in: ctx)
            ctx.setLineWidth(5.4)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.addPath(band)
            ctx.strokePath()

            // Soft cushioned top highlight along the headband
            RGBA.hex(0x4E535E, 0.72).setStroke(in: ctx)
            ctx.setLineWidth(1.8)
            ctx.addPath(band)
            ctx.strokePath()
        }

        // 2.5D cushioned earcups (draw farther earcup first if turning)
        func drawCup(_ proj: (pt: CGPoint, z: CGFloat), sign: CGFloat) {
            let depthScale = max(0.76, min(1.08, 0.92 + proj.z * 0.008))
            let cupW: CGFloat = 10.5 * depthScale
            let cupH: CGFloat = 21.0 * depthScale
            ctx.saveGState()
            ctx.translateBy(x: proj.pt.x, y: proj.pt.y)
            ctx.rotate(by: -sign * 0.08)

            // Inner plush ear cushion hugging the head
            let padRect = CGRect(x: -cupW * 0.55 - sign * 2.2, y: -cupH * 0.46, width: cupW * 0.85, height: cupH * 0.92)
            let padPath = CGPath(roundedRect: padRect, cornerWidth: cupW * 0.36, cornerHeight: cupW * 0.36, transform: nil)
            RGBA.hex(0x32363E, 0.96).setFill(in: ctx)
            ctx.addPath(padPath)
            ctx.fillPath()

            // Outer sleek matte shell
            let shellRect = CGRect(x: -cupW * 0.5 + sign * 1.4, y: -cupH * 0.5, width: cupW, height: cupH)
            let shellPath = CGPath(roundedRect: shellRect, cornerWidth: cupW * 0.46, cornerHeight: cupW * 0.46, transform: nil)
            RGBA.hex(0x1B1D22, 0.98).setFill(in: ctx)
            ctx.addPath(shellPath)
            ctx.fillPath()

            RGBA.hex(0x555B68, 0.65).setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            ctx.addPath(shellPath)
            ctx.strokePath()

            // Subtle pulsing eye-theme LED ring + soft radial glow
            let ringRect = shellRect.insetBy(dx: 2.3, dy: 4.0)
            let ringPath = CGPath(roundedRect: ringRect, cornerWidth: ringRect.width * 0.45, cornerHeight: ringRect.width * 0.45, transform: nil)
            accent.withAlpha(0.55 + 0.42 * pulse).setStroke(in: ctx)
            ctx.setLineWidth(1.55)
            ctx.addPath(ringPath)
            ctx.strokePath()

            drawRadialGlow(
                in: ctx,
                center: CGPoint(x: shellRect.midX, y: shellRect.midY),
                radius: 10.5 + 3.0 * pulse,
                color: glow.withAlpha(0.24 * pulse)
            )
            ctx.restoreGState()
        }

        if leftCup.z < rightCup.z {
            drawCup(leftCup, sign: -1)
            drawCup(rightCup, sign: 1)
        } else {
            drawCup(rightCup, sign: 1)
            drawCup(leftCup, sign: -1)
        }

        if CatSettings.shared.effectiveChristmasActive {
            ChristmasStageRenderer.drawFestiveEarmuffAccents(
                in: ctx,
                leftCup: leftCup,
                rightCup: rightCup,
                crownTop: crownTopPt,
                leftCtrl: leftCtrlPt,
                rightCtrl: rightCtrlPt,
                hasHat: physics.assignedHat != .none
            )
        }

        ctx.restoreGState()
    }

    private static func drawMusicNotes(
        in ctx: CGContext,
        physics: CatPhysics,
        eyeTheme: EyeColorTheme,
        isFlipped: Bool
    ) {
        let primary = eyePrimaryRGBA(eyeTheme)
        let christmasActive = CatSettings.shared.effectiveChristmasActive
        for note in physics.musicNotes {
            let p = max(0, min(1, note.age / max(0.001, note.lifetime)))
            let fadeIn = min(1.0, p / 0.16)
            let fadeOut = p > 0.66 ? max(0, 1.0 - (p - 0.66) / 0.34) : 1.0
            let alpha = fadeIn * fadeOut * 0.94
            guard alpha > 0.01 else { continue }

            let noteScale: CGFloat = 0.78 + 0.28 * min(1.0, p / 0.25)
            let sway = sin(p * .pi * 2.6 + (note.isDoubleNote ? 1.2 : 0.0)) * 0.16
            let noteSeed = Int(abs(note.velocity.x * 137.0 + note.velocity.y * 53.0))

            ctx.saveGState()
            ctx.setAlpha(alpha)
            ctx.translateBy(x: note.position.x, y: note.position.y)
            ctx.rotate(by: sway)
            ctx.scaleBy(x: isFlipped ? -noteScale : noteScale, y: noteScale)

            let outlineRGBA = RGBA(0.08, 0.09, 0.11, 0.58)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)

            if christmasActive && (noteSeed % 3 == 0) {
                // Festive alternating warm-gold / ice-white 6-arm mini snowflake on every 3rd music note!
                let isWarmGold = ((noteSeed / 3) % 2 == 0)
                let flakeColor = isWarmGold ? RGBA.hex(0xF5D06B, 0.98) : RGBA.hex(0xEDF7FF, 0.98)
                let flakeOutline = isWarmGold ? RGBA.hex(0x5E3E0B, 0.56) : RGBA.hex(0x1C3448, 0.52)
                let armR: CGFloat = 5.4

                let flake = CGMutablePath()
                for arm in 0..<6 {
                    let ang = CGFloat(arm) * (.pi / 3.0)
                    let ca = cos(ang)
                    let sa = sin(ang)
                    flake.move(to: .zero)
                    flake.addLine(to: CGPoint(x: ca * armR, y: sa * armR))

                    let branchBaseX = ca * (armR * 0.58)
                    let branchBaseY = sa * (armR * 0.58)
                    let branchLen: CGFloat = 2.0
                    for bSign: CGFloat in [-1, 1] {
                        let bAng = ang + bSign * 0.62
                        flake.move(to: CGPoint(x: branchBaseX, y: branchBaseY))
                        flake.addLine(to: CGPoint(x: branchBaseX + cos(bAng) * branchLen, y: branchBaseY + sin(bAng) * branchLen))
                    }
                }

                flakeOutline.setStroke(in: ctx)
                ctx.setLineWidth(2.4)
                ctx.addPath(flake)
                ctx.strokePath()

                flakeColor.setStroke(in: ctx)
                ctx.setLineWidth(1.25)
                ctx.addPath(flake)
                ctx.strokePath()

                RGBA.white.withAlpha(0.95).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -1.1, y: -1.1, width: 2.2, height: 2.2))

                ctx.restoreGState()
                continue
            }

            if note.isDoubleNote {
                // Vector beamed eighth-note pair (♫)
                let stems = CGMutablePath()
                stems.move(to: CGPoint(x: -2.2, y: 2.8))
                stems.addLine(to: CGPoint(x: -2.2, y: -5.4))
                stems.addLine(to: CGPoint(x: 4.8, y: -6.8))
                stems.addLine(to: CGPoint(x: 4.8, y: 1.4))

                outlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(3.0)
                ctx.addPath(stems)
                ctx.strokePath()

                primary.setStroke(in: ctx)
                ctx.setLineWidth(1.65)
                ctx.addPath(stems)
                ctx.strokePath()

                for (hx, hy): (CGFloat, CGFloat) in [(-4.1, 3.2), (2.9, 1.8)] {
                    ctx.saveGState()
                    ctx.translateBy(x: hx, y: hy)
                    ctx.rotate(by: -0.35)
                    let headRect = CGRect(x: -2.7, y: -1.9, width: 5.4, height: 3.8)
                    outlineRGBA.setFill(in: ctx)
                    ctx.fillEllipse(in: headRect.insetBy(dx: -0.7, dy: -0.7))
                    primary.setFill(in: ctx)
                    ctx.fillEllipse(in: headRect)
                    ctx.restoreGState()
                }
            } else {
                // Vector single eighth note (♪)
                let stem = CGMutablePath()
                stem.move(to: CGPoint(x: 0.6, y: 3.0))
                stem.addLine(to: CGPoint(x: 0.6, y: -6.2))
                stem.addQuadCurve(to: CGPoint(x: 5.2, y: -1.6), control: CGPoint(x: 5.4, y: -5.2))

                outlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(3.0)
                ctx.addPath(stem)
                ctx.strokePath()

                primary.setStroke(in: ctx)
                ctx.setLineWidth(1.7)
                ctx.addPath(stem)
                ctx.strokePath()

                ctx.saveGState()
                ctx.translateBy(x: -1.4, y: 3.4)
                ctx.rotate(by: -0.35)
                let headRect = CGRect(x: -2.9, y: -2.0, width: 5.8, height: 4.0)
                outlineRGBA.setFill(in: ctx)
                ctx.fillEllipse(in: headRect.insetBy(dx: -0.7, dy: -0.7))
                primary.setFill(in: ctx)
                ctx.fillEllipse(in: headRect)
                ctx.restoreGState()
            }

            ctx.restoreGState()
        }
    }

    // MARK: - Front-Facing Long-Cat Scruff-Drag Pose

    private static func drawScruffDragBuddy(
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
            let scruffTailLine = (isExotic || isNaonao || isSlim || isDobby || isDatou || isGougou || isDevon) ? ctx.path : nil
            ctx.strokePath()
            if let scruffTailLine {
                ctx.saveGState()
                ctx.addPath(scruffTailLine.copy(strokingWithWidth: tailW, lineCap: .round, lineJoin: .round, miterLimit: 10))
                ctx.clip()
                if isExotic || isNaonao || isSlim || isDobby {
                    (isDobby ? RGBA.hex(0x756E66, 0.72) : RGBA.hex(0x1E1915, 0.88)).setStroke(in: ctx)
                    ctx.setLineWidth(isExotic ? 4.2 : 3.5)
                    ctx.setLineCap(.butt)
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
                        let nx = -dy / len * 9.0, ny = dx / len * 9.0
                        ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                        ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
                        ctx.strokePath()
                    }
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
                        let hw = tailW * 0.44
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
                let tipScale: CGFloat
                if isDatou {
                    tipFill = RGBA.hex(0x1B1714, 0.98); tipScale = 0.66
                } else if isGougou {
                    tipFill = RGBA.hex(0x2A2E36, 0.96); tipScale = 0.63
                } else if isDobby {
                    tipFill = RGBA.hex(0x635C55, 0.84); tipScale = 0.62
                } else if isDevon {
                    tipFill = RGBA.hex(0x4B382B, 0.94); tipScale = 0.62
                } else {
                    tipFill = RGBA.hex(0x1E1915, 0.94); tipScale = 0.62
                }
                tipFill.setFill(in: ctx)
                let capR = tailW * tipScale
                ctx.fillEllipse(in: CGRect(x: tailTip.x - capR, y: tailTip.y - capR, width: capR * 2, height: capR * 2))
                ctx.restoreGState()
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
        let eyeRGBA = eyePrimaryRGBA(eyeTheme)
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
                if let irisSprite = cachedIrisSprite(for: eyeTheme) {
                    ctx.saveGState()
                    ctx.addEllipse(in: eyeRect)
                    ctx.clip()
                    ctx.translateBy(x: -rx, y: ry)
                    ctx.scaleBy(x: 1.0, y: -1.0)
                    ctx.draw(irisSprite, in: CGRect(x: 0, y: 0, width: rx * 2.0, height: ry * 2.0))
                    ctx.restoreGState()
                } else {
                    eyeRGBA.setFill(in: ctx)
                    ctx.fillEllipse(in: eyeRect)
                }

                catBlackRGBA.setFill(in: ctx)
                if isYige {
                    // Slender vertical Persian emerald pupil so luminous ice-emerald iris shines!
                    ctx.fillEllipse(in: CGRect(x: -2.9, y: -6.4, width: 5.8, height: 12.8))
                } else {
                    let pupilR: CGFloat = isWuhua ? 7.6 : (isExotic ? 5.0 : (isNaonao ? 6.2 : 6.4))
                    ctx.fillEllipse(in: CGRect(x: -pupilR, y: -pupilR, width: pupilR * 2, height: pupilR * 2))
                }

                let glintScale: CGFloat = isExotic ? 0.74 : (isNaonao ? 0.92 : 1.0)
                ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.95)
                ctx.fillEllipse(in: CGRect(x: -4.2 * glintScale, y: -4.8 * glintScale, width: 3.8 * glintScale, height: 3.8 * glintScale))
                ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.68)
                ctx.fillEllipse(in: CGRect(x: 1.8 * glintScale, y: 1.8 * glintScale, width: 2.0 * glintScale, height: 2.0 * glintScale))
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

    private static func drawDuoSparks(in ctx: CGContext, sparks: [DuoSpark]) {
        for sp in sparks {
            let p = max(0, min(1, sp.age / max(0.001, sp.lifetime)))
            ctx.saveGState()
            ctx.translateBy(x: sp.position.x, y: sp.position.y)

            if sp.isHeart {
                let fadeIn = min(1.0, p / 0.18)
                let fadeOut = p > 0.62 ? max(0, 1.0 - (p - 0.62) / 0.38) : 1.0
                let alpha = fadeIn * fadeOut * 0.95
                let popScale: CGFloat = p < 0.20 ? (0.55 + 0.52 * (p / 0.20)) : (1.07 - 0.14 * p)
                let sway = sin(p * .pi * 2.2) * 0.14
                ctx.setAlpha(alpha)
                ctx.rotate(by: sway)
                ctx.scaleBy(x: popScale, y: popScale)

                let heart = CGMutablePath()
                heart.move(to: CGPoint(x: 0, y: 6.2))
                heart.addCurve(to: CGPoint(x: -7.5, y: -1.8), control1: CGPoint(x: -4.2, y: 3.4), control2: CGPoint(x: -7.8, y: 1.0))
                heart.addCurve(to: CGPoint(x: 0, y: -3.6), control1: CGPoint(x: -7.5, y: -5.8), control2: CGPoint(x: -2.4, y: -6.4))
                heart.addCurve(to: CGPoint(x: 7.5, y: -1.8), control1: CGPoint(x: 2.4, y: -6.4), control2: CGPoint(x: 7.5, y: -5.8))
                heart.addCurve(to: CGPoint(x: 0, y: 6.2), control1: CGPoint(x: 7.8, y: 1.0), control2: CGPoint(x: 4.2, y: 3.4))
                heart.closeSubpath()

                ctx.setFillColor(red: 1.0, green: 0.43, blue: 0.61, alpha: 1.0)
                ctx.addPath(heart)
                ctx.fillPath()

                ctx.setStrokeColor(red: 1.0, green: 0.86, blue: 0.91, alpha: 0.80)
                ctx.setLineWidth(0.95)
                ctx.addPath(heart)
                ctx.strokePath()

                // Soft glossy catchlight on upper-left lobe
                ctx.setFillColor(red: 1.0, green: 0.96, blue: 0.98, alpha: 0.85)
                ctx.fillEllipse(in: CGRect(x: -4.4, y: -3.6, width: 2.4, height: 1.8))
            } else if sp.isImpact {
                let alpha = max(0, 1.0 - p * p)
                let popScale: CGFloat = p < 0.25 ? (0.55 + 0.65 * (p / 0.25)) : (1.20 - 0.35 * p)
                ctx.setAlpha(alpha)
                ctx.rotate(by: p * 1.1)
                ctx.scaleBy(x: popScale, y: popScale)

                let outerR: CGFloat = 8.4
                let innerR: CGFloat = 3.2
                let burst = CGMutablePath()
                for k in 0..<16 {
                    let r = (k % 2 == 0) ? outerR : innerR
                    let a = CGFloat(k) * (.pi / 8.0)
                    let pt = CGPoint(x: cos(a) * r, y: sin(a) * r)
                    if k == 0 { burst.move(to: pt) } else { burst.addLine(to: pt) }
                }
                burst.closeSubpath()

                ctx.setFillColor(red: 1.0, green: 0.85, blue: 0.24, alpha: 0.98)
                ctx.addPath(burst)
                ctx.fillPath()

                ctx.setStrokeColor(red: 1.0, green: 0.48, blue: 0.16, alpha: 0.92)
                ctx.setLineWidth(1.1)
                ctx.setLineJoin(.round)
                ctx.addPath(burst)
                ctx.strokePath()

                // Crisp white comic core + tiny radiating speed ticks
                ctx.setFillColor(red: 1.0, green: 0.98, blue: 0.88, alpha: 0.95)
                ctx.fillEllipse(in: CGRect(x: -2.0, y: -2.0, width: 4.0, height: 4.0))

                ctx.setStrokeColor(red: 1.0, green: 0.88, blue: 0.34, alpha: 0.85)
                ctx.setLineWidth(1.25)
                ctx.setLineCap(.round)
                for k in 0..<4 {
                    let a = CGFloat(k) * (.pi * 0.5) + 0.42
                    ctx.move(to: CGPoint(x: cos(a) * (outerR + 1.8), y: sin(a) * (outerR + 1.8)))
                    ctx.addLine(to: CGPoint(x: cos(a) * (outerR + 4.8), y: sin(a) * (outerR + 4.8)))
                }
                ctx.strokePath()
            }
            ctx.restoreGState()
        }
    }

    private static func drawEditOverlay(in ctx: CGContext, scale: CGFloat) {
        ctx.saveGState()
        let size = CatPhysics.activeCanvasSize
        let boxRect = CGRect(x: 10, y: 10, width: size.width - 20, height: size.height - 20)
        let boxPath = CGPath(roundedRect: boxRect, cornerWidth: 12, cornerHeight: 12, transform: nil)

        ctx.setFillColor(red: 0.16, green: 0.56, blue: 0.98, alpha: 0.07)
        ctx.addPath(boxPath)
        ctx.fillPath()

        ctx.setStrokeColor(red: 0.20, green: 0.62, blue: 1.0, alpha: 0.92)
        ctx.setLineWidth(1.8)
        ctx.setLineDash(phase: 0, lengths: [6, 4])
        ctx.addPath(boxPath)
        ctx.strokePath()
        ctx.setLineDash(phase: 0, lengths: [])

        for c in editCorners {
            let r: CGFloat = 6.5
            let hRect = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
            ctx.fillEllipse(in: hRect)
            ctx.setStrokeColor(red: 0.14, green: 0.52, blue: 0.96, alpha: 1.0)
            ctx.setLineWidth(2.0)
            ctx.strokeEllipse(in: hRect)
        }

        func drawBtn(_ rect: CGRect, title: String, primary: Bool) {
            let p = CGPath(roundedRect: rect, cornerWidth: 11, cornerHeight: 11, transform: nil)
            if primary {
                ctx.setFillColor(red: 0.16, green: 0.54, blue: 0.96, alpha: 0.95)
            } else {
                ctx.setFillColor(red: 0.14, green: 0.15, blue: 0.19, alpha: 0.88)
            }
            ctx.addPath(p)
            ctx.fillPath()
            ctx.setStrokeColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.28)
            ctx.setLineWidth(0.9)
            ctx.addPath(p)
            ctx.strokePath()

            let tl = cachedTextLine(title, styleID: 2)
            drawCenteredTextLine(tl, in: ctx, centerX: rect.midX, centerY: rect.midY)
        }

        drawBtn(editFlipButtonRect, title: L10n.editFlip, primary: false)
        drawBtn(editDoneButtonRect, title: L10n.editDone, primary: true)

        let scaleStr = String(format: "%.0f%%", scale * 100)
        let stl = cachedTextLine(scaleStr, styleID: 3)
        let pill = editScalePillRect(scale: scale)
        let pillPath = CGPath(roundedRect: pill, cornerWidth: pill.height * 0.5, cornerHeight: pill.height * 0.5, transform: nil)
        ctx.setFillColor(red: 0.14, green: 0.15, blue: 0.19, alpha: 0.88)
        ctx.addPath(pillPath)
        ctx.fillPath()
        ctx.setStrokeColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.28)
        ctx.setLineWidth(0.9)
        ctx.addPath(pillPath)
        ctx.strokePath()
        drawCenteredTextLine(stl, in: ctx, centerX: pill.midX, centerY: pill.midY)

        ctx.restoreGState()
    }

    static func headPosition(_ physics: CatPhysics, coat: CatCoatTheme) -> CGPoint {
        let lift = headLift(for: coat)
        let scruff = max(0, min(1, physics.scruffDrag.value))
        return CGPoint(
            x: CatPhysics.seatAnchor.x + physics.bodyShiftX.value + physics.bodyTilt.value * 36 + physics.headYaw.value * 7.5,
            y: 126 + lift + physics.headOffsetY.value + physics.headPitch.value * 4.8 + physics.breathingOffset * 1.1 - scruff * 22.0
        )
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
        let border: CGColor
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
    private static let marqueeStops: [CGFloat] = (0..<24).map { CGFloat($0) / 23.0 }

    private static func drawKeyboard(
        in ctx: CGContext,
        physics: CatPhysics,
        theme: KeyboardTheme,
        eyeTheme: EyeColorTheme,
        showLegends: Bool,
        flipped: Bool,
        marquee: Bool
    ) {
        let transform = ctx.userSpaceToDeviceSpaceTransform
        // Round up in quarter steps so dragging a resize handle does not rebuild the cache every tick.
        func rasterScale(_ value: CGFloat) -> CGFloat { min(4, max(1, (value * 4).rounded(.up) / 4)) }
        let scale = CGSize(width: rasterScale(hypot(transform.a, transform.b)),
                           height: rasterScale(hypot(transform.c, transform.d)))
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
                if !physics.keyGlow.isEmpty {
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
                    drawKeyboardKey(key, in: ctx, glow: physics.keyGlow[key.key] ?? 0,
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
        for (key, glow) in physics.keyGlow where glow > 0.05 {
            let center = KeyboardLayout.canvasPoint(for: key)
            drawRadialGlow(in: ctx, center: center, radius: 17.0 + glow * 6.0,
                           color: glowRGBA.withAlpha(0.36 * glow))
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
        let border = keyBorderColor.cgColor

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
            let stroke = backlight.color.withAlpha(illumination * 215.0 / 255.0).cgColor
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
        border: CGColor,
        borderWidth: CGFloat = 0.65
    ) {
        let lum = 0.2126 * fill.r + 0.7152 * fill.g + 0.0722 * fill.b
        let dark = lum < 0.45
        // Dark caps get a subtly lifted top face so the 3D step reads crisply on dark themes.
        let top = dark ? fill.blended(with: RGBA(1, 1, 1, fill.a), t: 0.10) : fill
        let skirt = fill.blended(with: RGBA(0, 0, 0, fill.a), t: dark ? 0.30 : 0.24)

        skirt.setFill(in: ctx)
        ctx.setStrokeColor(border)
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
            let colors = marqueeStops.map { stop in
                light.color.withAlpha(light.wave(at: stop) * 200.0 / 255.0).cgColor
            }
            if let band = CGGradient(colorsSpace: sharedRGBSpace, colors: colors as CFArray, locations: marqueeStops) {
                ctx.drawLinearGradient(band, start: light.start, end: light.end,
                                       options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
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
            ctx.setStrokeColor(light.color.withAlpha(0.75 * (1.0 - light.phase * 0.35)).cgColor)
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

    // MARK: - Tail

    static func tailCurve(_ physics: CatPhysics, coat: CatCoatTheme = .classicBlack)
        -> (root: CGPoint, control1: CGPoint, control2: CGPoint, tip: CGPoint) {
        let seatX = CatPhysics.seatAnchor.x + physics.bodyShiftX.value
        let scruff = max(0, min(1, physics.scruffDrag.value))
        let lie = max(0, min(1, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        let seatY = CatPhysics.seatAnchor.y - scruff * 22.0 + lieS * 10.0
        let p = physics.tailPhase
        let hunt = max(0, min(1, physics.huntIntensity.value))
        let agility = max(0, min(1, physics.tailAgility.value))
        let wag1 = sin(p) * (8.0 + hunt * 5.5 + agility * 4.0)
        let wag2 = cos(p * 1.3) * (6.0 + hunt * 4.5 + agility * 3.5)
        // Tail drops lower & swishes tautly when stalking/hunting!
        let huntDrop = hunt * 14.0

        // Wide coats push the sleeping wrapped tail outward so chonky hips never swallow or clip the curled tail!
        let wrapOutX: CGFloat
        switch coat {
        case .goldenDatou:    wrapOutX = 11.5
        case .ragdollTagore:  wrapOutX = 9.0
        case .chinchillaYige: wrapOutX = 8.5
        default:              wrapOutX = 0.0
        }

        // Signature low sweep out to the right, then playful upward curl at the tip!
        let baseRoot = CGPoint(x: seatX + 34 + wrapOutX * 0.45, y: seatY - 6)
        let reach = max(0, min(1, physics.tailTyping.value))
        let target = physics.tailTip.point
        let flickScale = (1.0 - reach) * (1.0 - lieS)
        let fx = physics.tailFlick.point.x * flickScale
        let fy = physics.tailFlick.point.y * flickScale
        let curl = physics.tailCurl.value * flickScale
        let baseC1 = CGPoint(x: seatX + 64 + wrapOutX * 0.45 + 12 * reach + fx * 0.25, y: seatY + 2 + wag1 * 0.35 + huntDrop * 0.4 - 18 * reach + fy * 0.22 + curl * 0.35)
        let idleC2 = CGPoint(x: seatX + 66 + wrapOutX * 0.35 + wag2 * 0.4 + fx * 0.65 - curl * 0.45, y: seatY - 26 + wag1 * 0.7 + huntDrop + fy * 0.60 - curl * 0.55)
        let idleTip = CGPoint(x: seatX + 91 + wrapOutX * 0.35 + wag2 * 0.5 + fx, y: seatY - 30 + wag1 * 0.85 + huntDrop + fy)
        let baseC2 = CGPoint(x: idleC2.x + (target.x + 24 - idleC2.x) * reach, y: idleC2.y + (target.y - 30 - idleC2.y) * reach)
        let baseTip = CGPoint(x: idleTip.x + (target.x - idleTip.x) * reach, y: idleTip.y + (target.y - idleTip.y) * reach)

        // When curling up to sleep, tail sweeps smoothly around the front to wrap cozily around the cat ball!
        let wagDamp: CGFloat = physics.sleepiness >= 0.98 ? 0 : (1.0 - min(1.0, max(0.0, (physics.sleepiness - 0.83) / 0.15)))
        let sleepWag = sin(p * 0.6) * 2.0 * wagDamp
        let wrapRoot = CGPoint(x: seatX + 40.0 + wrapOutX, y: seatY - 2)
        let wrapC1 = CGPoint(x: seatX + 54.0 + wrapOutX, y: seatY + 13)
        let wrapC2 = CGPoint(x: seatX + 14.0 + wrapOutX * 0.45, y: seatY + 17)
        let wrapTip = CGPoint(x: seatX - 28.0, y: seatY + 8 + sleepWag)

        let root = CGPoint(x: baseRoot.x + (wrapRoot.x - baseRoot.x) * lieS, y: baseRoot.y + (wrapRoot.y - baseRoot.y) * lieS)
        let c1 = CGPoint(x: baseC1.x + (wrapC1.x - baseC1.x) * lieS, y: baseC1.y + (wrapC1.y - baseC1.y) * lieS)
        let c2 = CGPoint(x: baseC2.x + (wrapC2.x - baseC2.x) * lieS, y: baseC2.y + (wrapC2.y - baseC2.y) * lieS)
        let tip = CGPoint(x: baseTip.x + (wrapTip.x - baseTip.x) * lieS, y: baseTip.y + (wrapTip.y - baseTip.y) * lieS)

        if physics.mirrorTail {
            let mirrorX: (CGPoint) -> CGPoint = { CGPoint(x: 2.0 * seatX - $0.x, y: $0.y) }
            return (mirrorX(root), mirrorX(c1), mirrorX(c2), mirrorX(tip))
        }
        return (root, c1, c2, tip)
    }

    /// Wide feathered 28-32pt squirrel-plume tail for longhair breeds (Chinchilla Yige & Ragdoll Tagore).
    /// Samples 16 points along the cubic Bezier and modulates both edges with 7 angled feathered fur-lock notches + internal hair strands.
    static func drawLonghairPlumeTail(
        in ctx: CGContext,
        root: CGPoint,
        c1: CGPoint,
        c2: CGPoint,
        tip: CGPoint,
        lieS: CGFloat,
        coat: CatCoatTheme,
        outlineOnly: Bool = false
    ) {
        let isYige = (coat == .chinchillaYige)
        let samples = 16
        let sleepTaper: CGFloat = 1.0 - lieS * 0.14

        var pts = [CGPoint](repeating: .zero, count: samples)
        var tans = [CGPoint](repeating: .zero, count: samples)
        var norms = [CGPoint](repeating: .zero, count: samples)
        var halfWs = [CGFloat](repeating: 0, count: samples)

        for i in 0..<samples {
            let t = CGFloat(i) / CGFloat(samples - 1)
            let u = 1.0 - t
            let p = CGPoint(
                x: u * u * u * root.x + 3 * u * u * t * c1.x + 3 * u * t * t * c2.x + t * t * t * tip.x,
                y: u * u * u * root.y + 3 * u * u * t * c1.y + 3 * u * t * t * c2.y + t * t * t * tip.y
            )
            let dx = 3 * u * u * (c1.x - root.x) + 6 * u * t * (c2.x - c1.x) + 3 * t * t * (tip.x - c2.x)
            let dy = 3 * u * u * (c1.y - root.y) + 6 * u * t * (c2.y - c1.y) + 3 * t * t * (tip.y - c2.y)
            let len = max(0.001, hypot(dx, dy))
            let tx = dx / len
            let ty = dy / len
            pts[i] = p
            tans[i] = CGPoint(x: tx, y: ty)
            norms[i] = CGPoint(x: -ty, y: tx)

            // Billows smoothly from ~7.0pt half-width at root to 14.8-15.8pt (29.6-31.6pt full width!) across t = 0.45..0.82
            let billow = sin(pow(t, 0.72) * .pi)
            let midBoost = sin(t * .pi)
            let baseW = (7.0 + 8.2 * billow + 1.0 * midBoost) * sleepTaper
            halfWs[i] = max(5.2 * sleepTaper, baseW)
        }

        func sidePoint(_ i: Int, side: CGFloat, extraOut: CGFloat = 0.0, fwd: CGFloat = 0.0) -> CGPoint {
            let w = halfWs[i] + extraOut
            return CGPoint(
                x: pts[i].x + norms[i].x * side * w + tans[i].x * fwd,
                y: pts[i].y + norms[i].y * side * w + tans[i].y * fwd
            )
        }

        let plume = CGMutablePath()
        let rootUpper = sidePoint(0, side: 1.0)
        plume.move(to: rootUpper)

        // Upper feathered edge: 7 angled outward-pointing fur-lock plumes at odd indices 1, 3, 5, 7, 9, 11, 13
        for k in stride(from: 1, through: 13, by: 2) {
            let t = CGFloat(k) / CGFloat(samples - 1)
            let lockOut = (2.3 + 1.5 * sin(t * .pi)) * sleepTaper
            let lockFwd = (3.0 + 1.4 * sin(t * .pi)) * sleepTaper
            let peak = sidePoint(k, side: 1.0, extraOut: lockOut, fwd: lockFwd)
            let ctrlIn = sidePoint(k, side: 1.0, extraOut: lockOut * 0.48, fwd: -0.6)
            plume.addQuadCurve(to: peak, control: ctrlIn)

            let nextIdx = min(samples - 1, k + 1)
            let valley = sidePoint(nextIdx, side: 1.0, extraOut: -1.15 * sleepTaper, fwd: -0.4)
            let ctrlOut = sidePoint(nextIdx, side: 1.0, extraOut: 0.45, fwd: 1.0)
            plume.addQuadCurve(to: valley, control: ctrlOut)
        }

        // Lush 3-wisp feathered plume tip extending +6.5pt past `tip`
        let endTan = tans[samples - 1]
        let endNorm = norms[samples - 1]
        let tipUpperWisp = CGPoint(
            x: tip.x + endTan.x * (4.0 * sleepTaper) + endNorm.x * (5.2 * sleepTaper),
            y: tip.y + endTan.y * (4.0 * sleepTaper) + endNorm.y * (5.2 * sleepTaper)
        )
        let tipApex = CGPoint(
            x: tip.x + endTan.x * (6.8 * sleepTaper),
            y: tip.y + endTan.y * (6.8 * sleepTaper)
        )
        let tipLowerWisp = CGPoint(
            x: tip.x + endTan.x * (4.0 * sleepTaper) - endNorm.x * (5.2 * sleepTaper),
            y: tip.y + endTan.y * (4.0 * sleepTaper) - endNorm.y * (5.2 * sleepTaper)
        )
        plume.addQuadCurve(to: tipUpperWisp, control: sidePoint(samples - 1, side: 1.0, extraOut: 0.6, fwd: 2.2))
        plume.addQuadCurve(
            to: tipApex,
            control: CGPoint(x: tip.x + endTan.x * (5.8 * sleepTaper) + endNorm.x * (1.8 * sleepTaper),
                             y: tip.y + endTan.y * (5.8 * sleepTaper) + endNorm.y * (1.8 * sleepTaper))
        )
        plume.addQuadCurve(
            to: tipLowerWisp,
            control: CGPoint(x: tip.x + endTan.x * (5.8 * sleepTaper) - endNorm.x * (1.8 * sleepTaper),
                             y: tip.y + endTan.y * (5.8 * sleepTaper) - endNorm.y * (1.8 * sleepTaper))
        )
        plume.addQuadCurve(
            to: sidePoint(samples - 2, side: -1.0, extraOut: -1.15 * sleepTaper, fwd: -0.4),
            control: sidePoint(samples - 1, side: -1.0, extraOut: 0.6, fwd: 2.2)
        )

        // Lower feathered edge: 7 angled outward-pointing fur-lock plumes returning from 13 down to 1
        for k in stride(from: 13, through: 1, by: -2) {
            let t = CGFloat(k) / CGFloat(samples - 1)
            let lockOut = (2.3 + 1.5 * sin(t * .pi)) * sleepTaper
            let lockFwd = (3.0 + 1.4 * sin(t * .pi)) * sleepTaper
            let peak = sidePoint(k, side: -1.0, extraOut: lockOut, fwd: lockFwd)
            let ctrlFromNext = sidePoint(min(samples - 1, k + 1), side: -1.0, extraOut: 0.55, fwd: 1.1)
            plume.addQuadCurve(to: peak, control: ctrlFromNext)

            let prevIdx = max(0, k - 1)
            let valley = (prevIdx == 0)
                ? sidePoint(0, side: -1.0)
                : sidePoint(prevIdx, side: -1.0, extraOut: -1.15 * sleepTaper, fwd: -0.4)
            let ctrlToPrev = sidePoint(k, side: -1.0, extraOut: lockOut * 0.45, fwd: -0.8)
            plume.addQuadCurve(to: valley, control: ctrlToPrev)
        }

        // Smooth rounded tail root cap
        let rootCapCtrl = CGPoint(x: root.x - tans[0].x * 4.5, y: root.y - tans[0].y * 4.5)
        plume.addQuadCurve(to: rootUpper, control: rootCapCtrl)
        plume.closeSubpath()

        ctx.saveGState()
        if outlineOnly {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineJoin(.round)
            ctx.setLineCap(.round)
            ctx.addPath(plume)
            ctx.strokePath()
            ctx.restoreGState()
            return
        }

        // Fill plume with pre-allocated static gradient (zero per-frame allocs!)
        ctx.saveGState()
        ctx.addPath(plume)
        ctx.clip()
        if let grad = isYige ? yigeTailPlumeGradient : ragdollTailPlumeGradient {
            ctx.drawLinearGradient(
                grad,
                start: root,
                end: tipApex,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else {
            (isYige ? RGBA.hex(0xFFFFFF) : RGBA.hex(0x261B16)).setFill(in: ctx)
            ctx.fillPath()
        }

        // Soft underside pearl depth for Yige (ZERO grey tip!) or smoky-walnut loft highlights for Tagore
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        let strandOffsets: [CGFloat] = [-0.46, -0.18, 0.18, 0.46]
        for (sIdx, frac) in strandOffsets.enumerated() {
            let strandColor: RGBA
            let strandWidth: CGFloat
            if isYige {
                strandColor = (sIdx == 1 || sIdx == 2) ? RGBA.hex(0xFFFFFF, 0.72) : RGBA.hex(0xDCE3EE, 0.56)
                strandWidth = (sIdx == 1 || sIdx == 2) ? 1.55 : 1.15
            } else {
                strandColor = (sIdx == 0 || sIdx == 3) ? RGBA.hex(0x6B5546, 0.56) : RGBA.hex(0x4E3B2F, 0.48)
                strandWidth = (sIdx == 0 || sIdx == 3) ? 1.20 : 1.45
            }
            strandColor.setStroke(in: ctx)
            ctx.setLineWidth(strandWidth)
            let startI = (sIdx % 2 == 0) ? 2 : 1
            let endI = (sIdx % 2 == 0) ? 14 : 15
            for idx in startI...endI {
                let off = halfWs[idx] * frac
                let sp = CGPoint(x: pts[idx].x + norms[idx].x * off, y: pts[idx].y + norms[idx].y * off)
                if idx == startI { ctx.move(to: sp) } else { ctx.addLine(to: sp) }
            }
            ctx.strokePath()
        }
        ctx.restoreGState()

        // Delicate feathered outer rim (cool pearl-silver on Yige, airy backlit smoky-oatmeal on Tagore!)
        let rimColor: RGBA = isYige ? RGBA.hex(0xB8C2D0, 0.48) : RGBA.hex(0x8A7360, 0.58)
        rimColor.setStroke(in: ctx)
        ctx.setLineWidth(isYige ? 1.05 : 1.15)
        ctx.setLineJoin(.round)
        ctx.setLineCap(.round)
        ctx.addPath(plume)
        ctx.strokePath()

        ctx.restoreGState()
    }

    private static func drawTail(in ctx: CGContext, physics: CatPhysics, coat: CatCoatTheme, outlineOnly: Bool = false) {
        let (root, c1, c2, tip) = tailCurve(physics, coat: coat)
        let lie = max(0, min(1, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)

        if isLonghairCoat(coat) {
            drawLonghairPlumeTail(in: ctx, root: root, c1: c1, c2: c2, tip: tip, lieS: lieS, coat: coat, outlineOnly: outlineOnly)
            return
        }

        ctx.saveGState()
        if outlineOnly {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(11.0 + blackOutlineWidth * 2.0)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.move(to: root)
            ctx.addCurve(to: tip, control1: c1, control2: c2)
            ctx.strokePath()
            ctx.restoreGState()
            return
        }
        let baseTailColor: RGBA = (coat == .ragdollTagore) ? RGBA.hex(0x251B16) : earTailRGBA(coat)
        baseTailColor.setStroke(in: ctx)
        let tailWidth: CGFloat
        switch coat {
        case .chinchillaYige: tailWidth = 16.2
        case .ragdollTagore:  tailWidth = 15.2
        case .goldenDatou:    tailWidth = 14.4
        case .exoticMimi:     tailWidth = 13.8
        case .silverShaded:   tailWidth = 13.0
        case .blueWhiteGougou: tailWidth = 12.6
        case .silverWuhua:    tailWidth = 11.4
        case .munchkinDobby:  tailWidth = 11.2
        case .tabbyNaonao:    tailWidth = 9.8
        case .siamese:        tailWidth = 9.5
        case .devonRex:       tailWidth = 9.4
        case .tabbyMittens:   tailWidth = 9.2
        default:              tailWidth = 11.0
        }
        ctx.setLineWidth(tailWidth)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: root)
        ctx.addCurve(to: tip, control1: c1, control2: c2)
        let tailLine = patterned(coat) ? ctx.path : nil
        ctx.strokePath()
        // Crisp upper separation rim on wrapped sleeping tail so it stands out cleanly against the curled torso!
        if lieS > 0.35 {
            let rAlpha = min(1.0, (lieS - 0.35) / 0.45) * 0.72
            let rimCol = (coat == .siamese) ? siameseCreaseRGBA : creaseRGBA(coat)
            let dir: CGFloat = physics.mirrorTail ? -1.0 : 1.0
            ctx.saveGState()
            rimCol.withAlpha(rAlpha).setStroke(in: ctx)
            ctx.setLineWidth(1.45)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: root.x - 4 * dir, y: root.y - 3))
            ctx.addCurve(
                to: CGPoint(x: tip.x + 2 * dir, y: tip.y - 4.5),
                control1: CGPoint(x: c1.x - 6 * dir, y: c1.y - 5.5),
                control2: CGPoint(x: c2.x, y: c2.y - 5.5)
            )
            ctx.strokePath()
            ctx.restoreGState()
        }
        if patterned(coat), let line = tailLine {
            ctx.saveGState()
            ctx.addPath(line.copy(strokingWithWidth: tailWidth, lineCap: .round, lineJoin: .round, miterLimit: 10))
            ctx.clip()
            let ringPositions: [CGFloat]
            if coat == .exoticMimi {
                RGBA.hex(0x1F1A15, 0.90).setStroke(in: ctx)
                ringPositions = exoticMimiTailRings
            } else if coat == .tabbyNaonao {
                RGBA.hex(0x1D1915, 0.86).setStroke(in: ctx)
                ringPositions = naonaoTailRings
            } else if coat == .tabbyMittens {
                RGBA.hex(0x181716, 0.85).setStroke(in: ctx)
                ringPositions = tabbyTailRings
            } else if coat == .munchkinDobby {
                RGBA.hex(0x756E66, 0.72).setStroke(in: ctx)
                ringPositions = dobbyTailRings
            } else if coat == .goldenDatou || coat == .blueWhiteGougou || coat == .devonRex {
                // Solid golden-to-espresso tip (Datou), ringless British charcoal-slate tail (Gougou) & warm cocoa-taupe Van whip tail (Devon Rex)
                ringPositions = []
            } else if coat == .silverWuhua {
                RGBA.hex(0x888E96, 0.38).setStroke(in: ctx)
                ringPositions = wuhuaTailRings
            } else if coat == .silverShaded {
                RGBA.hex(0x6D737B, 0.46).setStroke(in: ctx)
                ringPositions = silverShadedTailRings
            } else {
                RGBA.hex(coat == .shorthair ? 0x55595A : 0xA57543, 0.50).setStroke(in: ctx)
                ringPositions = defaultTailRings
            }
            if !ringPositions.isEmpty {
                let ringWidth: CGFloat = coat == .exoticMimi ? 4.4 : ((coat == .tabbyMittens || coat == .tabbyNaonao) ? 3.8 : 3.6)
                ctx.setLineWidth(ringWidth); ctx.setLineCap(.butt)
                for t in ringPositions {
                    let u = 1-t
                    let p = CGPoint(x: u*u*u*root.x + 3*u*u*t*c1.x + 3*u*t*t*c2.x + t*t*t*tip.x,
                                    y: u*u*u*root.y + 3*u*u*t*c1.y + 3*u*t*t*c2.y + t*t*t*tip.y)
                    let dx = 3*u*u*(c1.x-root.x)+6*u*t*(c2.x-c1.x)+3*t*t*(tip.x-c2.x)
                    let dy = 3*u*u*(c1.y-root.y)+6*u*t*(c2.y-c1.y)+3*t*t*(tip.y-c2.y)
                    let length = max(0.001, hypot(dx,dy)), nx = -dy/length*9.5, ny = dx/length*9.5
                    ctx.move(to: CGPoint(x:p.x+nx,y:p.y+ny)); ctx.addLine(to: CGPoint(x:p.x-nx,y:p.y-ny)); ctx.strokePath()
                }
            }
            if coat == .devonRex {
                // 3 subtle wavy rex ripples (#4E3B2E, 0.30) along warm cocoa-taupe Van tail curve!
                RGBA.hex(0x4E3B2E, 0.30).setStroke(in: ctx)
                ctx.setLineWidth(1.25)
                ctx.setLineCap(.round)
                for rt: CGFloat in [0.28, 0.52, 0.74] {
                    let u = 1.0 - rt
                    let p = CGPoint(
                        x: u*u*u*root.x + 3*u*u*rt*c1.x + 3*u*rt*rt*c2.x + rt*rt*rt*tip.x,
                        y: u*u*u*root.y + 3*u*u*rt*c1.y + 3*u*rt*rt*c2.y + rt*rt*rt*tip.y
                    )
                    let dx = 3*u*u*(c1.x-root.x) + 6*u*rt*(c2.x-c1.x) + 3*rt*rt*(tip.x-c2.x)
                    let dy = 3*u*u*(c1.y-root.y) + 6*u*rt*(c2.y-c1.y) + 3*rt*rt*(tip.y-c2.y)
                    let len = max(0.001, hypot(dx, dy))
                    let tx = dx / len, ty = dy / len
                    let nx = -ty, ny = tx
                    let hw = tailWidth * 0.44
                    ctx.move(to: CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
                    ctx.addCurve(
                        to: CGPoint(x: p.x + nx * hw, y: p.y + ny * hw),
                        control1: CGPoint(x: p.x - nx * (hw * 0.35) - tx * 1.4, y: p.y - ny * (hw * 0.35) - ty * 1.4),
                        control2: CGPoint(x: p.x + nx * (hw * 0.35) + tx * 1.4, y: p.y + ny * (hw * 0.35) + ty * 1.4)
                    )
                }
                ctx.strokePath()
            }
            if coat == .goldenDatou {
                // Soft golden-tipped upper shading + bold solid espresso-black rounded tip (#1B1714, capR = tailWidth * 0.66)
                drawRadialGlow(in: ctx, center: tip, radius: tailWidth * 0.96, color: RGBA.hex(0x6B553E, 0.42))
            }
            if isCustomHomeCat(coat) {
                let tipRGBA: RGBA
                let capScale: CGFloat
                switch coat {
                case .exoticMimi:     tipRGBA = RGBA.hex(0x1F1A15, 0.95); capScale = 0.64
                case .tabbyNaonao:    tipRGBA = RGBA.hex(0x191613, 0.93); capScale = 0.62
                case .tabbyMittens:   tipRGBA = RGBA.hex(0x181716, 0.92); capScale = 0.62
                case .munchkinDobby:  tipRGBA = RGBA.hex(0x635C55, 0.84); capScale = 0.62
                case .goldenDatou:    tipRGBA = RGBA.hex(0x1B1714, 0.98); capScale = 0.66
                case .blueWhiteGougou: tipRGBA = RGBA.hex(0x2A2E36, 0.96); capScale = 0.63
                case .devonRex:        tipRGBA = RGBA.hex(0x4B382B, 0.94); capScale = 0.62
                case .silverWuhua:    tipRGBA = RGBA.hex(0x787E87, 0.48); capScale = 0.62
                default:              tipRGBA = RGBA.hex(0x636870, 0.55); capScale = 0.62
                }
                tipRGBA.setFill(in: ctx)
                let capR = tailWidth * capScale
                ctx.fillEllipse(in: CGRect(x: tip.x - capR, y: tip.y - capR, width: capR * 2, height: capR * 2))
            }
            ctx.restoreGState()
        }
        ctx.restoreGState()
    }

    // MARK: - Unified C1-Continuous Cat Silhouette (Crown -> Cheeks -> Plush Neck -> Pear Hips)

    private static func drawUnifiedSilhouette(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        headCenter: CGPoint,
        breath: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        outlineOnly: Bool = false
    ) {
        let yaw = physics.headYaw.value
        let pitch = physics.headPitch.value
        let hTilt = physics.headTilt.value
        let bTilt = physics.bodyTilt.value

        let cH = cos(hTilt), sH = sin(hTilt)
        func H(_ lx: CGFloat, _ ly: CGFloat) -> CGPoint {
            CGPoint(
                x: headCenter.x + lx * cH - ly * sH,
                y: headCenter.y + lx * sH + ly * cH
            )
        }

        let cB = cos(bTilt), sB = sin(bTilt)
        let lie = max(0, min(1, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        let sy = physics.bodySquash.value * (1.0 - lieS * 0.42)
        let sx = (1.0 + (1.0 - physics.bodySquash.value) * 0.55) * (1.0 + lieS * 0.03)
        func B(_ lx: CGFloat, _ ly: CGFloat) -> CGPoint {
            let rx = lx * sx
            let ry = ly * sy
            return CGPoint(
                x: seatX + rx * cB - ry * sB,
                y: seatY + rx * sB + ry * cB
            )
        }

        let isSiamese = (coat == .siamese)
        let isExotic = (coat == .exoticMimi)
        let isChubby = (coat == .silverShaded)
        let isNaonao = (coat == .tabbyNaonao)
        let isSlim = (coat == .tabbyMittens)
        let isYige = (coat == .chinchillaYige)
        let isDobby = (coat == .munchkinDobby)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isDevon = (coat == .devonRex)
        let snackPuff = max(0, min(1, physics.snackCheekPuff))
        let cheekPuffExpand = snackPuff * 4.5
        let cheekShift = yaw * 3.0
        let crownDrop = pitch * 2.0

        let baseCheekHalfW: CGFloat
        let crownCtrlW: CGFloat
        let crownBaseY: CGFloat
        let baseCheekY: CGFloat
        let neckIndent: CGFloat
        let baseNeckY: CGFloat
        let hipHalfW: CGFloat
        let shoulderCtrlW: CGFloat
        let shoulderCtrlY: CGFloat
        let botOuterW: CGFloat
        let botInnerW: CGFloat
        let botHalfW: CGFloat
        let botY: CGFloat

        switch coat {
        case .chinchillaYige:
            baseCheekHalfW = 49.4; crownCtrlW = 32.8; crownBaseY = -28.0; baseCheekY = 7.4
            neckIndent = 2.4; baseNeckY = 22.8; hipHalfW = 52.8; shoulderCtrlW = 53.6
            shoulderCtrlY = -38.5; botOuterW = 50.4; botInnerW = 38.4; botHalfW = 26.2; botY = 12.0
        case .munchkinDobby:
            baseCheekHalfW = 45.2; crownCtrlW = 27.8; crownBaseY = -28.8; baseCheekY = 5.8
            neckIndent = 3.1; baseNeckY = 20.8; hipHalfW = 49.2; shoulderCtrlW = 49.8
            shoulderCtrlY = -35.5; botOuterW = 47.2; botInnerW = 36.2; botHalfW = 25.0; botY = 14.2
        case .goldenDatou:
            baseCheekHalfW = 52.2; crownCtrlW = 34.0; crownBaseY = -31.2; baseCheekY = 8.2
            neckIndent = 2.7; baseNeckY = 23.4; hipHalfW = 60.5; shoulderCtrlW = 61.2
            shoulderCtrlY = -37.5; botOuterW = 57.5; botInnerW = 44.0; botHalfW = 30.5; botY = 12.0
        case .ragdollTagore:
            baseCheekHalfW = 48.0; crownCtrlW = 29.8; crownBaseY = -29.6; baseCheekY = 6.8
            neckIndent = 2.6; baseNeckY = 22.4; hipHalfW = 51.8; shoulderCtrlW = 52.5
            shoulderCtrlY = -38.5; botOuterW = 49.0; botInnerW = 37.5; botHalfW = 25.6; botY = 12.0
        case .blueWhiteGougou:
            baseCheekHalfW = 44.8; crownCtrlW = 27.8; crownBaseY = -29.8; baseCheekY = 6.0
            neckIndent = 3.2; baseNeckY = 21.8; hipHalfW = 45.2; shoulderCtrlW = 45.8
            shoulderCtrlY = -39.5; botOuterW = 43.2; botInnerW = 33.0; botHalfW = 22.2; botY = 12.0
        case .devonRex:
            baseCheekHalfW = 40.4; crownCtrlW = 25.4; crownBaseY = -26.4; baseCheekY = 2.6
            neckIndent = 4.4; baseNeckY = 19.6; hipHalfW = 40.8; shoulderCtrlW = 40.6
            shoulderCtrlY = -41.0; botOuterW = 38.2; botInnerW = 29.2; botHalfW = 19.8; botY = 12.0
        case .exoticMimi:
            baseCheekHalfW = 46.4; crownCtrlW = 31.6; crownBaseY = -27.6; baseCheekY = 6.8
            neckIndent = 3.3; baseNeckY = 22.0; hipHalfW = 49.6; shoulderCtrlW = 50.4
            shoulderCtrlY = -38.5; botOuterW = 47.2; botInnerW = 36.2; botHalfW = 24.5; botY = 12.0
        case .silverShaded:
            baseCheekHalfW = 48.8; crownCtrlW = 30.8; crownBaseY = -30.5; baseCheekY = 7.2
            neckIndent = 2.8; baseNeckY = 22.6; hipHalfW = 56.5; shoulderCtrlW = 57.2
            shoulderCtrlY = -38.0; botOuterW = 53.5; botInnerW = 41.0; botHalfW = 28.0; botY = 12.0
        case .silverWuhua:
            baseCheekHalfW = 45.6; crownCtrlW = 28.0; crownBaseY = -30.2; baseCheekY = 6.4
            neckIndent = 3.2; baseNeckY = 22.0; hipHalfW = 47.5; shoulderCtrlW = 48.2
            shoulderCtrlY = -39.5; botOuterW = 45.5; botInnerW = 34.5; botHalfW = 23.5; botY = 12.0
        case .tabbyNaonao:
            baseCheekHalfW = 38.4; crownCtrlW = 23.2; crownBaseY = -28.0; baseCheekY = 5.0
            neckIndent = 2.7; baseNeckY = 21.0; hipHalfW = 48.2; shoulderCtrlW = 48.0
            shoulderCtrlY = -37.5; botOuterW = 45.2; botInnerW = 34.6; botHalfW = 23.6; botY = 12.0
        case .tabbyMittens:
            baseCheekHalfW = 39.0; crownCtrlW = 23.8; crownBaseY = -30.0; baseCheekY = 4.2
            neckIndent = 3.5; baseNeckY = 20.8; hipHalfW = 41.8; shoulderCtrlW = 42.2
            shoulderCtrlY = -40.0; botOuterW = 39.0; botInnerW = 30.0; botHalfW = 20.5; botY = 12.0
        case .siamese:
            baseCheekHalfW = 42.5; crownCtrlW = 25.2; crownBaseY = -29.5; baseCheekY = 5.8
            neckIndent = 3.8; baseNeckY = 21.8; hipHalfW = 44.5; shoulderCtrlW = 44.6
            shoulderCtrlY = -40.5; botOuterW = 42.0; botInnerW = 32.0; botHalfW = 22.0; botY = 12.0
        default:
            baseCheekHalfW = 43.2; crownCtrlW = 26.4; crownBaseY = -30.0; baseCheekY = 5.2
            neckIndent = 3.2; baseNeckY = 21.4; hipHalfW = 49.0; shoulderCtrlW = 49.8
            shoulderCtrlY = -39.5; botOuterW = 47.0; botInnerW = 36.0; botHalfW = 24.0; botY = 12.0
        }

        let cheekHalfW: CGFloat = baseCheekHalfW + cheekPuffExpand
        let cheekY: CGFloat = baseCheekY + snackPuff * 1.2
        let leftCheekX: CGFloat = -cheekHalfW + cheekShift * 0.4
        let rightCheekX: CGFloat = cheekHalfW + cheekShift * 0.4

        // Natural subtle neck waist that relaxes smoothly as the cat tucks into a sleeping loaf (lieS -> 1)
        let awakeIndent: CGFloat = (neckIndent + cheekPuffExpand * 0.45) * (1.0 - lieS * 0.85)
        let neckLocalY: CGFloat = baseNeckY + snackPuff * 0.8 - lieS * 3.5
        let shoulderBlend: CGFloat = 0.30 * (1.0 - lieS * 0.55)
        let shoulderNeckHalfW: CGFloat = min(cheekHalfW, hipHalfW) - awakeIndent * 0.65

        let rNeckHead = H(rightCheekX - awakeIndent, neckLocalY)
        let lNeckHead = H(leftCheekX + awakeIndent, neckLocalY)
        let rNeckBody = B(shoulderNeckHalfW, -66.0)
        let lNeckBody = B(-shoulderNeckHalfW, -66.0)
        let rNeck = CGPoint(
            x: rNeckHead.x * (1.0 - shoulderBlend) + rNeckBody.x * shoulderBlend,
            y: rNeckHead.y
        )
        let lNeck = CGPoint(
            x: lNeckHead.x * (1.0 - shoulderBlend) + lNeckBody.x * shoulderBlend,
            y: lNeckHead.y
        )

        // C1-continuous closed cubic Bezier contour: Crown -> Round Cheek -> Soft Neck Waist -> Rounded Shoulder/Hip -> Seat
        let crown  = H(cheekShift * 0.2, crownBaseY + crownDrop)
        let rCheek = H(rightCheekX, cheekY)
        let rHip   = B(hipHalfW, -14)
        let rBot   = B(botHalfW, botY)
        let lBot   = B(-botHalfW, botY)
        let lHip   = B(-hipHalfW, -14)
        let lCheek = H(leftCheekX, cheekY)

        let cheekCtrlTopY: CGFloat = isDevon ? -10.4 : ((isExotic || isYige) ? -11.8 : (isDatou ? -12.6 : (isSiamese ? -13.0 : (isGougou ? -13.6 : -14.0))))
        let jowlDrop: CGFloat = max(4.2, (neckLocalY - cheekY) * 0.48)
        let neckInRun: CGFloat = max(3.6, (neckLocalY - cheekY) * 0.36)
        let neckOutRun: CGFloat = max(5.5, (rHip.y - rNeck.y) * 0.16)
        let lNeckOutRun: CGFloat = max(5.5, (lHip.y - lNeck.y) * 0.16)

        // Collinear C1 tangent direction along the cheek & neck so head tilt stays silky-smooth without kinks
        let neckTanX: CGFloat = -sH
        let neckTanY: CGFloat = cH

        let path = CGMutablePath()
        path.move(to: crown)
        path.addCurve(
            to: rCheek,
            control1: H(crownCtrlW + cheekShift * 0.3, crownBaseY + crownDrop),
            control2: H(rightCheekX + 1.4, cheekCtrlTopY)
        )
        path.addCurve(
            to: rNeck,
            control1: H(rightCheekX - 0.55, cheekY + jowlDrop),
            control2: CGPoint(x: rNeck.x - neckTanX * neckInRun, y: rNeck.y - neckTanY * neckInRun)
        )
        path.addCurve(
            to: rHip,
            control1: CGPoint(x: rNeck.x + neckTanX * neckOutRun, y: rNeck.y + neckTanY * neckOutRun),
            control2: B(shoulderCtrlW, shoulderCtrlY + breath * 0.5)
        )
        path.addCurve(to: rBot, control1: B(botOuterW, 5), control2: B(botInnerW, botY))
        path.addLine(to: lBot)
        path.addCurve(to: lHip, control1: B(-botInnerW, botY), control2: B(-botOuterW, 5))
        path.addCurve(
            to: lNeck,
            control1: B(-shoulderCtrlW, shoulderCtrlY + breath * 0.5),
            control2: CGPoint(x: lNeck.x + neckTanX * lNeckOutRun, y: lNeck.y + neckTanY * lNeckOutRun)
        )
        path.addCurve(
            to: lCheek,
            control1: CGPoint(x: lNeck.x - neckTanX * neckInRun, y: lNeck.y - neckTanY * neckInRun),
            control2: H(leftCheekX + 0.55, cheekY + jowlDrop)
        )
        path.addCurve(
            to: crown,
            control1: H(leftCheekX - 1.4, cheekCtrlTopY),
            control2: H(-crownCtrlW + cheekShift * 0.3, crownBaseY + crownDrop)
        )
        path.closeSubpath()

        if outlineOnly {
            ctx.saveGState()
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineJoin(.round)
            ctx.setLineCap(.round)
            ctx.addPath(path)
            ctx.strokePath()
            ctx.translateBy(x: seatX, y: seatY)
            ctx.rotate(by: bTilt)
            ctx.scaleBy(x: sx, y: sy)
            ctx.strokeEllipse(in: CGRect(x: -35.0, y: 3.0, width: 17.0, height: 11.0))
            if physics.hindFootActive.value < 0.35 {
                ctx.strokeEllipse(in: CGRect(x: 18.0, y: 4.5, width: 17.0, height: 12.5))
            }
            ctx.restoreGState()
            return
        }

        ctx.saveGState()
        if coat != .siamese {
            let bodyGrad: CGGradient?
            switch coat {
            case .silverWuhua:    bodyGrad = wuhuaBodyGradient
            case .silverShaded:   bodyGrad = silverShadedBodyGradient
            case .exoticMimi:     bodyGrad = exoticMimiBodyGradient
            case .tabbyNaonao:    bodyGrad = tabbyNaonaoBodyGradient
            case .chinchillaYige: bodyGrad = chinchillaYigeBodyGradient
            case .munchkinDobby:  bodyGrad = munchkinDobbyBodyGradient
            case .goldenDatou:    bodyGrad = goldenDatouBodyGradient
            case .ragdollTagore:  bodyGrad = ragdollTagoreBodyGradient
            case .devonRex:       bodyGrad = devonRexBodyGradient
            default:              bodyGrad = nil
            }
            if let grad = bodyGrad {
                ctx.saveGState()
                ctx.addPath(path)
                ctx.clip()
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: seatX, y: headCenter.y - 34),
                    end: CGPoint(x: seatX, y: seatY + 18),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
                ctx.restoreGState()
            } else {
                bodyRGBA(coat).setFill(in: ctx)
                ctx.addPath(path)
                ctx.fillPath()
            }
            if coat == .orangeWhite || isGougou {
                // Overlap the matching fur colors at the ear/crown join so the
                // white torso underpaint cannot leave an antialiased seam.
                let join = CGMutablePath()
                join.move(to: lCheek)
                join.addCurve(to: crown, control1: H(leftCheekX - 1.5, isGougou ? cheekCtrlTopY : -14), control2: H(-(isGougou ? crownCtrlW : 26) + cheekShift * 0.3, (isGougou ? crownBaseY : -30) + crownDrop))
                join.addCurve(to: rCheek, control1: H((isGougou ? crownCtrlW : 26) + cheekShift * 0.3, (isGougou ? crownBaseY : -30) + crownDrop), control2: H(rightCheekX + 1.5, isGougou ? cheekCtrlTopY : -14))
                (isGougou ? RGBA.hex(0x3A3F48) : earTailRGBA(coat)).setStroke(in: ctx); ctx.setLineWidth(1.0); ctx.setLineCap(.round)
                ctx.addPath(join); ctx.strokePath()
            }
            if patterned(coat) {
                ctx.saveGState(); ctx.addPath(path); ctx.clip()
                drawCoatMarks(in: ctx, seatX: seatX, seatY: seatY, head: headCenter, cheekHalfW: cheekHalfW, physics: physics, coat: coat)
                // Devon Rex: 4 staggered horizontal sinusoidal S-wave "Marcel wave" embossed ripple rows across chest/ribcage!
                if isDevon {
                    let waveAlpha = max(0.0, 1.0 - max(0.0, (lieS - 0.30) / 0.48))
                    if waveAlpha > 0.02 {
                        ctx.saveGState()
                        // Even-odd head contour occluder so chest ripples never clip head/cheeks during sleep/nod transitions
                        let wOcc = CGMutablePath()
                        wOcc.addRect(CGRect(x: seatX - 180.0, y: seatY - 220.0, width: 360.0, height: 320.0))
                        let wRx = cheekHalfW + 1.5 + lieS * 1.0
                        let wTopY: CGFloat = -35.5
                        let wBotY: CGFloat = 19.5 + lieS * 10.0
                        let wHeadXform = CGAffineTransform(translationX: headCenter.x, y: headCenter.y).rotated(by: hTilt)
                        wOcc.addEllipse(in: CGRect(x: -wRx, y: wTopY, width: wRx * 2.0, height: wBotY - wTopY), transform: wHeadXform)
                        ctx.addPath(wOcc)
                        ctx.clip(using: .evenOdd)

                        ctx.setLineWidth(1.25)
                        ctx.setLineCap(.round)
                        let rippleRows: [(y: CGFloat, halfX: CGFloat, phase: CGFloat)] = [
                            (-46.0, 24.0, 0.0),
                            (-34.0, 30.0, .pi),
                            (-22.0, 32.0, 0.55),
                            (-10.0, 28.0, .pi + 0.55)
                        ]
                        for row in rippleRows {
                            let segs = 16
                            // Crest highlight (#FFFFFF 0.55) paired 1.3pt above trough shadow (#CFC3B6 0.44)
                            for pass in 0..<2 {
                                let yOff: CGFloat = (pass == 0) ? 0.0 : 1.3
                                (pass == 0 ? RGBA.hex(0xFFFFFF, 0.55 * waveAlpha) : RGBA.hex(0xCFC3B6, 0.44 * waveAlpha)).setStroke(in: ctx)
                                for sIdx in 0...segs {
                                    let frac = CGFloat(sIdx) / CGFloat(segs)
                                    let lx = -row.halfX + frac * row.halfX * 2.0
                                    let ly = row.y + yOff + sin(frac * .pi * 5.0 + row.phase) * 1.8
                                    let pt = B(lx, ly)
                                    if sIdx == 0 { ctx.move(to: pt) } else { ctx.addLine(to: pt) }
                                }
                                ctx.strokePath()
                            }
                        }
                        ctx.restoreGState()
                    }
                }
                // Tagore: Smooth 2.5D feathered seal-point mask drawn AFTER drawCoatMarks so head fur ALWAYS renders cleanly over torso marks with ZERO clipping!
                if isTagore {
                    let yawRad = yaw * 0.50
                    let pitchRad = pitch * 0.36
                    let maskScaleX = max(0.76, cos(yawRad * 0.7))
                    let maskScaleY = max(0.82, cos(pitchRad * 0.7))

                    ctx.saveGState()
                    ctx.translateBy(x: headCenter.x, y: headCenter.y)
                    ctx.rotate(by: hTilt)

                    // Layer 1: Soft seal-espresso forehead flame leaving airy frosted #EDE7DF cream temples & ear-bases exposed
                    let flameCenter = projectHead3D(x: 0, y: -10.5, z: 25.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    ctx.saveGState()
                    ctx.translateBy(x: flameCenter.x, y: flameCenter.y)
                    ctx.scaleBy(x: maskScaleX * 0.76, y: maskScaleY * 1.05)
                    if let flameGrad = ragdollForeheadFlameGradient {
                        ctx.drawRadialGradient(
                            flameGrad,
                            startCenter: .zero, startRadius: 0,
                            endCenter: .zero, endRadius: 23.0,
                            options: [.drawsBeforeStartLocation]
                        )
                    }
                    ctx.restoreGState()

                    // Layer 2: Wide feathered outer seal-point mask softening smoothly into frosted cheek ruffs
                    let outerCenter = projectHead3D(x: 0, y: 1.8, z: 26.5, yawRad: yawRad, pitchRad: pitchRad).pt
                    ctx.saveGState()
                    ctx.translateBy(x: outerCenter.x, y: outerCenter.y)
                    ctx.scaleBy(x: maskScaleX * 1.26, y: maskScaleY * 0.86)
                    if let outerGrad = ragdollMaskOuterGradient {
                        ctx.drawRadialGradient(
                            outerGrad,
                            startCenter: .zero, startRadius: 0,
                            endCenter: .zero, endRadius: 31.5,
                            options: [.drawsBeforeStartLocation]
                        )
                    }
                    ctx.restoreGState()

                    // Layer 3: Velvety jet-charcoal nose & dark seal whisker pads (makes bright white whiskers pop!)
                    let coreCenter = projectHead3D(x: 0, y: 5.2, z: 27.5, yawRad: yawRad, pitchRad: pitchRad).pt
                    ctx.saveGState()
                    ctx.translateBy(x: coreCenter.x, y: coreCenter.y)
                    ctx.scaleBy(x: maskScaleX * 1.06, y: maskScaleY * 0.80)
                    if let coreGrad = ragdollMaskCoreGradient {
                        ctx.drawRadialGradient(
                            coreGrad,
                            startCenter: .zero, startRadius: 0,
                            endCenter: .zero, endRadius: 22.0,
                            options: [.drawsBeforeStartLocation]
                        )
                    }
                    ctx.restoreGState()

                    // Continuous Seal Mitted Chin-to-Chest Milky-Ivory Cloud Plume (strictly below mouth y = 15.8; ZERO brown neck gap, ZERO flat paper-bib shelf!)
                    let chinPt = projectHead3D(x: 0, y: 19.6, z: 26.2, yawRad: yawRad, pitchRad: pitchRad).pt
                    let chinRx: CGFloat = 11.4 * maskScaleX
                    let chinRy: CGFloat = 4.8 * maskScaleY
                    let plumeVis = max(0.0, 1.0 - max(0.0, (lieS - 0.35) / 0.40))
                    if plumeVis > 0.02 {
                        // Transform body-anchored cloud chest points into current head-local space so chin -> throat -> chest is 100% continuous!
                        func toHeadLocal(_ worldPt: CGPoint) -> CGPoint {
                            let dx = worldPt.x - headCenter.x
                            let dy = worldPt.y - headCenter.y
                            return CGPoint(x: dx * cH + dy * sH, y: -dx * sH + dy * cH)
                        }
                        let cTopL = CGPoint(x: chinPt.x - chinRx * 0.94, y: chinPt.y - 1.4)
                        let cTopR = CGPoint(x: chinPt.x + chinRx * 0.94, y: chinPt.y - 1.4)
                        let cTopCtrl = CGPoint(x: chinPt.x, y: chinPt.y - chinRy * 0.96)
                        let rFlankRaw = toHeadLocal(B(26.5, -36.0))
                        let lFlankRaw = toHeadLocal(B(-26.5, -36.0))
                        let rLobeRaw  = toHeadLocal(B(15.5, -21.5))
                        let midLobeRaw = toHeadLocal(B(0.0, -15.5))
                        let lLobeRaw  = toHeadLocal(B(-15.5, -21.5))
                        // Clamp chest lobe Y strictly below chinPt so extreme downward pitch never folds upward into cheeks!
                        let rFlank = CGPoint(x: rFlankRaw.x, y: max(rFlankRaw.y, chinPt.y + 12.0))
                        let lFlank = CGPoint(x: lFlankRaw.x, y: max(lFlankRaw.y, chinPt.y + 12.0))
                        let rLobe  = CGPoint(x: rLobeRaw.x,  y: max(rLobeRaw.y,  chinPt.y + 22.0))
                        let midLobe = CGPoint(x: midLobeRaw.x, y: max(midLobeRaw.y, chinPt.y + 26.5))
                        let lLobe  = CGPoint(x: lLobeRaw.x,  y: max(lLobeRaw.y,  chinPt.y + 22.0))

                        let plume = CGMutablePath()
                        plume.move(to: cTopL)
                        plume.addQuadCurve(to: cTopR, control: cTopCtrl)
                        plume.addCurve(
                            to: rFlank,
                            control1: CGPoint(x: cTopR.x + 5.5, y: cTopR.y + 5.5),
                            control2: CGPoint(x: rFlank.x + 1.5, y: (cTopR.y + rFlank.y) * 0.55)
                        )
                        plume.addQuadCurve(to: rLobe, control: CGPoint(x: rFlank.x - 1.2, y: rLobe.y - 1.0))
                        plume.addQuadCurve(to: midLobe, control: CGPoint(x: rLobe.x * 0.52, y: midLobe.y + 0.5))
                        plume.addQuadCurve(to: lLobe, control: CGPoint(x: lLobe.x * 0.52, y: midLobe.y + 0.5))
                        plume.addQuadCurve(to: lFlank, control: CGPoint(x: lFlank.x + 1.2, y: lLobe.y - 1.0))
                        plume.addCurve(
                            to: cTopL,
                            control1: CGPoint(x: lFlank.x - 1.5, y: (cTopL.y + lFlank.y) * 0.55),
                            control2: CGPoint(x: cTopL.x - 5.5, y: cTopL.y + 5.5)
                        )
                        plume.closeSubpath()

                        RGBA.hex(0xF6F1E8, 0.98 * plumeVis).setFill(in: ctx)
                        ctx.addPath(plume)
                        ctx.fillPath()

                        // Soft bottom cloud-scallop whisper & 3 vertical silky fur lines (zero harsh top bar!)
                        RGBA.hex(0xCBBBA8, 0.36 * plumeVis).setStroke(in: ctx)
                        ctx.setLineWidth(1.0)
                        ctx.setLineCap(.round)
                        ctx.move(to: rFlank)
                        ctx.addQuadCurve(to: rLobe, control: CGPoint(x: rFlank.x - 1.2, y: rLobe.y - 1.0))
                        ctx.addQuadCurve(to: midLobe, control: CGPoint(x: rLobe.x * 0.52, y: midLobe.y + 0.5))
                        ctx.addQuadCurve(to: lLobe, control: CGPoint(x: lLobe.x * 0.52, y: midLobe.y + 0.5))
                        ctx.addQuadCurve(to: lFlank, control: CGPoint(x: lFlank.x + 1.2, y: lLobe.y - 1.0))
                        ctx.strokePath()

                        RGBA.hex(0xDDD3C5, 0.40 * plumeVis).setStroke(in: ctx)
                        ctx.setLineWidth(0.95)
                        for (wf, bend): (CGFloat, CGFloat) in [(-0.42, -1.6), (0.0, 0.0), (0.42, 1.6)] {
                            let syW = chinPt.y + 10.5
                            let eyW = midLobe.y - 4.0 - abs(wf) * 4.0
                            let sxW = chinPt.x + wf * 24.0
                            let exW = midLobe.x + wf * 34.0
                            ctx.move(to: CGPoint(x: sxW, y: syW))
                            ctx.addQuadCurve(to: CGPoint(x: exW, y: eyW), control: CGPoint(x: (sxW + exW) * 0.5 + bend, y: (syW + eyW) * 0.5))
                        }
                        ctx.strokePath()
                    }
                    // Always preserve compact warm-ivory chin cushion (even during curled deep sleep)
                    RGBA.hex(0xF6F1E8, 0.97).setFill(in: ctx)
                    ctx.fillEllipse(in: CGRect(x: chinPt.x - chinRx, y: chinPt.y - chinRy, width: chinRx * 2.0, height: chinRy * 2.0))

                    ctx.restoreGState()
                }
                if snackPuff > 0.05 {
                    // Extra plush cheek-pouch fullness across all coats when stuffing fish treats in cheeks!
                    let pouchCol: RGBA
                    switch coat {
                    case .chinchillaYige:
                        pouchCol = RGBA.hex(0xFFFFFF, 0.94 * snackPuff)
                    case .goldenDatou:
                        pouchCol = RGBA.hex(0xFBF8F1, 0.92 * snackPuff)
                    case .ragdollTagore:
                        pouchCol = RGBA.hex(0xF4EEE5, 0.90 * snackPuff)
                    case .exoticMimi:
                        pouchCol = RGBA.hex(0xF2E5D2, 0.86 * snackPuff)
                    case .devonRex:
                        pouchCol = RGBA.hex(0xFAF6F0, 0.88 * snackPuff)
                    case .classicBlack:
                        pouchCol = RGBA.hex(0x23252A, 0.88 * snackPuff)
                    default:
                        pouchCol = RGBA.hex(0xF8F7F3, 0.90 * snackPuff)
                    }
                    pouchCol.setFill(in: ctx)
                    let pouchBaseX = baseCheekHalfW * 0.80
                    for sign: CGFloat in [-1, 1] {
                        let pouchPt = H(sign * (pouchBaseX + cheekPuffExpand * 0.55), 17.5)
                        let rxP: CGFloat = 12.2 + cheekPuffExpand * 0.55
                        let ryP: CGFloat = 9.8 + snackPuff * 1.5
                        ctx.fillEllipse(in: CGRect(x: pouchPt.x - rxP, y: pouchPt.y - ryP, width: rxP * 2, height: ryP * 2))
                    }
                }
                ctx.restoreGState()
            }
            if !patterned(coat) && snackPuff > 0.05 {
                // Classic Black (unpatterned) subtle plush lower-cheek fullness while munching fish treats!
                ctx.saveGState()
                ctx.addPath(path)
                ctx.clip()
                RGBA.hex(0x23252A, 0.86 * snackPuff).setFill(in: ctx)
                let pouchBaseX = baseCheekHalfW * 0.80
                for sign: CGFloat in [-1, 1] {
                    let pouchPt = H(sign * (pouchBaseX + cheekPuffExpand * 0.55), 17.5)
                    let rxP: CGFloat = 12.0 + cheekPuffExpand * 0.55
                    let ryP: CGFloat = 9.6 + snackPuff * 1.4
                    ctx.fillEllipse(in: CGRect(x: pouchPt.x - rxP, y: pouchPt.y - ryP, width: rxP * 2, height: ryP * 2))
                }
                ctx.restoreGState()
            }
        } else {
            // Siamese warm oat-milk cream gradient + soft toasted back shading + 2.5D rotating seal-point face mask!
            ctx.addPath(path)
            ctx.clip()

            if let grad = siameseBodyGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: seatX, y: headCenter.y - 34),
                    end: CGPoint(x: seatX, y: seatY + 18),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            }

            // Soft toasted ear-base blend at top crown so espresso ears melt organically into cream head
            let yawRad = yaw * 0.50
            let pitchRad = pitch * 0.36
            ctx.saveGState()
            ctx.translateBy(x: headCenter.x, y: headCenter.y)
            ctx.rotate(by: hTilt)

            // 2.5D Rotating Seal-Point "挖煤" Face Mask (layered soft mocha halo + velvety seal-brown muzzle!)
            let maskCenter = projectHead3D(x: 0, y: 3.0, z: 27.0, yawRad: yawRad, pitchRad: pitchRad).pt
            let maskScaleX = max(0.76, cos(yawRad * 0.7))
            let maskScaleY = max(0.82, cos(pitchRad * 0.7))

            // Layer 1: Soft wide eye-and-cheek mocha mask halo (startRadius: 0 so there is NEVER a center hole!)
            ctx.saveGState()
            ctx.translateBy(x: maskCenter.x, y: maskCenter.y)
            ctx.scaleBy(x: maskScaleX * 1.24, y: maskScaleY * 0.88)
            if let maskGrad = siameseMaskGradient {
                ctx.drawRadialGradient(
                    maskGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 31.5,
                    options: [.drawsBeforeStartLocation]
                )
            }
            ctx.restoreGState()

            // Layer 2: Soft warm cocoa muzzle depth below eyes
            let muzzleCenter = projectHead3D(x: 0, y: 7.5, z: 28.0, yawRad: yawRad, pitchRad: pitchRad).pt
            ctx.saveGState()
            ctx.translateBy(x: muzzleCenter.x, y: muzzleCenter.y)
            ctx.scaleBy(x: maskScaleX * 1.04, y: maskScaleY * 0.76)
            if let muzGrad = siameseMuzzleGradient {
                ctx.drawRadialGradient(
                    muzGrad,
                    startCenter: .zero, startRadius: 0,
                    endCenter: .zero, endRadius: 19.5,
                    options: [.drawsBeforeStartLocation]
                )
            }
            ctx.restoreGState()
            if snackPuff > 0.05 {
                // Warm toasted oat-cream cheek-pouch fullness for Siamese during .snackMunch!
                RGBA.hex(0xE8D9C4, 0.82 * snackPuff).setFill(in: ctx)
                let pouchBaseX = baseCheekHalfW * 0.80
                for sign: CGFloat in [-1, 1] {
                    let pouchX = sign * (pouchBaseX + cheekPuffExpand * 0.55)
                    let rxP: CGFloat = 11.8 + cheekPuffExpand * 0.50
                    let ryP: CGFloat = 9.4 + snackPuff * 1.4
                    ctx.fillEllipse(in: CGRect(x: pouchX - rxP, y: 17.5 - ryP, width: rxP * 2, height: ryP * 2))
                }
            }
            ctx.restoreGState()
        }
        ctx.restoreGState()

        // Ultra-soft plush rim on light, golden, pewter, seal-point, bicolor & Devon Rex bodies so they read crisply on bright desktops
        if coat == .siamese || coat == .silverShaded || coat == .silverWuhua || coat == .exoticMimi || isYige || isDobby || isDatou || isTagore || isGougou || isDevon {
            ctx.saveGState()
            let rimCol: RGBA
            switch coat {
            case .siamese:        rimCol = siameseOutlineRGBA
            case .exoticMimi:     rimCol = RGBA.hex(0x4A3C2F, 0.44)
            case .silverWuhua:    rimCol = RGBA.hex(0x9EA4AE, 0.46)
            case .chinchillaYige: rimCol = RGBA.hex(0xB4BECC, 0.46)
            case .munchkinDobby:  rimCol = RGBA.hex(0x968F85, 0.44)
            case .goldenDatou:    rimCol = RGBA.hex(0x8D7050, 0.46)
            case .ragdollTagore:  rimCol = RGBA.hex(0x463326, 0.48)
            case .blueWhiteGougou: rimCol = RGBA.hex(0x4E545F, 0.50)
            case .devonRex:        rimCol = RGBA.hex(0x9E9288, 0.46)
            default:              rimCol = RGBA.hex(0x888F98, 0.45)
            }
            rimCol.setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(path)
            ctx.strokePath()
            ctx.restoreGState()
        }

        // Signature Devon Rex Curly/Wavy Lambskin Silhouette Scallops, Crown Micro-Curls & Ear-Base Micro-Ringlets!
        if isDevon {
            ctx.saveGState()
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)

            // 1. 4 gentle connected lambskin silhouette scallops (outward amp = 1.6pt) along B(±(hipHalfW - 0.5), y) for y = -38..-2
            let outAmp: CGFloat = 1.6 * (1.0 - lieS * 0.55)
            if outAmp > 0.25 {
                let scallopYs: [CGFloat] = [-38.0, -29.0, -20.0, -11.0, -2.0]
                for sign: CGFloat in [-1, 1] {
                    let baseX = sign * (hipHalfW - 0.5)
                    let scFill = CGMutablePath()
                    scFill.move(to: B(baseX - sign * 2.2, scallopYs[0]))
                    scFill.addLine(to: B(baseX, scallopYs[0]))
                    for idx in 0..<(scallopYs.count - 1) {
                        let y0 = scallopYs[idx]
                        let y1 = scallopYs[idx + 1]
                        scFill.addQuadCurve(
                            to: B(baseX, y1),
                            control: B(baseX + sign * (outAmp * 2.0), (y0 + y1) * 0.5)
                        )
                    }
                    scFill.addLine(to: B(baseX - sign * 2.2, scallopYs[scallopYs.count - 1]))
                    scFill.closeSubpath()
                    RGBA.hex(0xF5F1EA, 0.98).setFill(in: ctx)
                    ctx.addPath(scFill)
                    ctx.fillPath()

                    let scEdge = CGMutablePath()
                    scEdge.move(to: B(baseX, scallopYs[0]))
                    for idx in 0..<(scallopYs.count - 1) {
                        let y0 = scallopYs[idx]
                        let y1 = scallopYs[idx + 1]
                        scEdge.addQuadCurve(
                            to: B(baseX, y1),
                            control: B(baseX + sign * (outAmp * 2.0), (y0 + y1) * 0.5)
                        )
                    }
                    RGBA.hex(0x9E9288, 0.44).setStroke(in: ctx)
                    ctx.setLineWidth(1.0)
                    ctx.addPath(scEdge)
                    ctx.strokePath()
                }
            }

            // 2. 5 low rounded crown micro-curl scallops (height = 2.3pt, halfW = 3.5pt) synced in 3D yaw with crown patches (hide center 3 when wearing a hat!)
            let hasHat = (physics.assignedHat != .none)
            let yawRadC = yaw * 0.50
            let cyC = cos(yawRadC), syC = sin(yawRadC)
            let crownCurls: [(lx: CGFloat, rgb: Int, rimRGB: Int, isCenter3: Bool)] = [
                (-16.5, 0x4E3624, 0x3B2618, false),
                ( -9.5, 0x4E3624, 0x3B2618, true),
                ( -0.3, 0xF8F5EF, 0x9E9288, true),
                (  9.5, 0x4E3624, 0x3B2618, true),
                ( 17.5, 0x4E3624, 0x3B2618, false)
            ]
            for cc in crownCurls {
                if hasHat && cc.isCenter3 { continue }
                let cx = cc.lx * cyC + 27.5 * syC
                let edgeFade = max(0.0, min(1.0, (21.0 - abs(cx)) / 4.0))
                if edgeFade <= 0.05 { continue }
                let baseY = crownBaseY + crownDrop + (abs(cx) * abs(cx)) * 0.010 + 0.9
                let halfW: CGFloat = 3.5 * (0.75 + 0.25 * edgeFade)
                let height: CGFloat = 2.3 * edgeFade
                let pL = H(cx - halfW, baseY + 0.6)
                let pR = H(cx + halfW, baseY + 0.6)
                let cL = H(cx - halfW * 0.58, baseY - height * 1.25)
                let cR = H(cx + halfW * 0.58, baseY - height * 1.25)

                let curlFill = CGMutablePath()
                curlFill.move(to: pL)
                curlFill.addCurve(to: pR, control1: cL, control2: cR)
                curlFill.closeSubpath()
                RGBA.hex(cc.rgb, 0.98).setFill(in: ctx)
                ctx.addPath(curlFill)
                ctx.fillPath()

                let curlEdge = CGMutablePath()
                curlEdge.move(to: pL)
                curlEdge.addCurve(to: pR, control1: cL, control2: cR)
                RGBA.hex(cc.rimRGB, 0.46).setStroke(in: ctx)
                ctx.setLineWidth(0.88)
                ctx.addPath(curlEdge)
                ctx.strokePath()
            }

            // 3. 2 tiny ear-base micro-ringlets (r = 2.4pt) under each outer ear base at H(±40.2, 2.2) & H(±38.8, 5.8)
            for sign: CGFloat in [-1, 1] {
                for (rxC, ryC): (CGFloat, CGFloat) in [(40.2, 2.2), (38.8, 5.8)] {
                    let pt = H(sign * rxC + cheekShift * 0.35, ryC)
                    let r: CGFloat = 2.4
                    let rect = CGRect(x: pt.x - r, y: pt.y - r, width: r * 2.0, height: r * 2.0)
                    RGBA.hex(0xF7F3EE, 0.98).setFill(in: ctx)
                    ctx.fillEllipse(in: rect)
                    RGBA.hex(0xB8ABA0, 0.52).setStroke(in: ctx)
                    ctx.setLineWidth(0.90)
                    ctx.strokeEllipse(in: rect)
                }
            }
            ctx.restoreGState()
        }

        // Dedicated Longhair Fur Architecture (Parts 1, 3, 4) for Chinchilla Yige & Ragdoll Tagore!
        // Drawn unclipped over the smooth pill contour so roots melt seamlessly and outer silhouette reads as real fluffy longhair!
        if isYige || isTagore {
            ctx.saveGState()
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)

            // Part 1 — Silky Center-Parted Crown Loft + Backlit Downy Halo (zero vertical spiky triangles!)
            let hasHat = (physics.assignedHat != .none)
            drawLonghairCrownLoft(
                in: ctx,
                isYige: isYige,
                hasHat: hasHat,
                crownY: crownBaseY + crownDrop,
                shiftX: cheekShift * 0.25,
                curveCoeff: 0.0085,
                mapPoint: { H($0, $1) }
            )

            // Part 3a — Outer Shoulder & Hip Flank Fur Locks (soft plush waves on Yige & low-relief waves on Tagore!)
            let flankAlpha = max(0.0, 1.0 - max(0.0, (lieS - 0.55) / 0.35))
            if flankAlpha > 0.02 {
                let flankLocks: [(y: CGFloat, halfW: CGFloat, reach: CGFloat, drop: CGFloat, tagoreRGB: Int)] = isYige
                    ? [
                        (-46.0, hipHalfW - 2.2, 5.8, 8.2, 0xFFFFFF),
                        (-30.0, hipHalfW - 0.4, 6.8, 8.8, 0xF5F8FC),
                        (-14.0, hipHalfW,       6.4, 8.6, 0xFFFFFF),
                        (  2.0, botOuterW - 2.4, 5.2, 7.6, 0xF5F8FC)
                    ]
                    : [
                        (-38.0, hipHalfW - 1.4, 3.2, 9.5, 0xAF967F),
                        (-21.0, hipHalfW - 0.4, 3.8, 9.8, 0x7A604D),
                        ( -5.0, botOuterW - 1.2, 3.0, 8.8, 0x553E30)
                    ]
                for sign: CGFloat in [-1, 1] {
                    for (idx, fl) in flankLocks.enumerated() {
                        let pTop = B(sign * (fl.halfW - 4.5), fl.y - 5.2)
                        let pTip = B(sign * (fl.halfW + fl.reach), fl.y + fl.drop)
                        let pBot = B(sign * (fl.halfW - 4.0), fl.y + fl.drop + 2.8)
                        let cTop = B(sign * (fl.halfW + fl.reach * 0.58), fl.y - 1.2)
                        let cBot = B(sign * (fl.halfW + fl.reach * 0.34), fl.y + fl.drop + 2.6)

                        let lockFill = CGMutablePath()
                        lockFill.move(to: pTop)
                        lockFill.addQuadCurve(to: pTip, control: cTop)
                        lockFill.addQuadCurve(to: pBot, control: cBot)
                        lockFill.closeSubpath()

                        if isYige {
                            (idx % 2 == 0 ? RGBA.hex(0xFFFFFF, 0.98 * flankAlpha) : RGBA.hex(0xF5F8FC, 0.98 * flankAlpha)).setFill(in: ctx)
                        } else {
                            RGBA.hex(fl.tagoreRGB, 0.96 * flankAlpha).setFill(in: ctx)
                        }
                        ctx.addPath(lockFill)
                        ctx.fillPath()

                        let lockEdge = CGMutablePath()
                        lockEdge.move(to: pTop)
                        lockEdge.addQuadCurve(to: pTip, control: cTop)
                        lockEdge.addQuadCurve(to: pBot, control: cBot)
                        (isYige ? RGBA.hex(0xB4BECC, 0.28 * flankAlpha) : RGBA.hex(0x9A8470, 0.32 * flankAlpha)).setStroke(in: ctx)
                        ctx.setLineWidth(0.85)
                        ctx.addPath(lockEdge)
                        ctx.strokePath()
                    }
                }
            }

            // Part 3b — Sweeping Cheek Ruffs (soft plush Persian puffs on Yige; rounded Ragdoll cheek sweeps on Tagore!)
            let cheekLocks: [(yTop: CGFloat, yTip: CGFloat, yBot: CGFloat, reach: CGFloat)] = isYige
                ? [
                    (-2.0,  5.2, 10.6,  8.6),
                    ( 3.8, 12.2, 17.8, 11.2),
                    (10.2, 19.0, 24.0,  9.8),
                    (16.6, 25.4, 28.4,  7.8)
                ]
                : [
                    (-1.0,  5.8, 11.8, 6.2),
                    ( 5.5, 13.0, 19.0, 7.8),
                    (12.5, 19.5, 24.0, 5.8)
                ]
            for sign: CGFloat in [-1, 1] {
                let edgeX = sign * cheekHalfW + cheekShift * 0.4
                let puffBoost = cheekPuffExpand * 0.45

                for (idx, cl) in cheekLocks.enumerated() {
                    let outReach = cl.reach + puffBoost
                    let pTop = H(edgeX - sign * 5.2, cl.yTop)
                    let pTip = H(edgeX + sign * outReach, cl.yTip)
                    let pBot = H(edgeX - sign * 4.4, cl.yBot)
                    let cTop = H(edgeX + sign * (outReach * 0.56), cl.yTop + 2.0)
                    let cBot = H(edgeX + sign * (outReach * 0.35), cl.yBot + 1.2)

                    let lockFill = CGMutablePath()
                    lockFill.move(to: pTop)
                    lockFill.addQuadCurve(to: pTip, control: cTop)
                    lockFill.addQuadCurve(to: pBot, control: cBot)
                    lockFill.closeSubpath()

                    if isYige {
                        (idx % 2 == 0 ? RGBA.hex(0xFFFFFF, 0.99) : RGBA.hex(0xF5F8FC, 0.99)).setFill(in: ctx)
                    } else {
                        (idx % 2 == 0 ? RGBA.hex(0xE8DFD3, 0.97) : RGBA.hex(0xDFD3C3, 0.97)).setFill(in: ctx)
                    }
                    ctx.addPath(lockFill)
                    ctx.fillPath()

                    let lockEdge = CGMutablePath()
                    lockEdge.move(to: pTop)
                    lockEdge.addQuadCurve(to: pTip, control: cTop)
                    lockEdge.addQuadCurve(to: pBot, control: cBot)
                    (isYige ? RGBA.hex(0xB4BECC, 0.28) : RGBA.hex(0xA6927E, 0.30)).setStroke(in: ctx)
                    ctx.setLineWidth(0.85)
                    ctx.addPath(lockEdge)
                    ctx.strokePath()
                }
            }

            ctx.restoreGState()

            // Part 4 — Multi-Tiered Voluminous Lion's Mane / Chest Frill (Chinchilla Yige only; Tagore uses continuous Chin-to-Chest Cloud Plume!)
            if isYige {
                drawLonghairChestMane(
                    in: ctx,
                    seatX: seatX,
                    seatY: seatY,
                    headCenter: headCenter,
                    physics: physics,
                    coat: coat,
                    upperFringeOnly: false
                )
            }
        }

        // Tucked hind paws / haunches peeking softly along bottom edge (Tagore uses walnut-seal haunches so only his 2 front white mittens read prominently!)
        ctx.saveGState()
        ctx.translateBy(x: seatX, y: seatY)
        ctx.rotate(by: bTilt)
        ctx.scaleBy(x: sx, y: sy)
        (isTagore ? RGBA.hex(0x4E382A) : ((isSlim || isNaonao) ? limbRGBA(coat) : pawRGBA(coat))).setFill(in: ctx)

        let leftHindX: CGFloat = isDevon ? -30.5 : (isDatou ? -44.0 : (isChubby ? -41.0 : (isExotic ? -37.2 : (isYige ? -39.5 : (isTagore ? -38.5 : (isDobby ? -36.0 : (isGougou ? -35.5 : (isSlim ? -31.5 : (isNaonao ? -35.0 : (isSiamese ? -31.0 : -35.0))))))))))
        let hindW: CGFloat = isDevon ? 13.6 : (isExotic ? 17.6 : (isDatou ? 19.6 : (isYige ? 18.8 : (isChubby ? 18.5 : (isTagore ? 17.6 : (isDobby ? 16.2 : (isGougou ? 15.8 : (isNaonao ? 13.4 : (isSlim ? 14.0 : (isSiamese ? 15.5 : 17.0))))))))))
        let rightHindX: CGFloat = isDevon ? 16.9 : (isDatou ? 24.4 : (isChubby ? 22.5 : (isExotic ? 19.6 : (isYige ? 20.7 : (isTagore ? 20.9 : (isDobby ? 19.8 : (isGougou ? 19.7 : (isSlim ? 17.5 : (isNaonao ? 21.6 : (isSiamese ? 15.5 : 18.0))))))))))
        let leftHindY: CGFloat = isDobby ? 4.5 : (isSiamese ? 3.5 : 3.0)
        let leftHindH: CGFloat = isDobby ? 9.2 : (isSiamese ? 12.0 : 11.0)
        let rightHindY: CGFloat = isDobby ? 4.5 : ((coat == .classicBlack || isSiamese) ? 4.5 : 3.0)
        let rightHindH: CGFloat = isDobby ? 9.2 : ((coat == .classicBlack || isSiamese) ? 12.5 : 11.0)

        ctx.fillEllipse(in: CGRect(x: leftHindX, y: leftHindY, width: hindW, height: leftHindH))
        if physics.hindFootActive.value < 0.35 {
            ctx.fillEllipse(in: CGRect(x: rightHindX, y: rightHindY, width: hindW, height: rightHindH))
        }
        if isGougou || isDevon {
            (isDevon ? RGBA.hex(0x9E9288, 0.46) : RGBA.hex(0x8D94A0, 0.50)).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.strokeEllipse(in: CGRect(x: leftHindX, y: leftHindY, width: hindW, height: leftHindH))
            if physics.hindFootActive.value < 0.35 {
                ctx.strokeEllipse(in: CGRect(x: rightHindX, y: rightHindY, width: hindW, height: rightHindH))
            }
        }
        if isNaonao {
            // Dainty snow-white French-tip toes along the bottom edge of Naonao's golden-brown tucked hind paws!
            pawRGBA(coat).setFill(in: ctx)
            ctx.saveGState()
            ctx.addEllipse(in: CGRect(x: leftHindX, y: leftHindY, width: hindW, height: leftHindH))
            ctx.clip()
            ctx.fillEllipse(in: CGRect(x: leftHindX + 1.5, y: leftHindY + leftHindH * 0.56, width: hindW - 3.0, height: leftHindH * 0.65))
            ctx.restoreGState()
            if physics.hindFootActive.value < 0.35 {
                ctx.saveGState()
                ctx.addEllipse(in: CGRect(x: rightHindX, y: rightHindY, width: hindW, height: rightHindH))
                ctx.clip()
                ctx.fillEllipse(in: CGRect(x: rightHindX + 1.5, y: rightHindY + rightHindH * 0.56, width: hindW - 3.0, height: rightHindH * 0.65))
                ctx.restoreGState()
            }
        } else if isExotic || isDatou {
            // Subtle dark toe-cleft lines on Mimi's sandy-tan & Datou's golden bear-paw tucked hind paws!
            (isDatou ? RGBA.hex(0x4A3C2F, 0.72) : RGBA.hex(0x2B231D, 0.68)).setStroke(in: ctx)
            ctx.setLineWidth(1.1)
            ctx.setLineCap(.round)
            for dx: CGFloat in [-2.6, 2.6] {
                let lx = leftHindX + hindW * 0.5 + dx
                ctx.move(to: CGPoint(x: lx, y: leftHindY + 5.2))
                ctx.addLine(to: CGPoint(x: lx, y: leftHindY + leftHindH - 0.6))
                if physics.hindFootActive.value < 0.35 {
                    let rxH = rightHindX + hindW * 0.5 + dx
                    ctx.move(to: CGPoint(x: rxH, y: rightHindY + 5.2))
                    ctx.addLine(to: CGPoint(x: rxH, y: rightHindY + rightHindH - 0.6))
                }
            }
            ctx.strokePath()
        }

        // Subtle bottom rim highlights on tucked haunches
        if coat != .classicBlack {
            let rimRGBA = (coat == .siamese) ? siameseCreamRGBA.withAlpha(0.55) : creaseRGBA(coat).withAlpha(0.58)
            rimRGBA.setStroke(in: ctx)
            ctx.setLineWidth(1.3)
            ctx.setLineCap(.round)
            ctx.addArc(center: CGPoint(x: leftHindX + hindW * 0.5, y: leftHindY + leftHindH * 0.5), radius: 7.5, startAngle: 0.25, endAngle: .pi - 0.25, clockwise: false)
            ctx.strokePath()
            if physics.hindFootActive.value < 0.35 {
                ctx.addArc(center: CGPoint(x: rightHindX + hindW * 0.5, y: rightHindY + rightHindH * 0.5), radius: 7.5, startAngle: 0.25, endAngle: .pi - 0.25, clockwise: false)
                ctx.strokePath()
            }
        }
        ctx.restoreGState()
    }

    /// Part 1 of Longhair Fur Architecture (Redesigned): Silky center-parted rounded crown loft + soft backlit downy halo
    /// + 2 tangential guard-hair wisps hugging the skull dome (authentic Chinchilla Persian & Ragdoll plushness — ZERO vertical spikes!).
    static func drawLonghairCrownLoft(
        in ctx: CGContext,
        isYige: Bool,
        hasHat: Bool,
        crownY: CGFloat,
        shiftX: CGFloat,
        curveCoeff: CGFloat,
        mapPoint: (CGFloat, CGFloat) -> CGPoint
    ) {
        func domeY(_ lx: CGFloat) -> CGFloat {
            crownY + (lx * lx) * curveCoeff
        }
        func P(_ lx: CGFloat, _ ly: CGFloat) -> CGPoint {
            mapPoint(lx + shiftX, ly)
        }

        let fillCol: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.96) : RGBA.hex(0xEDE5DA, 0.95)
        let flowCol: RGBA = isYige ? RGBA.hex(0xB8C2D0, 0.24) : RGBA.hex(0xA6927E, 0.22)
        let haloCol: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.28) : RGBA.hex(0xEAE0D3, 0.26)
        let strandCol: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.36) : RGBA.hex(0xEAE1D5, 0.34)
        let innerRise: CGFloat = isYige ? 2.0 : 1.6
        let outerRise: CGFloat = (isYige ? 1.4 : 1.2) * (hasHat ? 0.75 : 1.0)

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        // Layer A: Soft backlit downy fur halo hugging the rounded crown dome (eliminates razor vector edge on dark wallpapers)
        if !hasHat {
            let halo = CGMutablePath()
            let steps = 16
            for i in 0...steps {
                let lx = -21.0 + 42.0 * (CGFloat(i) / CGFloat(steps))
                let pt = P(lx, domeY(lx) - 0.6)
                if i == 0 { halo.move(to: pt) } else { halo.addLine(to: pt) }
            }
            haloCol.setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            ctx.addPath(halo)
            ctx.strokePath()
        }

        // Layer B: Low-profile center-parted overlapping fur cushions sweeping tangentially toward both ear roots
        for sign: CGFloat in [-1.0, 1.0] {
            // Outer temple bridge (remains softly visible beside small hats)
            let oStart = P(sign * 10.5, domeY(10.5) + 1.0)
            let oEnd   = P(sign * 22.5, domeY(22.5) + 1.2)
            let oC1    = P(sign * 14.2, domeY(14.2) - outerRise)
            let oC2    = P(sign * 19.2, domeY(19.2) - outerRise * 0.75)

            let outerPillow = CGMutablePath()
            outerPillow.move(to: oStart)
            outerPillow.addCurve(to: oEnd, control1: oC1, control2: oC2)
            outerPillow.addLine(to: P(sign * 21.5, domeY(21.5) + 3.0))
            outerPillow.addLine(to: P(sign * 11.0, domeY(11.0) + 2.8))
            outerPillow.closeSubpath()
            fillCol.setFill(in: ctx)
            ctx.addPath(outerPillow)
            ctx.fillPath()

            flowCol.setStroke(in: ctx)
            ctx.setLineWidth(0.80)
            ctx.move(to: oStart)
            ctx.addCurve(to: oEnd, control1: oC1, control2: oC2)
            ctx.strokePath()

            if !hasHat {
                // Inner center-parted silky loft pillow
                let iStart = P(sign * 1.0, domeY(1.0) + 0.6)
                let iEnd   = P(sign * 15.5, domeY(15.5) + 1.2)
                let iC1    = P(sign * 5.2, domeY(5.2) - innerRise * 1.15)
                let iC2    = P(sign * 11.2, domeY(11.2) - innerRise * 0.90)

                let innerPillow = CGMutablePath()
                innerPillow.move(to: iStart)
                innerPillow.addCurve(to: iEnd, control1: iC1, control2: iC2)
                innerPillow.addLine(to: P(sign * 14.5, domeY(14.5) + 3.0))
                innerPillow.addLine(to: P(sign * 1.2, domeY(1.2) + 2.6))
                innerPillow.closeSubpath()
                fillCol.setFill(in: ctx)
                ctx.addPath(innerPillow)
                ctx.fillPath()

                flowCol.setStroke(in: ctx)
                ctx.setLineWidth(0.80)
                ctx.move(to: iStart)
                ctx.addCurve(to: iEnd, control1: iC1, control2: iC2)
                ctx.strokePath()

                // Layer C: 1 whisper-fine tangential guard-hair strand skimming parallel to the crown dome per side
                strandCol.setStroke(in: ctx)
                ctx.setLineWidth(0.75)
                ctx.move(to: P(sign * 5.0, domeY(5.0) - 0.3))
                ctx.addQuadCurve(
                    to: P(sign * 17.5, domeY(17.5) + 0.6),
                    control: P(sign * 12.2, domeY(12.2) - (innerRise + 0.9))
                )
                ctx.strokePath()
            }
        }
        ctx.restoreGState()
    }

    /// Part 4 of Longhair Fur Architecture: 2-tier voluminous lion's mane / chest frill for Chinchilla Yige & Ragdoll Tagore.
    /// Top rim is strictly anchored at chin bottom in head space (`H(x, 24.5 + abs(x)*0.08)`) and fades to 0 by `lieS = 0.50`,
    /// making face/cheek clipping mathematically impossible in every head pose, sleep curl, and wake transition!
    private static func drawLonghairChestMane(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        headCenter: CGPoint,
        physics: CatPhysics,
        coat: CatCoatTheme,
        upperFringeOnly: Bool = false
    ) {
        let lie = max(0.0, min(1.0, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        var maneAlpha: CGFloat
        if upperFringeOnly {
            maneAlpha = max(0.0, 1.0 - max(0.0, (lieS - 0.14) / 0.21))
            if physics.isSoloPlaying && physics.soloPlayKind == .snackMunch {
                maneAlpha *= 0.35
            }
        } else {
            maneAlpha = max(0.0, 1.0 - max(0.0, (lieS - 0.16) / 0.34))
        }
        guard maneAlpha > 0.01 else { return }

        let isYige = (coat == .chinchillaYige)
        let hTilt = physics.headTilt.value
        let cH = cos(hTilt), sH = sin(hTilt)
        func H(_ lx: CGFloat, _ ly: CGFloat) -> CGPoint {
            CGPoint(
                x: headCenter.x + lx * cH - ly * sH,
                y: headCenter.y + lx * sH + ly * cH
            )
        }

        let bTilt = physics.bodyTilt.value
        let cB = cos(bTilt), sB = sin(bTilt)
        let sy = physics.bodySquash.value * (1.0 - lieS * 0.42)
        let sx = (1.0 + (1.0 - physics.bodySquash.value) * 0.55) * (1.0 + lieS * 0.03)
        func B(_ lx: CGFloat, _ ly: CGFloat) -> CGPoint {
            let rx = lx * sx
            let ry = ly * sy
            return CGPoint(
                x: seatX + rx * cB - ry * sB,
                y: seatY + rx * sB + ry * cB
            )
        }

        // Head-space jaw anchor: Yige hugs chin closely; Tagore uses a lower, gently U-curved arch
        // (center y = 26.5 -> outer y = 30.5) so the white mane flows softly beneath his compact white chin & feathered dark cheeks!
        func jawTopY(_ lx: CGFloat) -> CGFloat {
            if isYige {
                return 24.5 + abs(lx) * 0.08
            } else {
                let u = min(1.0, abs(lx) / 34.0)
                return 26.5 + u * u * 4.0
            }
        }

        // Clamp every cascading tip strictly below its head-space jaw anchor so downward head pitch never inverts fur into the face
        func safeDrop(_ target: CGPoint, anchorX: CGFloat, minDrop: CGFloat) -> CGPoint {
            let jaw = H(anchorX, jawTopY(anchorX))
            return CGPoint(x: target.x, y: max(target.y, jaw.y + minDrop))
        }

        let fillCol: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.98 * maneAlpha) : RGBA.hex(0xFAF8F4, 0.98 * maneAlpha)
        let edgeCol: RGBA = isYige ? RGBA.hex(0xC5CEDB, 0.58 * maneAlpha) : RGBA.hex(0xD6CEC3, 0.58 * maneAlpha)
        let wispCol: RGBA = isYige ? RGBA.hex(0xCFD8E4, 0.48 * maneAlpha) : RGBA.hex(0xDDD6CC, 0.48 * maneAlpha)

        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        // Tier 1: Lower cascading lion's mane — 7 lush pointed feathered fur locks fanning across x = -41..+41
        if !upperFringeOnly {
            let topL = H(-34.0, jawTopY(-34.0))
            let topCtrl = H(0.0, isYige ? 24.5 : 22.5) // Bezier midpoint at x=0 hits 26.5 on Tagore, curving smoothly down to 30.5 at ±34!
            let topR = H(34.0, jawTopY(34.0))

            // 7 lock tips fanning across chest (seatY - 52 down to seatY - 14) with tucked valleys between them
            let tipSpecs: [(tx: CGFloat, ty: CGFloat, vx: CGFloat, vy: CGFloat)] = [
                ( 36.0, -40.0,  29.5, -43.5),
                ( 24.0, -29.5,  17.5, -34.0),
                ( 12.0, -20.5,   6.0, -26.5),
                (  0.0, -14.5,  -6.0, -26.5),
                (-12.0, -20.5, -17.5, -34.0),
                (-24.0, -29.5, -29.5, -43.5),
                (-36.0, -40.0, -40.5, -51.0)
            ]

            let lowerPath = CGMutablePath()
            let lowerRim = CGMutablePath()

            let startEdgeR = safeDrop(B(40.5, -51.0), anchorX: 34.0, minDrop: 6.5)
            lowerPath.move(to: topL)
            lowerPath.addQuadCurve(to: topR, control: topCtrl)
            lowerPath.addQuadCurve(to: startEdgeR, control: safeDrop(B(39.0, -58.0), anchorX: 34.0, minDrop: 3.0))
            lowerRim.move(to: startEdgeR)

            var prevPt = startEdgeR
            for spec in tipSpecs {
                let anchorX = max(-34.0, min(34.0, spec.tx * 0.85))
                let tipPt = safeDrop(B(spec.tx, spec.ty), anchorX: anchorX, minDrop: 14.0)
                let valleyPt = safeDrop(B(spec.vx, spec.vy), anchorX: max(-34.0, min(34.0, spec.vx * 0.85)), minDrop: 9.0)
                let ctrlToTip = CGPoint(x: (prevPt.x + tipPt.x) * 0.5 + (spec.tx >= 0 ? 1.8 : -1.8), y: (prevPt.y + tipPt.y) * 0.5 + 2.0)
                let ctrlToVal = CGPoint(x: (tipPt.x + valleyPt.x) * 0.5, y: (tipPt.y + valleyPt.y) * 0.5 + 1.4)

                lowerPath.addQuadCurve(to: tipPt, control: ctrlToTip)
                lowerRim.addQuadCurve(to: tipPt, control: ctrlToTip)
                lowerPath.addQuadCurve(to: valleyPt, control: ctrlToVal)
                lowerRim.addQuadCurve(to: valleyPt, control: ctrlToVal)
                prevPt = valleyPt
            }
            lowerPath.addQuadCurve(to: topL, control: safeDrop(B(-39.0, -58.0), anchorX: -34.0, minDrop: 3.0))
            lowerPath.closeSubpath()

            fillCol.setFill(in: ctx)
            ctx.addPath(lowerPath)
            ctx.fillPath()

            edgeCol.setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(lowerRim)
            ctx.strokePath()

            // Delicate internal curved fur wisps inside Tier 1 mane
            wispCol.setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            for (wx, wyBot, curveX): (CGFloat, CGFloat, CGFloat) in [
                (-22.0, -35.0, -2.6),
                (-11.0, -27.0, -1.6),
                (  0.0, -23.0,  0.0),
                ( 11.0, -27.0,  1.6),
                ( 22.0, -35.0,  2.6)
            ] {
                let pStart = safeDrop(B(wx * 0.85, -52.0), anchorX: wx * 0.85, minDrop: 5.0)
                let pEnd = safeDrop(B(wx, wyBot), anchorX: wx * 0.85, minDrop: 12.0)
                ctx.move(to: pStart)
                ctx.addQuadCurve(
                    to: pEnd,
                    control: CGPoint(x: (pStart.x + pEnd.x) * 0.5 + curveX, y: (pStart.y + pEnd.y) * 0.5 + 1.5)
                )
            }
            ctx.strokePath()
        }

        // Tier 2: Upper fluffy collar ruff — 5 softer shorter pointed fur locks (x = -29..+29) layering right below the chin!
        let collarTopL = H(-29.0, jawTopY(-29.0))
        let collarTopCtrl = H(0.0, isYige ? 24.5 : 23.6)
        let collarTopR = H(29.0, jawTopY(29.0))

        let upperTips: [(tx: CGFloat, drop: CGFloat, vx: CGFloat, vDrop: CGFloat)] = [
            ( 23.0, 12.5,  17.0,  8.5),
            ( 11.5, 16.5,   5.5, 11.5),
            (  0.0, 18.8,  -5.5, 11.5),
            (-11.5, 16.5, -17.0,  8.5),
            (-23.0, 12.5, -29.0,  5.5)
        ]

        let upperPath = CGMutablePath()
        let upperRim = CGMutablePath()
        let startCollarR = H(29.0, jawTopY(29.0) + 5.5)
        upperPath.move(to: collarTopL)
        upperPath.addQuadCurve(to: collarTopR, control: collarTopCtrl)
        upperPath.addLine(to: startCollarR)
        upperRim.move(to: startCollarR)

        var prevUpper = startCollarR
        for spec in upperTips {
            let tipPt = H(spec.tx, jawTopY(spec.tx) + spec.drop)
            let valPt = H(spec.vx, jawTopY(spec.vx) + spec.vDrop)
            let ctrlTip = CGPoint(x: (prevUpper.x + tipPt.x) * 0.5 + (spec.tx >= 0 ? 1.2 : -1.2), y: (prevUpper.y + tipPt.y) * 0.5 + 1.5)
            let ctrlVal = CGPoint(x: (tipPt.x + valPt.x) * 0.5, y: (tipPt.y + valPt.y) * 0.5 + 1.0)
            upperPath.addQuadCurve(to: tipPt, control: ctrlTip)
            upperRim.addQuadCurve(to: tipPt, control: ctrlTip)
            upperPath.addQuadCurve(to: valPt, control: ctrlVal)
            upperRim.addQuadCurve(to: valPt, control: ctrlVal)
            prevUpper = valPt
        }
        upperPath.addLine(to: collarTopL)
        upperPath.closeSubpath()

        fillCol.setFill(in: ctx)
        ctx.addPath(upperPath)
        ctx.fillPath()

        edgeCol.withAlpha(0.52 * maneAlpha).setStroke(in: ctx)
        ctx.setLineWidth(0.95)
        ctx.addPath(upperRim)
        ctx.strokePath()

        ctx.restoreGState()
    }

    private static func drawCoatMarks(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        head: CGPoint,
        cheekHalfW: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme
    ) {
        guard let pattern = preparedCoatPatterns[coat] else { return }
        let overlap = min(1, abs(physics.headYaw.value) * max(0, physics.headPitch.value))
        let coverage = overlap * overlap * (3 - 2 * overlap)
        // Drive torso squash, fade, and head occlusion from `lieIntensity` (not `sleepiness`, which snaps to 0 on wake)
        // so chest bibs/stripes never snap across the face while the head is still rising from a curled nap!
        let lie = max(0.0, min(1.0, physics.lieIntensity.value))
        let sleepCurl = lie * lie * (3.0 - 2.0 * lie)
        let torsoYScale = 1.0 - sleepCurl * 0.42

        // Hoist all per-cat trig & body squash factors once per frame (replaces ~350 trig/sqrt calls per cat!)
        let yawRad = physics.headYaw.value * 0.50
        let pitchRad = physics.headPitch.value * 0.36
        let cy = cos(yawRad), syYaw = sin(yawRad)
        let cp = cos(pitchRad), sp = sin(pitchRad)
        let cH = cos(physics.headTilt.value), sH = sin(physics.headTilt.value)

        let syBody = physics.bodySquash.value
        let sxBody = (1.0 + (1.0 - syBody) * 0.55) * (1.0 + sleepCurl * 0.03)
        let cB = cos(physics.bodyTilt.value), sB = sin(physics.bodyTilt.value)
        let sxBodyC = sxBody * cB
        let sxBodyS = sxBody * sB
        let syBodyC = syBody * cB
        let syBodyS = syBody * sB

        // Universal 15-companion head-contour occluder (ALWAYS active awake AND asleep!)
        // so NO torso mark (!mark.head) can EVER bleed into ANY cat's face/cheeks at ANY head pitch, yaw, or wake transition,
        // while head:true chin marks (y = +8..+34) overlap 14pt past +19.5 for a 100% seamless throat connection!
        let occ = CGMutablePath()
        occ.addRect(CGRect(x: seatX - 180.0, y: seatY - 220.0, width: 360.0, height: 320.0))
        let occTopY: CGFloat = -35.5
        let occBottomY: CGFloat = 19.5 + sleepCurl * 10.0
        let rx: CGFloat = cheekHalfW + 1.5 + sleepCurl * 1.0
        let occHeight: CGFloat = occBottomY - occTopY
        let headXform = CGAffineTransform(translationX: head.x, y: head.y).rotated(by: physics.headTilt.value)
        occ.addEllipse(in: CGRect(x: -rx, y: occTopY, width: rx * 2.0, height: occHeight), transform: headXform)
        let torsoHeadOccluder: CGMutablePath = occ

        func buildMarkPath(_ pm: PreparedCoatMark) -> CGMutablePath {
            let mark = pm.mark
            let path = CGMutablePath()
            let pts = mark.points
            let depths = pm.depths

            if mark.head {
                if mark.skull {
                    for i in 0..<pts.count {
                        let local = pts[i]
                        let p = CGPoint(
                            x: head.x + local.x * cH - local.y * sH,
                            y: head.y + local.x * sH + local.y * cH
                        )
                        if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                    }
                } else if !mark.clipToBib {
                    for i in 0..<pts.count {
                        let local = pts[i]
                        let depth = depths[i]
                        let x1 = local.x * cy + depth * syYaw
                        let z1 = -local.x * syYaw + depth * cy
                        let y2 = local.y * cp + z1 * sp
                        let p = CGPoint(
                            x: head.x + x1 * cH - y2 * sH,
                            y: head.y + x1 * sH + y2 * cH
                        )
                        if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                    }
                } else {
                    let whiteSurface = (mark.rgb == 0xF2EEE4)
                    for i in 0..<pts.count {
                        let point = pts[i]
                        var lx = point.x
                        var ly = point.y
                        let lowerRim = min(1, max(0, (point.y - 20) / 6))
                        lx *= 1 - 0.5 * lowerRim * (1 - coverage)
                        if point.y > 20 { ly = 20 + (point.y - 20) * (0.75 + 0.25 * coverage) }
                        let depth: CGFloat
                        if coat == .orangeWhite {
                            let radius = max(0, 1 - (lx / 46) * (lx / 46) - (ly / 40) * (ly / 40))
                            let surface = whiteSurface ? radius * radius * (3 - 2 * radius) : sqrt(radius)
                            depth = 29.6 * surface
                        } else {
                            depth = 27.5
                        }
                        let x1 = lx * cy + depth * syYaw
                        let z1 = -lx * syYaw + depth * cy
                        let y2 = ly * cp + z1 * sp
                        let p = CGPoint(
                            x: head.x + x1 * cH - y2 * sH,
                            y: head.y + x1 * sH + y2 * cH
                        )
                        if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                    }
                }
            } else {
                for i in 0..<pts.count {
                    let point = pts[i]
                    let ly = point.y * torsoYScale
                    let p = CGPoint(
                        x: seatX + point.x * sxBodyC - ly * syBodyS,
                        y: seatY + point.x * sxBodyS + ly * syBodyC
                    )
                    if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                }
            }
            if mark.width == 0 { path.closeSubpath() }
            return path
        }

        var cachedBibPath: CGMutablePath? = nil
        for pm in pattern.marks {
            let mark = pm.mark
            if mark.clipToBib && coverage == 0 { continue }
            let sleepTorsoFade: CGFloat
            if mark.head {
                sleepTorsoFade = 1.0
            } else {
                sleepTorsoFade = pm.minY < -20
                    ? max(0.0, 1.0 - max(0.0, (sleepCurl - 0.55) / 0.35))
                    : max(0.25, 1.0 - sleepCurl * 0.55)
            }
            if sleepTorsoFade <= 0.01 { continue }
            ctx.saveGState()
            if !mark.head {
                ctx.addPath(torsoHeadOccluder)
                ctx.clip(using: .evenOdd)
            }
            if mark.clipToBib, let bibIdx = pattern.bibIndex {
                if cachedBibPath == nil {
                    cachedBibPath = buildMarkPath(pattern.marks[bibIdx])
                }
                if let bibPath = cachedBibPath {
                    ctx.addPath(bibPath)
                    ctx.clip()
                }
            }
            let path = buildMarkPath(pm)
            let color = RGBA.hex(mark.rgb, mark.alpha * sleepTorsoFade)
            if mark.width == 0 {
                path.closeSubpath(); color.setFill(in: ctx); ctx.addPath(path); ctx.fillPath()
            } else {
                color.setStroke(in: ctx); ctx.setLineWidth(mark.width)
                ctx.setLineCap(.round); ctx.setLineJoin(.round); ctx.addPath(path); ctx.strokePath()
            }
            ctx.restoreGState()
        }
    }

    // MARK: - 3rd Key Hind Foot Easter Egg

    private static func drawHindFoot(in ctx: CGContext, seatX: CGFloat, seatY: CGFloat, physics: CatPhysics, coat: CatCoatTheme) {
        let hip = CGPoint(x: seatX + 26, y: seatY + 2)
        let target = physics.hindFoot.point
        let mid = CGPoint(
            x: (hip.x + target.x) * 0.5 + 10,
            y: (hip.y + target.y) * 0.5 - 8
        )

        drawLimb(
            in: ctx,
            start: hip,
            control: mid,
            end: target,
            startWidth: 15.0,
            endWidth: 12.0,
            outlineOnLeftSide: true,
            outlineAlpha: 0.85 * physics.hindFootActive.value,
            coat: coat
        )
    }

    // MARK: - 2.5D Spherical Head Projection Helper

    /// Projects a 3D point on the cat's head ellipsoid rotated by (yawRad, pitchRad)
    /// into 2D head-local coordinates — creating true Live2D-style 2.5D head turning!
    private static func projectHead3D(
        x: CGFloat, y: CGFloat, z: CGFloat,
        yawRad: CGFloat, pitchRad: CGFloat
    ) -> (pt: CGPoint, z: CGFloat) {
        // 1. Yaw around Y axis (positive yaw = turning right toward viewer's right)
        let cy = cos(yawRad)
        let sy = sin(yawRad)
        let x1 = x * cy + z * sy
        let z1 = -x * sy + z * cy

        // 2. Pitch around X axis (positive pitch = nodding down)
        let cp = cos(pitchRad)
        let sp = sin(pitchRad)
        let y2 = y * cp + z1 * sp
        let z2 = -y * sp + z1 * cp

        return (CGPoint(x: x1, y: y2), z2)
    }

    // MARK: - 2.5D Ears Layer (drawn behind unified silhouette so Siamese seal-point ears emerge organically!)

    private static func drawEarsLayer(
        in ctx: CGContext,
        center: CGPoint,
        physics: CatPhysics,
        coat: CatCoatTheme,
        outlineOnly: Bool = false
    ) {
        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: physics.headTilt.value)

        let yawRad = physics.headYaw.value * 0.50
        let pitchRad = physics.headPitch.value * 0.36
        let fold = physics.earFold.value
        let twitch = physics.earTwitch.value * 0.045

        drawEar3D(in: ctx, isLeft: true, yawRad: yawRad, pitchRad: pitchRad, fold: fold, twitch: twitch, coat: coat, outlineOnly: outlineOnly)
        drawEar3D(in: ctx, isLeft: false, yawRad: yawRad, pitchRad: pitchRad, fold: fold, twitch: -twitch, coat: coat, outlineOnly: outlineOnly)

        ctx.restoreGState()
    }

    // MARK: - 2.5D Head Features (Luminous Eyes & Whiskers)

    private static func drawHeadFeatures(
        in ctx: CGContext,
        center: CGPoint,
        physics: CatPhysics,
        eyeTheme: EyeColorTheme,
        coat: CatCoatTheme
    ) {
        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: physics.headTilt.value)

        let yaw = physics.headYaw.value      // -1 (left) .. +1 (right)
        let pitch = physics.headPitch.value  // -1 (up)   .. +1 (down)
        let yawRad = yaw * 0.50              // ~±28.5° authentic head turn
        let pitchRad = pitch * 0.36          // ~±20.5° authentic head nod

        let isSnackMunch = (physics.isSoloPlaying && physics.soloPlayKind == .snackMunch)
        let snackPuff = max(0, min(1, physics.snackCheekPuff))
        let munchMouthActive = isSnackMunch && physics.yawnAmount < 0.15

        // Soft rosy cheek blush ovals on puffed cheeks during .snackMunch (all 15 coats)!
        if snackPuff > 0.04 {
            let blushAlpha = min(1.0, snackPuff * 1.35)
            let blushBaseX: CGFloat = (coat == .devonRex || coat == .tabbyNaonao) ? 24.5 : 27.5
            for sign: CGFloat in [-1, 1] {
                let bPt = projectHead3D(x: sign * (blushBaseX + snackPuff * 1.8), y: 8.6, z: 25.2, yawRad: yawRad, pitchRad: pitchRad).pt
                ctx.saveGState()
                ctx.translateBy(x: bPt.x, y: bPt.y)
                RGBA.hex(0xFF9EB5, 0.44 * blushAlpha).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: -7.6, y: -4.2, width: 15.2, height: 8.4))
                RGBA.hex(0xFF7597, 0.42 * blushAlpha).setStroke(in: ctx)
                ctx.setLineWidth(1.05)
                ctx.setLineCap(.round)
                for dx: CGFloat in [-2.2, 1.8] {
                    ctx.move(to: CGPoint(x: dx - 1.1, y: 1.8))
                    ctx.addLine(to: CGPoint(x: dx + 1.1, y: -1.8))
                }
                ctx.strokePath()
                ctx.restoreGState()
            }
        }

        // 1. 3D-Projected Eyes with authentic spherical foreshortening & parallax!
        drawEye3D(in: ctx, isLeft: true, yawRad: yawRad, pitchRad: pitchRad, physics: physics, eyeTheme: eyeTheme, coat: coat)
        drawEye3D(in: ctx, isLeft: false, yawRad: yawRad, pitchRad: pitchRad, physics: physics, eyeTheme: eyeTheme, coat: coat)

        // 1b. Cute little kitty nose + delicate `:3` mouth hint on Siamese (小豆泥 charm!)
        if coat == .siamese {
            let nose = projectHead3D(x: 0, y: 8.2, z: 29.0, yawRad: yawRad, pitchRad: pitchRad).pt
            let mouthL = projectHead3D(x: -4.2, y: 12.2, z: 28.4, yawRad: yawRad, pitchRad: pitchRad).pt
            let mouthM = projectHead3D(x: 0, y: 11.2, z: 28.8, yawRad: yawRad, pitchRad: pitchRad).pt
            let mouthR = projectHead3D(x: 4.2, y: 12.2, z: 28.4, yawRad: yawRad, pitchRad: pitchRad).pt
            ctx.saveGState()
            // Tiny warm dark-rose-espresso triangle nose
            let nPath = CGMutablePath()
            nPath.move(to: CGPoint(x: nose.x - 2.3, y: nose.y - 1.1))
            nPath.addQuadCurve(to: CGPoint(x: nose.x + 2.3, y: nose.y - 1.1), control: CGPoint(x: nose.x, y: nose.y - 1.6))
            nPath.addQuadCurve(to: CGPoint(x: nose.x, y: nose.y + 1.5), control: CGPoint(x: nose.x + 1.8, y: nose.y + 0.6))
            nPath.addQuadCurve(to: CGPoint(x: nose.x - 2.3, y: nose.y - 1.1), control: CGPoint(x: nose.x - 1.8, y: nose.y + 0.6))
            nPath.closeSubpath()
            ctx.setFillColor(red: 0.14, green: 0.09, blue: 0.08, alpha: 0.95)
            ctx.addPath(nPath)
            ctx.fillPath()
            // Delicate light-mocha `ω` kitty mouth (hidden while mouth is open yawning or munching)
            if physics.yawnAmount < 0.15 && !munchMouthActive {
                ctx.setStrokeColor(red: 0.78, green: 0.66, blue: 0.56, alpha: 0.55)
                ctx.setLineWidth(1.05)
                ctx.setLineCap(.round)
                ctx.move(to: mouthL)
                ctx.addQuadCurve(to: mouthM, control: CGPoint(x: (mouthL.x + mouthM.x) * 0.5, y: mouthL.y + 1.6))
                ctx.addQuadCurve(to: mouthR, control: CGPoint(x: (mouthM.x + mouthR.x) * 0.5, y: mouthR.y + 1.6))
                ctx.strokePath()
            }
            ctx.restoreGState()
        }

        if patterned(coat) {
            drawPatternedMuzzle(
                in: ctx,
                yawRad: yawRad,
                pitchRad: pitchRad,
                coat: coat,
                yawn: physics.yawnAmount,
                suppressClosedMouth: munchMouthActive
            )
        }
        if munchMouthActive {
            drawSnackMunchMouth(in: ctx, yawRad: yawRad, pitchRad: pitchRad, physics: physics, coat: coat)
        }
        if physics.blepAmount > 0.02
            && physics.yawnAmount < 0.08
            && !isSnackMunch
            && physics.lieIntensity.value < 0.50
            && physics.duoGroomLickPhase <= 0.05 {
            drawBlepTongue(
                in: ctx,
                yawRad: yawRad,
                pitchRad: pitchRad,
                amount: physics.blepAmount,
                coat: coat
            )
        }
        if physics.duoGroomLickPhase > 0.05
            && physics.lieIntensity.value < 0.50
            && physics.yawnAmount < 0.15
            && !isSnackMunch {
            let partnerDir: CGFloat = (physics.duoHeadYawOverride ?? physics.headYaw.value) >= 0 ? 1.0 : -1.0
            drawGroomLickTongue(
                in: ctx,
                yawRad: yawRad,
                pitchRad: pitchRad,
                phase: physics.duoGroomLickPhase,
                direction: partnerDir,
                coat: coat
            )
        }
        if physics.yawnAmount > 0.03 {
            drawYawnMouth(in: ctx, yawRad: yawRad, pitchRad: pitchRad, yawn: physics.yawnAmount, coat: coat)
            if CatSettings.shared.effectiveChristmasActive && CatSettings.shared.christmasInteractions && physics.yawnAmount > 0.18 {
                let baseMouthY: CGFloat = (coat == .exoticMimi) ? 12.2 : (coat == .chinchillaYige ? 13.8 : (coat == .devonRex ? 14.4 : 15.8))
                let mouthOrigin = projectHead3D(
                    x: 0,
                    y: baseMouthY + max(0, min(1, physics.yawnAmount)) * 2.4,
                    z: 30.2,
                    yawRad: yawRad,
                    pitchRad: pitchRad
                ).pt
                ChristmasStageRenderer.drawYawnWinterBreath(
                    in: ctx,
                    mouthOrigin: mouthOrigin,
                    yawn: physics.yawnAmount,
                    time: physics.time
                )
            }
        }

        // 2. 3D-Projected Whiskers (outer-side whiskers poke out past silhouette when turning!)
        drawWhiskers3D(in: ctx, yawRad: yawRad, pitchRad: pitchRad, physics: physics, coat: coat)

        // 2b. Christmas Mode perched nose snowflake + melting ice droplets (.noseSnowflake)
        if CatSettings.shared.effectiveChristmasActive && physics.isSoloPlaying && physics.soloPlayKind == .noseSnowflake {
            let noseLocalY: CGFloat
            let noseLocalZ: CGFloat
            if coat == .exoticMimi {
                noseLocalY = 4.0
                noseLocalZ = 30.0
            } else if coat == .chinchillaYige {
                noseLocalY = 6.2
                noseLocalZ = 30.0
            } else if coat == .devonRex {
                noseLocalY = 8.2
                noseLocalZ = 29.8
            } else if coat == .siamese {
                noseLocalY = 8.2
                noseLocalZ = 29.2
            } else if patterned(coat) {
                noseLocalY = 9.8
                noseLocalZ = 29.8
            } else {
                noseLocalY = 9.2
                noseLocalZ = 29.5
            }
            let noseTip = projectHead3D(x: 0, y: noseLocalY, z: noseLocalZ, yawRad: yawRad, pitchRad: pitchRad).pt
            ChristmasStageRenderer.drawNoseSnowflake(in: ctx, nosePoint: noseTip, progress: physics.soloPlayProgress)
        }

        // 3. Expressive emotion badges: Anger vein (💢) & Dizzy orbiting stars (✦) & Scruff pinch!
        let anger = max(0, min(1, physics.angerIntensity.value))
        if anger > 0.25 {
            let aAlpha = min(1.0, (anger - 0.25) / 0.35)
            let pulse = 1.0 + sin(physics.time * 14.0) * 0.10
            let pt = projectHead3D(x: 28.0, y: -22.0, z: 24.0, yawRad: yawRad, pitchRad: pitchRad).pt
            ctx.saveGState()
            ctx.translateBy(x: pt.x, y: pt.y)
            ctx.scaleBy(x: pulse, y: pulse)
            ctx.setStrokeColor(red: 0.96, green: 0.22, blue: 0.28, alpha: 0.95 * aAlpha)
            ctx.setLineWidth(2.0)
            ctx.setLineCap(.round)
            // Classic 4-corner anime anger vein mark
            let d: CGFloat = 2.4, r: CGFloat = 6.2
            for (sx, sy): (CGFloat, CGFloat) in [(-1,-1), (1,-1), (-1,1), (1,1)] {
                ctx.move(to: CGPoint(x: sx * r, y: sy * d))
                ctx.addQuadCurve(to: CGPoint(x: sx * d, y: sy * r), control: CGPoint(x: sx * d, y: sy * d))
            }
            ctx.strokePath()
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

    private static func mouthCleftAnchor(for coat: CatCoatTheme) -> (y: CGFloat, z: CGFloat) {
        switch coat {
        case .exoticMimi:     return (10.7, 30.2)
        case .chinchillaYige: return (12.5, 30.2)
        case .siamese:        return (12.4, 29.5)
        case .devonRex:       return (14.5, 30.1)
        case .classicBlack:   return (13.8, 30.0)
        default:              return (15.6, 30.2)
        }
    }

    /// Cute coral-pink blep tongue tip peeking out below the mouth cleft across all 15 coats.
    private static func drawBlepTongue(
        in ctx: CGContext,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        amount: CGFloat,
        coat: CatCoatTheme
    ) {
        let b = max(0, min(1, amount))
        let bEase = b * b * (3.0 - 2.0 * b)
        guard bEase > 0.01 else { return }

        let anchor = mouthCleftAnchor(for: coat)
        let basePt = projectHead3D(x: 0, y: anchor.y, z: anchor.z, yawRad: yawRad, pitchRad: pitchRad).pt
        let scaleX = max(0.76, cos(yawRad * 0.65))
        let halfW: CGFloat = (2.25 + 0.72 * bEase) * scaleX
        let dropH: CGFloat = 0.75 + 2.85 * bEase

        ctx.saveGState()
        ctx.translateBy(x: basePt.x, y: basePt.y)

        // Tiny parted upper-lip shadow right where the blep emerges
        RGBA.hex(0x6B2732, 0.52 * bEase).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -halfW * 0.96, y: -0.95, width: halfW * 1.92, height: 1.55))

        // Rounded coral-pink tongue tip (#F08A95 fill, #C86270 delicate rim, #FFD4D9 sheen dot)
        let tongue = CGMutablePath()
        tongue.move(to: CGPoint(x: -halfW, y: -0.15))
        tongue.addQuadCurve(
            to: CGPoint(x: halfW, y: -0.15),
            control: CGPoint(x: 0, y: -0.55)
        )
        tongue.addCurve(
            to: CGPoint(x: 0, y: dropH),
            control1: CGPoint(x: halfW * 1.04, y: dropH * 0.72),
            control2: CGPoint(x: halfW * 0.52, y: dropH * 1.04)
        )
        tongue.addCurve(
            to: CGPoint(x: -halfW, y: -0.15),
            control1: CGPoint(x: -halfW * 0.52, y: dropH * 1.04),
            control2: CGPoint(x: -halfW * 1.04, y: dropH * 0.72)
        )
        tongue.closeSubpath()

        RGBA.hex(0xF08A95, min(1.0, 0.30 + 0.70 * bEase)).setFill(in: ctx)
        ctx.addPath(tongue)
        ctx.fillPath()

        // Delicate center dimple groove on the little tongue
        RGBA.hex(0xD86E7A, 0.44 * bEase).setStroke(in: ctx)
        ctx.setLineWidth(0.70)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 0, y: 0.20))
        ctx.addLine(to: CGPoint(x: 0, y: dropH * 0.58))
        ctx.strokePath()

        RGBA.hex(0xC86270, 0.90 * bEase).setStroke(in: ctx)
        ctx.setLineWidth(0.92)
        ctx.setLineJoin(.round)
        ctx.addPath(tongue)
        ctx.strokePath()

        // Tiny glossy sheen dot on upper-left curve
        RGBA.hex(0xFFD4D9, 0.88 * bEase).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(
            x: -halfW * 0.44 - 0.75,
            y: dropH * 0.32 - 0.52,
            width: 1.50,
            height: 1.04
        ))

        ctx.restoreGState()
    }

    /// Affectionate tiny angled coral-pink grooming tongue flick toward partner during Duo `.mutualGroom`.
    private static func drawGroomLickTongue(
        in ctx: CGContext,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        phase: CGFloat,
        direction: CGFloat,
        coat: CatCoatTheme
    ) {
        let lick = max(0, min(1, phase))
        let lEase = lick * lick * (3.0 - 2.0 * lick)
        guard lEase > 0.02 else { return }

        let anchor = mouthCleftAnchor(for: coat)
        let basePt = projectHead3D(x: direction * 0.6, y: anchor.y, z: anchor.z, yawRad: yawRad, pitchRad: pitchRad).pt
        let len: CGFloat = 3.8 + 3.6 * lEase
        let tipX: CGFloat = direction * len
        let tipY: CGFloat = 1.6 - 1.4 * lEase

        ctx.saveGState()
        ctx.translateBy(x: basePt.x, y: basePt.y)

        // Small dark-rose mouth opening at root
        RGBA.hex(0x6E2430, 0.72 * lEase).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -2.0, y: -1.1, width: 4.0, height: 2.3))

        // Curved flicking tongue extending sideways & gently curling upward toward partner
        let tongue = CGMutablePath()
        tongue.move(to: CGPoint(x: -direction * 0.9, y: -0.75))
        tongue.addQuadCurve(
            to: CGPoint(x: tipX, y: tipY - 0.95),
            control: CGPoint(x: tipX * 0.54, y: -0.95 - 0.55 * lEase)
        )
        tongue.addCurve(
            to: CGPoint(x: tipX - direction * 0.45, y: tipY + 1.55),
            control1: CGPoint(x: tipX + direction * 1.45, y: tipY - 0.55),
            control2: CGPoint(x: tipX + direction * 1.25, y: tipY + 1.45)
        )
        tongue.addQuadCurve(
            to: CGPoint(x: -direction * 0.9, y: 1.45),
            control: CGPoint(x: tipX * 0.48, y: 2.35)
        )
        tongue.closeSubpath()

        RGBA.hex(0xF08A95, min(1.0, 0.35 + 0.65 * lEase)).setFill(in: ctx)
        ctx.addPath(tongue)
        ctx.fillPath()

        RGBA.hex(0xC86270, 0.90 * lEase).setStroke(in: ctx)
        ctx.setLineWidth(0.90)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.addPath(tongue)
        ctx.strokePath()

        // Wet coral-pink sheen highlight along upper curve of tongue flick
        RGBA.hex(0xFFD4D9, 0.84 * lEase).setStroke(in: ctx)
        ctx.setLineWidth(0.95)
        ctx.move(to: CGPoint(x: direction * 0.8, y: -0.10))
        ctx.addQuadCurve(
            to: CGPoint(x: tipX * 0.80, y: tipY - 0.15),
            control: CGPoint(x: tipX * 0.46, y: -0.42 - 0.30 * lEase)
        )
        ctx.strokePath()

        ctx.restoreGState()
    }

    private static func drawYawnMouth(in ctx: CGContext, yawRad: CGFloat, pitchRad: CGFloat, yawn: CGFloat, coat: CatCoatTheme) {
        let y = max(0, min(1, yawn))
        let baseMouthY: CGFloat = (coat == .exoticMimi) ? 12.2 : (coat == .chinchillaYige ? 13.8 : 15.8)
        let center = projectHead3D(x: 0, y: baseMouthY + y * 2.4, z: 30.2, yawRad: yawRad, pitchRad: pitchRad).pt
        // Inverted-triangle (▼) cat yawn: wide gently arched upper lip tapering to a narrower rounded lower jaw!
        let rx = 4.0 + y * 6.8
        let ry = 1.6 + y * 7.6

        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)

        let mouth = CGMutablePath()
        mouth.move(to: CGPoint(x: 0, y: -ry * 0.84))
        mouth.addCurve(
            to: CGPoint(x: rx, y: -ry * 0.44),
            control1: CGPoint(x: rx * 0.56, y: -ry * 0.94),
            control2: CGPoint(x: rx * 1.02, y: -ry * 0.76)
        )
        mouth.addCurve(
            to: CGPoint(x: 0, y: ry * 1.02),
            control1: CGPoint(x: rx * 0.94, y: ry * 0.24),
            control2: CGPoint(x: rx * 0.42, y: ry * 1.02)
        )
        mouth.addCurve(
            to: CGPoint(x: -rx, y: -ry * 0.44),
            control1: CGPoint(x: -rx * 0.42, y: ry * 1.02),
            control2: CGPoint(x: -rx * 0.94, y: ry * 0.24)
        )
        mouth.addCurve(
            to: CGPoint(x: 0, y: -ry * 0.84),
            control1: CGPoint(x: -rx * 1.02, y: -ry * 0.76),
            control2: CGPoint(x: -rx * 0.56, y: -ry * 0.94)
        )
        mouth.closeSubpath()

        ctx.setFillColor(red: 0.78, green: 0.19, blue: 0.25, alpha: 0.98)
        ctx.addPath(mouth)
        ctx.fillPath()

        ctx.saveGState()
        ctx.addPath(mouth)
        ctx.clip()

        ctx.setFillColor(red: 0.55, green: 0.10, blue: 0.16, alpha: 0.55)
        ctx.fillEllipse(in: CGRect(x: -rx * 0.62, y: -ry * 0.68, width: rx * 1.24, height: ry * 0.90))

        if y > 0.22 {
            let tAlpha = min(1.0, (y - 0.22) / 0.35)
            ctx.setFillColor(red: 0.95, green: 0.48, blue: 0.55, alpha: 0.92 * tAlpha)
            let tongue = CGMutablePath()
            tongue.move(to: CGPoint(x: -rx * 0.52, y: ry * 0.52))
            tongue.addQuadCurve(to: CGPoint(x: 0, y: ry * 0.30), control: CGPoint(x: -rx * 0.26, y: ry * 0.14))
            tongue.addQuadCurve(to: CGPoint(x: rx * 0.52, y: ry * 0.52), control: CGPoint(x: rx * 0.26, y: ry * 0.14))
            tongue.addQuadCurve(to: CGPoint(x: -rx * 0.52, y: ry * 0.52), control: CGPoint(x: 0, y: ry * 1.22))
            tongue.closeSubpath()
            ctx.addPath(tongue)
            ctx.fillPath()
        }

        if y > 0.28 {
            let fScale = min(1.0, (y - 0.28) / 0.32)
            ctx.setFillColor(red: 1.0, green: 0.99, blue: 0.96, alpha: 0.98)
            let upperBaseY = -ry * 0.76
            let upperLen = (2.6 + y * 2.2) * fScale
            let upperHalfW = (1.15 + y * 0.55) * fScale
            for sign: CGFloat in [-1, 1] {
                let fx = sign * rx * 0.48
                let fang = CGMutablePath()
                fang.move(to: CGPoint(x: fx - upperHalfW, y: upperBaseY - 0.8))
                fang.addLine(to: CGPoint(x: fx + upperHalfW, y: upperBaseY - 0.8))
                fang.addQuadCurve(to: CGPoint(x: fx - sign * 0.25, y: upperBaseY + upperLen), control: CGPoint(x: fx + upperHalfW * 0.45, y: upperBaseY + upperLen * 0.62))
                fang.addQuadCurve(to: CGPoint(x: fx - upperHalfW, y: upperBaseY - 0.8), control: CGPoint(x: fx - upperHalfW * 0.45, y: upperBaseY + upperLen * 0.62))
                fang.closeSubpath()
                ctx.addPath(fang)
                ctx.fillPath()
            }
            let lowerBaseY = ry * 0.82
            let lowerLen = (1.5 + y * 1.2) * fScale
            let lowerHalfW = (0.78 + y * 0.30) * fScale
            for sign: CGFloat in [-1, 1] {
                let fx = sign * rx * 0.26
                let fang = CGMutablePath()
                fang.move(to: CGPoint(x: fx - lowerHalfW, y: lowerBaseY + 0.8))
                fang.addLine(to: CGPoint(x: fx + lowerHalfW, y: lowerBaseY + 0.8))
                fang.addQuadCurve(to: CGPoint(x: fx - sign * 0.15, y: lowerBaseY - lowerLen), control: CGPoint(x: fx + lowerHalfW * 0.4, y: lowerBaseY - lowerLen * 0.55))
                fang.addQuadCurve(to: CGPoint(x: fx - lowerHalfW, y: lowerBaseY + 0.8), control: CGPoint(x: fx - lowerHalfW * 0.4, y: lowerBaseY - lowerLen * 0.55))
                fang.closeSubpath()
                ctx.addPath(fang)
                ctx.fillPath()
            }
        }
        ctx.restoreGState()

        if coat == .classicBlack || coat == .siamese {
            ctx.setStrokeColor(red: 0.42, green: 0.08, blue: 0.12, alpha: 0.85)
        } else {
            ctx.setStrokeColor(red: 0.56, green: 0.22, blue: 0.26, alpha: 0.72)
        }
        ctx.setLineWidth(1.0)
        ctx.addPath(mouth)
        ctx.strokePath()

        ctx.restoreGState()
    }

    private static let patternedMuzzleLocal: [CGPoint] = [
        CGPoint(x: -2.9, y: 8.5), CGPoint(x: -1.8, y: 8.1), CGPoint(x: 1.8, y: 8.1), CGPoint(x: 2.9, y: 8.5),
        CGPoint(x: 3.2, y: 8.9), CGPoint(x: 0.8, y: 12.1), CGPoint(x: 0, y: 12.3), CGPoint(x: -0.8, y: 12.1),
        CGPoint(x: -3.2, y: 8.9), CGPoint(x: -2.9, y: 8.5), CGPoint(x: -5.9, y: 14.4), CGPoint(x: -4.7, y: 18),
        CGPoint(x: -1.4, y: 18), CGPoint(x: 0, y: 14.3), CGPoint(x: 1.4, y: 18), CGPoint(x: 4.7, y: 18),
        CGPoint(x: 5.9, y: 14.4), CGPoint(x: 0, y: 12.0)
    ]

    // Small opaque nose and soft mouth on the existing white muzzle, below whiskers.
    // All control points share the head's yaw/pitch projection; the caller applies roll.
    private static func drawPatternedMuzzle(
        in ctx: CGContext,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        coat: CatCoatTheme,
        yawn: CGFloat,
        suppressClosedMouth: Bool = false
    ) {
        if coat == .devonRex {
            ctx.saveGState()
            func P(_ lx: CGFloat, _ ly: CGFloat, _ lz: CGFloat = 29.6) -> CGPoint {
                projectHead3D(x: lx, y: ly, z: lz, yawRad: yawRad, pitchRad: pitchRad).pt
            }

            // 1. Ivory peanut whisker pads with subtle #C8B9AE (0.36) Devon cheek-pinch creases!
            for sign: CGFloat in [-1, 1] {
                let pad = CGMutablePath()
                pad.move(to: P(sign * 0.6, 9.6, 29.5))
                pad.addCurve(
                    to: P(sign * 12.2, 13.2, 28.2),
                    control1: P(sign * 5.8, 9.0, 29.1),
                    control2: P(sign * 12.0, 10.6, 28.5)
                )
                pad.addCurve(
                    to: P(sign * 5.8, 16.4, 28.7),
                    control1: P(sign * 12.2, 15.6, 28.1),
                    control2: P(sign * 9.2, 16.8, 28.5)
                )
                pad.addCurve(
                    to: P(sign * 0.4, 12.2, 29.6),
                    control1: P(sign * 3.2, 15.8, 29.0),
                    control2: P(sign * 1.4, 13.8, 29.4)
                )
                pad.closeSubpath()
                RGBA.hex(0xFAF7F2, 0.96).setFill(in: ctx)
                ctx.addPath(pad)
                ctx.fillPath()

                // Subtle sculpted Devon Rex whisker-pad pinch crease flanking outer peanut curve
                RGBA.hex(0xC8B9AE, 0.36).setStroke(in: ctx)
                ctx.setLineWidth(1.15)
                ctx.setLineCap(.round)
                ctx.move(to: P(sign * 11.4, 9.8, 28.3))
                ctx.addQuadCurve(to: P(sign * 13.6, 15.6, 27.8), control: P(sign * 14.0, 12.6, 28.0))
                ctx.strokePath()
            }

            // 2. Petite petal-pink Devon Rex nose (y: 6.8..10.6): #E6979C + #FAD2D5 sheen + #A65E65 (0.86) rim
            let nLeft  = P(-3.1, 7.5, 29.8)
            let nTopL  = P(-1.7, 6.8, 30.0)
            let nTopR  = P( 1.7, 6.8, 30.0)
            let nRight = P( 3.1, 7.5, 29.8)
            let nBotR  = P( 1.3, 10.2, 29.9)
            let nBot   = P( 0.0, 10.6, 30.0)
            let nBotL  = P(-1.3, 10.2, 29.9)

            let devonNose = CGMutablePath()
            devonNose.move(to: nLeft)
            devonNose.addCurve(to: nRight, control1: nTopL, control2: nTopR)
            devonNose.addQuadCurve(to: nBot, control: nBotR)
            devonNose.addQuadCurve(to: nLeft, control: nBotL)
            devonNose.closeSubpath()

            RGBA.hex(0xE6979C).setFill(in: ctx)
            ctx.addPath(devonNose)
            ctx.fillPath()

            let sheen = P(-0.2, 7.6, 30.15)
            RGBA.hex(0xFAD2D5, 0.76).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: sheen.x - 1.85, y: sheen.y - 0.60, width: 3.7, height: 1.2))

            RGBA.hex(0xA65E65, 0.86).setStroke(in: ctx)
            ctx.setLineWidth(0.92)
            ctx.addPath(devonNose)
            ctx.strokePath()

            // 3. Sweet `#8C656A (0.78)` pixie `ω` mouth
            if yawn < 0.15 && !suppressClosedMouth {
                let philMid = P(0.0, 13.0, 29.9)
                let lipL    = P(-5.6, 13.4, 29.2)
                let lipR    = P( 5.6, 13.4, 29.2)
                let ctrlL1  = P(-4.2, 16.4, 29.4)
                let ctrlL2  = P(-1.2, 16.4, 29.7)
                let ctrlR1  = P( 1.2, 16.4, 29.7)
                let ctrlR2  = P( 4.2, 16.4, 29.4)

                RGBA.hex(0x8C656A, 0.78).setStroke(in: ctx)
                ctx.setLineWidth(1.15)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.move(to: nBot)
                ctx.addLine(to: philMid)
                ctx.move(to: lipL)
                ctx.addCurve(to: philMid, control1: ctrlL1, control2: ctrlL2)
                ctx.addCurve(to: lipR, control1: ctrlR1, control2: ctrlR2)
                ctx.strokePath()
            }
            ctx.restoreGState()
            return
        }

        if coat == .chinchillaYige {
            ctx.saveGState()
            func P(_ lx: CGFloat, _ ly: CGFloat, _ lz: CGFloat = 29.4) -> CGPoint {
                projectHead3D(x: lx, y: ly, z: lz, yawRad: yawRad, pitchRad: pitchRad).pt
            }

            // 1. Soft #E2E6EB Persian peanut muzzle pads framing the high-set coral-brick nose!
            for sign: CGFloat in [-1, 1] {
                let pad = CGMutablePath()
                pad.move(to: P(sign * 0.8, 6.8, 29.5))
                pad.addCurve(
                    to: P(sign * 14.2, 11.8, 28.1),
                    control1: P(sign * 7.2, 6.0, 29.1),
                    control2: P(sign * 14.0, 8.2, 28.4)
                )
                pad.addCurve(
                    to: P(sign * 7.2, 15.6, 28.6),
                    control1: P(sign * 14.4, 14.6, 28.0),
                    control2: P(sign * 11.0, 15.8, 28.4)
                )
                pad.addCurve(
                    to: P(sign * 0.4, 10.2, 29.6),
                    control1: P(sign * 4.2, 14.8, 29.0),
                    control2: P(sign * 1.6, 12.2, 29.4)
                )
                pad.closeSubpath()
                RGBA.hex(0xFAFBFD, 0.94).setFill(in: ctx)
                ctx.addPath(pad)
                ctx.fillPath()

                // Delicate cool pearl whisker-pore dots
                RGBA.hex(0xA4AFBE, 0.38).setFill(in: ctx)
                for (dx, dy): (CGFloat, CGFloat) in [(5.6, 9.8), (9.6, 10.8), (7.6, 13.0)] {
                    let wp = P(sign * dx, dy, 29.0)
                    ctx.fillEllipse(in: CGRect(x: wp.x - 0.80, y: wp.y - 0.72, width: 1.6, height: 1.44))
                }
            }

            // 2. High-set coral-brick Persian nose (y = 4.6..7.8, #D47E7A) framed by bold #1D1F21 nose liner!
            let nLeft  = P(-3.7, 5.4, 29.8)
            let nTopL  = P(-2.0, 4.6, 30.0)
            let nTopR  = P( 2.0, 4.6, 30.0)
            let nRight = P( 3.7, 5.4, 29.8)
            let nBotR  = P( 1.4, 7.5, 29.9)
            let nBot   = P( 0.0, 7.8, 30.0)
            let nBotL  = P(-1.4, 7.5, 29.9)

            let yigeNose = CGMutablePath()
            yigeNose.move(to: nLeft)
            yigeNose.addCurve(to: nRight, control1: nTopL, control2: nTopR)
            yigeNose.addQuadCurve(to: nBot, control: nBotR)
            yigeNose.addQuadCurve(to: nLeft, control: nBotL)
            yigeNose.closeSubpath()

            RGBA.hex(0xD47E7A).setFill(in: ctx)
            ctx.addPath(yigeNose)
            ctx.fillPath()

            let sheen = P(0, 5.3, 30.1)
            RGBA.hex(0xEAA4A0, 0.45).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: sheen.x - 2.0, y: sheen.y - 0.65, width: 4.0, height: 1.3))

            RGBA.hex(0x1D1F21, 0.94).setStroke(in: ctx)
            ctx.setLineWidth(1.22)
            ctx.addPath(yigeNose)
            ctx.strokePath()

            // Crisp dark nostril slits
            ctx.setLineWidth(1.28)
            ctx.setLineCap(.round)
            for sign: CGFloat in [-1, 1] {
                ctx.move(to: P(sign * 2.8, 6.0, 29.9))
                ctx.addLine(to: P(sign * 1.3, 6.9, 30.0))
            }
            ctx.strokePath()

            // 3. Downturned Persian `人` mouth
            if yawn < 0.15 && !suppressClosedMouth {
                let apex  = P(0.0, 10.6, 29.9)
                let lipL  = P(-7.2, 15.6, 28.9)
                let lipR  = P( 7.2, 15.6, 28.9)
                let ctrlL = P(-3.2, 11.8, 29.6)
                let ctrlR = P( 3.2, 11.8, 29.6)

                RGBA.hex(0x1D1F21, 0.88).setStroke(in: ctx)
                ctx.setLineWidth(1.38)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.move(to: nBot)
                ctx.addLine(to: apex)
                ctx.move(to: lipL)
                ctx.addQuadCurve(to: apex, control: ctrlL)
                ctx.addQuadCurve(to: lipR, control: ctrlR)
                ctx.strokePath()
            }

            ctx.restoreGState()
            return
        }

        if coat == .exoticMimi {
            ctx.saveGState()
            func P(_ lx: CGFloat, _ ly: CGFloat, _ lz: CGFloat = 29.2) -> CGPoint {
                projectHead3D(x: lx, y: ly, z: lz, yawRad: yawRad, pitchRad: pitchRad).pt
            }

            // 1. Plump snow-white round chin puff (y: 12.5 ... 23.5, width ~24pt) below the mouth!
            let chinHalo = CGMutablePath()
            chinHalo.move(to: P(0, 11.8, 28.5))
            chinHalo.addCurve(to: P(13.4, 17.6, 27.6), control1: P(7.6, 11.8, 28.3), control2: P(13.6, 14.0, 27.9))
            chinHalo.addCurve(to: P(0, 24.2, 27.8), control1: P(13.2, 21.6, 27.5), control2: P(6.8, 24.2, 27.8))
            chinHalo.addCurve(to: P(-13.4, 17.6, 27.6), control1: P(-6.8, 24.2, 27.8), control2: P(-13.2, 21.6, 27.5))
            chinHalo.addCurve(to: P(0, 11.8, 28.5), control1: P(-13.6, 14.0, 27.9), control2: P(-7.6, 11.8, 28.3))
            chinHalo.closeSubpath()
            RGBA.hex(0xEBE3D5, 0.80).setFill(in: ctx)
            ctx.addPath(chinHalo)
            ctx.fillPath()

            let chinPuff = CGMutablePath()
            chinPuff.move(to: P(0, 12.5, 28.8))
            chinPuff.addCurve(to: P(12.0, 17.8, 28.0), control1: P(6.8, 12.5, 28.6), control2: P(12.2, 14.5, 28.2))
            chinPuff.addCurve(to: P(0, 23.5, 28.1), control1: P(11.8, 21.2, 27.9), control2: P(6.2, 23.5, 28.1))
            chinPuff.addCurve(to: P(-12.0, 17.8, 28.0), control1: P(-6.2, 23.5, 28.1), control2: P(-11.8, 21.2, 27.9))
            chinPuff.addCurve(to: P(0, 12.5, 28.8), control1: P(-12.2, 14.5, 28.2), control2: P(-6.8, 12.5, 28.6))
            chinPuff.closeSubpath()
            RGBA.hex(0xF9F7F2, 0.98).setFill(in: ctx)
            ctx.addPath(chinPuff)
            ctx.fillPath()

            // 2. Two puffy cream-white peanut whisker pads (#F2EDE3) flanking the philtrum!
            for sign: CGFloat in [-1, 1] {
                let pad = CGMutablePath()
                pad.move(to: P(sign * 0.8, 5.2, 29.4))
                pad.addCurve(
                    to: P(sign * 15.2, 10.6, 28.0),
                    control1: P(sign * 7.8, 4.4, 29.0),
                    control2: P(sign * 15.0, 6.8, 28.3)
                )
                pad.addCurve(
                    to: P(sign * 7.8, 14.4, 28.5),
                    control1: P(sign * 15.4, 13.4, 27.9),
                    control2: P(sign * 11.6, 14.8, 28.3)
                )
                pad.addCurve(
                    to: P(sign * 0.4, 8.8, 29.5),
                    control1: P(sign * 4.5, 13.8, 28.9),
                    control2: P(sign * 1.6, 11.0, 29.3)
                )
                pad.closeSubpath()
                RGBA.hex(0xF2EDE3, 0.96).setFill(in: ctx)
                ctx.addPath(pad)
                ctx.fillPath()

                // Soft warm taupe outer-cheek cushion shadow so the peanut pads pop in 3D
                let padShade = CGMutablePath()
                padShade.move(to: P(sign * 11.8, 5.8, 28.4))
                padShade.addQuadCurve(to: P(sign * 15.4, 11.4, 27.9), control: P(sign * 15.6, 8.2, 28.0))
                RGBA.hex(0x5A4A3C, 0.34).setStroke(in: ctx)
                ctx.setLineWidth(1.2)
                ctx.setLineCap(.round)
                ctx.addPath(padShade)
                ctx.strokePath()

                // 3 tiny dark whisker-pore dots on each peanut pad!
                RGBA.hex(0x28201A, 0.68).setFill(in: ctx)
                for (dx, dy): (CGFloat, CGFloat) in [(5.8, 8.2), (10.2, 9.4), (8.2, 11.7)] {
                    let wp = P(sign * dx, dy, 29.0)
                    ctx.fillEllipse(in: CGRect(x: wp.x - 0.90, y: wp.y - 0.80, width: 1.8, height: 1.6))
                }
            }

            // 3. Exotic nasal stop crease + High-set brick-cocoa flat nose tucked right between the eyes (y: 2.2 ... 5.8)!
            let stopL = P(-4.2, 1.0, 29.2)
            let stopM = P( 0.0, 1.4, 29.4)
            let stopR = P( 4.2, 1.0, 29.2)
            RGBA.hex(0x2A211B, 0.50).setStroke(in: ctx)
            ctx.setLineWidth(1.30)
            ctx.setLineCap(.round)
            ctx.move(to: stopL)
            ctx.addQuadCurve(to: stopR, control: stopM)
            ctx.strokePath()

            let nLeft  = P(-4.2, 3.1, 29.7)
            let nTopL  = P(-2.2, 2.2, 29.9)
            let nTopR  = P( 2.2, 2.2, 29.9)
            let nRight = P( 4.2, 3.1, 29.7)
            let nBotR  = P( 1.6, 5.4, 29.8)
            let nBot   = P( 0.0, 5.8, 29.9)
            let nBotL  = P(-1.6, 5.4, 29.8)

            let exNose = CGMutablePath()
            exNose.move(to: nLeft)
            exNose.addCurve(to: nRight, control1: nTopL, control2: nTopR)
            exNose.addQuadCurve(to: nBot, control: nBotR)
            exNose.addQuadCurve(to: nLeft, control: nBotL)
            exNose.closeSubpath()

            RGBA.hex(0x7A493A).setFill(in: ctx)
            ctx.addPath(exNose)
            ctx.fillPath()

            // Subtle warm highlight across flat upper nose leather
            let sheen = P(0, 3.0, 30.0)
            RGBA.hex(0x965F4E, 0.55).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: sheen.x - 2.3, y: sheen.y - 0.7, width: 4.6, height: 1.4))

            RGBA.hex(0x1E1815, 0.90).setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(exNose)
            ctx.strokePath()

            // Distinct dark nostril slits on left & right wings
            ctx.setLineWidth(1.40)
            for sign: CGFloat in [-1, 1] {
                ctx.move(to: P(sign * 3.1, 3.9, 29.8))
                ctx.addLine(to: P(sign * 1.4, 4.9, 29.9))
            }
            ctx.strokePath()

            // 4. Iconic downturned inverted-V `人` / `︵` grumpy-sweet mouth + subtle dark chin shadow crease!
            if yawn < 0.15 && !suppressClosedMouth {
                let philTop = nBot
                let apex    = P(0.0, 8.7, 29.8)
                let lipL    = P(-7.8, 14.5, 28.8)
                let lipR    = P( 7.8, 14.5, 28.8)
                let ctrlL   = P(-3.5, 10.2, 29.5)
                let ctrlR   = P( 3.5, 10.2, 29.5)

                // Subtle dark lower-lip tuft shadow right under the `人` apex (Photos 1 & 4!)
                let chinTuft = CGMutablePath()
                chinTuft.move(to: P(-4.4, 14.8, 28.8))
                chinTuft.addQuadCurve(to: P(4.4, 14.8, 28.8), control: P(0.0, 12.2, 29.2))
                chinTuft.addQuadCurve(to: P(-4.4, 14.8, 28.8), control: P(0.0, 16.4, 28.7))
                chinTuft.closeSubpath()
                RGBA.hex(0x52463C, 0.38).setFill(in: ctx)
                ctx.addPath(chinTuft)
                ctx.fillPath()

                // Tiny dark parted center lip apex triangle
                let parted = CGMutablePath()
                parted.move(to: apex)
                parted.addLine(to: P(2.3, 10.7, 29.5))
                parted.addQuadCurve(to: P(-2.3, 10.7, 29.5), control: P(0.0, 11.2, 29.5))
                parted.closeSubpath()
                RGBA.hex(0x231B16, 0.84).setFill(in: ctx)
                ctx.addPath(parted)
                ctx.fillPath()

                // Crisp downturned `人` lip arch (#2A221D, width 1.45)
                RGBA.hex(0x2A221D, 0.92).setStroke(in: ctx)
                ctx.setLineWidth(1.45)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.move(to: philTop)
                ctx.addLine(to: apex)
                ctx.move(to: lipL)
                ctx.addQuadCurve(to: apex, control: ctrlL)
                ctx.addQuadCurve(to: lipR, control: ctrlR)
                ctx.strokePath()
            }

            ctx.restoreGState()
            return
        }

        let cy = cos(yawRad), sy = sin(yawRad)
        let cp = cos(pitchRad), sp = sin(pitchRad)
        withUnsafeTemporaryAllocation(of: CGPoint.self, capacity: 18) { p in
            for i in 0..<18 {
                let lp = patternedMuzzleLocal[i]
                let x1 = lp.x * cy + 30.0 * sy
                let z1 = -lp.x * sy + 30.0 * cy
                let y2 = lp.y * cp + z1 * sp
                p[i] = CGPoint(x: x1, y: y2)
            }
            ctx.saveGState()
            let nose = CGMutablePath()
            nose.move(to: p[0])
            nose.addCurve(to: p[3], control1: p[1], control2: p[2])
            nose.addCurve(to: p[6], control1: p[4], control2: p[5])
            nose.addCurve(to: p[9], control1: p[7], control2: p[8])
            nose.closeSubpath()
            if coat == .silverWuhua {
                // Wuhua's sweet coral-peach pink nose + distinct dark charcoal nostril wings (photo 1, 2, 4, 5!)
                RGBA.hex(0xE48B86).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                RGBA.hex(0x2B2827, 0.86).setStroke(in: ctx)
                ctx.setLineWidth(0.95); ctx.addPath(nose); ctx.strokePath()
                // Prominent dark nostril wing curves on left & right lower edges
                ctx.setLineWidth(1.35); ctx.setLineCap(.round)
                let nWingL = projectHead3D(x: -3.6, y: 9.8, z: 29.8, yawRad: yawRad, pitchRad: pitchRad).pt
                let nWingR = projectHead3D(x:  3.6, y: 9.8, z: 29.8, yawRad: yawRad, pitchRad: pitchRad).pt
                ctx.move(to: nWingL); ctx.addLine(to: p[8])
                ctx.move(to: nWingR); ctx.addLine(to: p[4])
                ctx.strokePath()
                // Subtle whisker-pad follicle dots on plump white peanut cheeks (photo 1, 3, 4, 5!)
                RGBA.hex(0x8E8B87, 0.36).setFill(in: ctx)
                for sign: CGFloat in [-1, 1] {
                    for (dx, dy): (CGFloat, CGFloat) in [(8.5, 11.8), (12.2, 12.6), (10.2, 14.8)] {
                        let wp = projectHead3D(x: sign * dx, y: dy, z: 28.6, yawRad: yawRad, pitchRad: pitchRad).pt
                        ctx.fillEllipse(in: CGRect(x: wp.x - 0.85, y: wp.y - 0.75, width: 1.7, height: 1.5))
                    }
                }
            } else if coat == .silverShaded {
                // Classic British Silver Shaded terracotta-rose nose with crisp dark charcoal nose liner!
                RGBA.hex(0xCE7272).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                RGBA.hex(0x36393E, 0.85).setStroke(in: ctx)
                ctx.setLineWidth(0.95); ctx.addPath(nose); ctx.strokePath()
            } else if coat == .tabbyNaonao {
                // Naonao signature ~38% larger plump bubblegum-pink nose (x: ±5.2, y: 7.2...12.4) + rosy nose-pad flush (Photo 2!)
                func NP(_ lx: CGFloat, _ ly: CGFloat, _ lz: CGFloat = 30.0) -> CGPoint {
                    projectHead3D(x: lx, y: ly, z: lz, yawRad: yawRad, pitchRad: pitchRad).pt
                }
                let flushPt = NP(0, 10.2, 29.7)
                drawRadialGlow(in: ctx, center: flushPt, radius: 9.8, color: RGBA.hex(0xF7B2BE, 0.30))
                RGBA.hex(0xF7B2BE, 0.38).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: flushPt.x - 8.2, y: flushPt.y - 5.2, width: 16.4, height: 10.4))

                let nL    = NP(-4.8, 8.0)
                let nTopL = NP(-2.8, 7.2)
                let nTopR = NP( 2.8, 7.2)
                let nR    = NP( 4.8, 8.0)
                let nOutR = NP( 5.4, 8.8)
                let nLowR = NP( 2.1, 12.0)
                let nTip  = NP( 0.0, 12.4)
                let nLowL = NP(-2.1, 12.0)
                let nOutL = NP(-5.4, 8.8)

                let bigNose = CGMutablePath()
                bigNose.move(to: nL)
                bigNose.addCurve(to: nR, control1: nTopL, control2: nTopR)
                bigNose.addCurve(to: nTip, control1: nOutR, control2: nLowR)
                bigNose.addCurve(to: nL, control1: nLowL, control2: nOutL)
                bigNose.closeSubpath()

                RGBA.hex(0xF598A6).setFill(in: ctx)
                ctx.addPath(bigNose); ctx.fillPath()

                // Soft dewy highlight across Naonao's plump pink nose top
                let nSheen = NP(0, 8.2, 30.1)
                RGBA.hex(0xFFD0D9, 0.50).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: nSheen.x - 2.6, y: nSheen.y - 0.85, width: 5.2, height: 1.7))

                RGBA.hex(0xC46E7B, 0.88).setStroke(in: ctx)
                ctx.setLineWidth(1.00); ctx.addPath(bigNose); ctx.strokePath()

                // Delicate rose nostril wing accents
                ctx.setLineWidth(1.15); ctx.setLineCap(.round)
                for sgn: CGFloat in [-1, 1] {
                    ctx.move(to: NP(sgn * 3.8, 9.6, 30.0))
                    ctx.addLine(to: NP(sgn * 2.1, 10.9, 30.0))
                }
                ctx.strokePath()

                RGBA.hex(0x9E978F, 0.32).setFill(in: ctx)
                for sign: CGFloat in [-1, 1] {
                    for (dx, dy): (CGFloat, CGFloat) in [(7.6, 12.4), (10.6, 13.1), (9.0, 15.0)] {
                        let wp = projectHead3D(x: sign * dx, y: dy, z: 28.6, yawRad: yawRad, pitchRad: pitchRad).pt
                        ctx.fillEllipse(in: CGRect(x: wp.x - 0.76, y: wp.y - 0.68, width: 1.52, height: 1.36))
                    }
                }
            } else if coat == .tabbyMittens {
                // Dragon Li warm brick-terracotta nose with dark tabby nose rim!
                RGBA.hex(0x885245).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                RGBA.hex(0x201E1C, 0.88).setStroke(in: ctx)
                ctx.setLineWidth(0.95); ctx.addPath(nose); ctx.strokePath()
            } else if coat == .munchkinDobby {
                // Dobby's terracotta-pink nose (#D98A82) framed with crisp #221F1E rim!
                RGBA.hex(0xD98A82).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                RGBA.hex(0x221F1E, 0.90).setStroke(in: ctx)
                ctx.setLineWidth(0.98); ctx.addPath(nose); ctx.strokePath()
                ctx.setLineWidth(1.20); ctx.setLineCap(.round)
                let nWingL = projectHead3D(x: -3.4, y: 9.7, z: 29.8, yawRad: yawRad, pitchRad: pitchRad).pt
                let nWingR = projectHead3D(x:  3.4, y: 9.7, z: 29.8, yawRad: yawRad, pitchRad: pitchRad).pt
                ctx.move(to: nWingL); ctx.addLine(to: p[8])
                ctx.move(to: nWingR); ctx.addLine(to: p[4])
                ctx.strokePath()
            } else if coat == .goldenDatou {
                // Datou's sakura-pink nose + signature tiny dark beauty mole on upper-left edge (x = -1.6, y = 7.6, #4A3931, r ~ 1.05pt)!
                RGBA.hex(0xE9939B).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                RGBA.hex(0x6B553E, 0.78).setStroke(in: ctx)
                ctx.setLineWidth(0.92); ctx.addPath(nose); ctx.strokePath()
                let molePt = projectHead3D(x: -1.6, y: 7.6, z: 30.15, yawRad: yawRad, pitchRad: pitchRad).pt
                RGBA.hex(0x4A3931, 0.94).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: molePt.x - 1.05, y: molePt.y - 1.05, width: 2.10, height: 2.10))
            } else if coat == .ragdollTagore {
                // Tagore's jet-black wet nose (#161515) with crisp #3E3D3F glossy sheen!
                RGBA.hex(0x161515).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                let sheenPt = projectHead3D(x: -0.4, y: 8.9, z: 30.15, yawRad: yawRad, pitchRad: pitchRad).pt
                RGBA.hex(0x3E3D3F, 0.88).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: sheenPt.x - 1.9, y: sheenPt.y - 0.65, width: 3.8, height: 1.3))
                RGBA.hex(0x0D0C0C, 0.92).setStroke(in: ctx)
                ctx.setLineWidth(0.85); ctx.addPath(nose); ctx.strokePath()
            } else if coat == .blueWhiteGougou {
                // Gougou's solid pastel baby-sakura pink nose (#ECA0AA, zero spots!) + soft sheen (#FAD4DA) + dusky mauve-slate rim (#8E636C)
                RGBA.hex(0xECA0AA).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
                let sheenPt = projectHead3D(x: -0.2, y: 8.9, z: 30.15, yawRad: yawRad, pitchRad: pitchRad).pt
                RGBA.hex(0xFAD4DA, 0.72).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(x: sheenPt.x - 1.9, y: sheenPt.y - 0.65, width: 3.8, height: 1.3))
                RGBA.hex(0x8E636C, 0.82).setStroke(in: ctx)
                ctx.setLineWidth(0.95); ctx.addPath(nose); ctx.strokePath()
            } else {
                RGBA.hex(0xD98F9B).setFill(in: ctx)
                ctx.addPath(nose); ctx.fillPath()
            }
            if yawn < 0.15 && !suppressClosedMouth {
                if coat == .silverWuhua || coat == .blueWhiteGougou {
                    // Plump peanut-cheek 'ω' curves + tiny dark-rose parted center lip cleft!
                    let lipCenter = projectHead3D(x: 0, y: 14.8, z: 29.9, yawRad: yawRad, pitchRad: pitchRad).pt
                    let cleftL = projectHead3D(x: -2.4, y: 16.8, z: 29.5, yawRad: yawRad, pitchRad: pitchRad).pt
                    let cleftR = projectHead3D(x:  2.4, y: 16.8, z: 29.5, yawRad: yawRad, pitchRad: pitchRad).pt
                    let lowerPeek = projectHead3D(x: 0, y: 17.2, z: 29.4, yawRad: yawRad, pitchRad: pitchRad).pt

                    // Tiny parted dark-rose center mouth triangle under philtrum
                    let cleft = CGMutablePath()
                    cleft.move(to: lipCenter)
                    cleft.addLine(to: cleftR)
                    cleft.addQuadCurve(to: cleftL, control: lowerPeek)
                    cleft.closeSubpath()
                    (coat == .blueWhiteGougou ? RGBA.hex(0x6B4850, 0.72) : RGBA.hex(0x4A3638, 0.78)).setFill(in: ctx)
                    ctx.addPath(cleft); ctx.fillPath()

                    // Soft rounded peanut-pad 'ω' smile curves sweeping gently outward & up!
                    (coat == .blueWhiteGougou ? RGBA.hex(0x7D686E, 0.78) : RGBA.hex(0x464240, 0.76)).setStroke(in: ctx)
                    ctx.setLineWidth(1.20); ctx.setLineCap(.round); ctx.setLineJoin(.round)
                    ctx.move(to: p[17]); ctx.addLine(to: lipCenter)
                    ctx.move(to: p[10]); ctx.addCurve(to: lipCenter, control1: p[11], control2: p[12])
                    ctx.addCurve(to: p[16], control1: p[14], control2: p[15])
                    ctx.strokePath()
                } else {
                    let mouthCol: RGBA
                    switch coat {
                    case .tabbyMittens:  mouthCol = RGBA.hex(0x3D3732, 0.78)
                    case .tabbyNaonao:   mouthCol = RGBA.hex(0x594B47, 0.80)
                    case .munchkinDobby: mouthCol = RGBA.hex(0x58524C, 0.78)
                    case .goldenDatou:   mouthCol = RGBA.hex(0x5B4A3C, 0.80)
                    case .ragdollTagore: mouthCol = RGBA.hex(0x4E4037, 0.86)
                    case .silverShaded:  mouthCol = RGBA.hex(0x6D7278, 0.76)
                    default:             mouthCol = RGBA.hex(0x8B8C86, 0.78)
                    }
                    mouthCol.setStroke(in: ctx)
                    ctx.setLineWidth(1.15); ctx.setLineCap(.round); ctx.setLineJoin(.round)
                    ctx.move(to: p[17]); ctx.addLine(to: p[13])
                    ctx.move(to: p[10]); ctx.addCurve(to: p[13], control1: p[11], control2: p[12])
                    ctx.addCurve(to: p[16], control1: p[14], control2: p[15]); ctx.strokePath()
                }
            }
            ctx.restoreGState()
        }
    }

    static func drawEar3D(
        in ctx: CGContext,
        isLeft: Bool,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        fold: CGFloat,
        twitch: CGFloat,
        coat: CatCoatTheme,
        outlineOnly: Bool = false
    ) {
        let sign: CGFloat = isLeft ? -1.0 : 1.0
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

        let baseTilt: CGFloat
        let earLen: CGFloat
        let innerX: CGFloat
        let outerX: CGFloat
        let tipBaseX: CGFloat
        let tipSpread: CGFloat
        switch coat {
        case .chinchillaYige:
            baseTilt = 0.31; earLen = 22.0; innerX = 16.8; outerX = 43.2; tipBaseX = 32.0; tipSpread = 5.4
        case .munchkinDobby:
            baseTilt = 0.14; earLen = 29.0; innerX = 10.8; outerX = 36.8; tipBaseX = 25.0; tipSpread = 4.2
        case .goldenDatou:
            baseTilt = 0.21; earLen = 24.8; innerX = 14.2; outerX = 41.5; tipBaseX = 29.4; tipSpread = 5.0
        case .ragdollTagore:
            baseTilt = 0.14; earLen = 28.6; innerX = 11.8; outerX = 38.6; tipBaseX = 26.8; tipSpread = 4.6
        case .blueWhiteGougou:
            baseTilt = 0.12; earLen = 30.8; innerX = 10.4; outerX = 36.6; tipBaseX = 25.4; tipSpread = 4.1
        case .devonRex:
            baseTilt = 0.44; earLen = 40.5; innerX = 11.2; outerX = 41.2; tipBaseX = 29.5; tipSpread = 4.4
        case .exoticMimi:
            baseTilt = 0.28; earLen = 21.4; innerX = 15.5; outerX = 41.0; tipBaseX = 30.4; tipSpread = 5.2
        case .silverShaded:
            baseTilt = 0.18; earLen = 26.2; innerX = 12.5; outerX = 39.5; tipBaseX = 28.0; tipSpread = 4.8
        case .silverWuhua:
            baseTilt = 0.10; earLen = 32.2; innerX = 10.2; outerX = 37.2; tipBaseX = 25.8; tipSpread = 4.1
        case .tabbyNaonao:
            baseTilt = 0.08; earLen = 30.2; innerX = 7.6; outerX = 31.8; tipBaseX = 21.8; tipSpread = 3.6
        case .tabbyMittens:
            baseTilt = 0.03; earLen = 34.8; innerX = 7.8; outerX = 33.0; tipBaseX = 22.5; tipSpread = 3.2
        case .siamese:
            baseTilt = 0.14; earLen = 29.5; innerX = 10.0; outerX = 35.5; tipBaseX = 25.0; tipSpread = 4.2
        default:
            baseTilt = 0.06; earLen = 32.0; innerX = 9.0; outerX = 35.0; tipBaseX = 24.5; tipSpread = 3.8
        }

        let foldAngle = sign * (baseTilt + fold * (isDevon ? 0.22 : 0.34)) + twitch
        let tipDx = sin(foldAngle) * earLen
        let tipDy = -cos(foldAngle) * earLen

        let innerBaseY: CGFloat = isDevon ? -17.2 : ((isExotic || isYige) ? -13.6 : (isNaonao ? -14.6 : (isSiamese ? -16.5 : -16.0)))
        let outerBaseY: CGFloat
        if isDevon {
            outerBaseY = 0.8
        } else if isExotic || isYige {
            outerBaseY = -2.4
        } else if isChubby || isDatou {
            outerBaseY = -3.5
        } else if isGougou {
            outerBaseY = -4.3
        } else if isWuhua || isTagore || isDobby {
            outerBaseY = -4.2
        } else if isNaonao {
            outerBaseY = -4.0
        } else if isSiamese {
            outerBaseY = -4.5
        } else {
            outerBaseY = -5.0
        }
        let tipBaseY: CGFloat = isDevon ? -17.8 : ((isExotic || isYige) ? -16.2 : (isGougou ? -19.8 : (isNaonao ? -18.2 : (isSiamese ? -18.5 : -20.0))))
        let innerBase3D = projectHead3D(x: sign * innerX, y: innerBaseY, z: 0.0, yawRad: yawRad, pitchRad: pitchRad).pt
        let outerBase3D = projectHead3D(x: sign * outerX, y: outerBaseY, z: -2.0, yawRad: yawRad, pitchRad: pitchRad).pt
        let tip3D       = projectHead3D(x: sign * tipBaseX + tipDx, y: tipBaseY + tipDy, z: -3.0, yawRad: yawRad, pitchRad: pitchRad).pt

        // Soft plush rounded-tip feline ear (extra rounded for Exotic Mimi & Chinchilla Yige; jug-handle elf bat ear for Devon Rex!)
        let tipLeft  = CGPoint(x: tip3D.x - sign * tipSpread, y: tip3D.y + ((isExotic || isYige) ? 3.2 : 2.8))
        let tipRight = CGPoint(x: tip3D.x + sign * tipSpread, y: tip3D.y + ((isExotic || isYige) ? 3.5 : 3.2))

        let ear = CGMutablePath()
        ear.move(to: innerBase3D)
        ear.addQuadCurve(
            to: tipLeft,
            control: CGPoint(x: (innerBase3D.x + tipLeft.x) * 0.5 - sign * 1.5, y: (innerBase3D.y + tipLeft.y) * 0.5 - 2.0)
        )
        ear.addQuadCurve(to: tipRight, control: CGPoint(x: tip3D.x, y: tip3D.y - 2.2))
        ear.addQuadCurve(
            to: outerBase3D,
            control: CGPoint(
                x: (outerBase3D.x + tipRight.x) * 0.5 + sign * (isDevon ? 4.6 : 2.5),
                y: (outerBase3D.y + tipRight.y) * 0.5 + (isDevon ? 2.2 : -2.0)
            )
        )
        ear.closeSubpath()

        ctx.saveGState()
        if outlineOnly {
            blackOutlineRGBA.setStroke(in: ctx)
            ctx.setLineWidth(blackOutlineWidth * 2.0)
            ctx.setLineJoin(.round)
            ctx.setLineCap(.round)
            ctx.addPath(ear)
            ctx.strokePath()
            ctx.restoreGState()
            return
        }
        let earOuterFill: RGBA = isDevon ? RGBA.hex(0xF4ECE8) : (isYige ? RGBA.hex(0xF6F8FB) : (isGougou ? RGBA.hex(0x3A3F48) : earTailRGBA(coat)))
        earOuterFill.setFill(in: ctx)
        ctx.addPath(ear)
        ctx.fillPath()
        if isExotic {
            // Dark charcoal outer ear tips & plush rim on Exotic Mimi!
            ctx.saveGState()
            ctx.addPath(ear)
            ctx.clip()
            RGBA.hex(0x231C17, 0.72).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: tip3D.x - 10.5, y: tip3D.y - 5.5, width: 21.0, height: 12.5))
            ctx.restoreGState()
            RGBA.hex(0x231C17, 0.76).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.addPath(ear)
            ctx.strokePath()
        } else if isSlim || isNaonao || isDobby {
            // Crisp ear rim on Dragon Li & lighter frosted-cream Munchkin tabby ears
            (isDobby ? RGBA.hex(0x7D766E, 0.66) : RGBA.hex(0x1E1C1A, 0.72)).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.addPath(ear)
            ctx.strokePath()
        } else if isDatou {
            // Soft dark golden-tipped ear tips & warm rim on British Golden Datou!
            ctx.saveGState()
            ctx.addPath(ear)
            ctx.clip()
            RGBA.hex(0x6B553E, 0.55).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: tip3D.x - 9.5, y: tip3D.y - 4.8, width: 19.0, height: 11.0))
            ctx.restoreGState()
            RGBA.hex(0x6B553E, 0.64).setStroke(in: ctx)
            ctx.setLineWidth(1.10)
            ctx.addPath(ear)
            ctx.strokePath()
        } else if isTagore {
            // Warm cocoa-oatmeal ear-base blend + natural backlit frosted-oatmeal fur contour (#B8A38F, 0.58)
            // Keeps Tagore's seal-umber ears unmistakably legible on pitch-black (#000000) AND natural on white (#FFFFFF) desktops!
            ctx.saveGState()
            ctx.addPath(ear)
            ctx.clip()
            let earBaseMid = CGPoint(x: (innerBase3D.x + outerBase3D.x) * 0.5, y: (innerBase3D.y + outerBase3D.y) * 0.5 + 1.5)
            RGBA.hex(0x7D6350, 0.46).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: earBaseMid.x - 14.0, y: earBaseMid.y - 9.0, width: 28.0, height: 18.0))
            ctx.restoreGState()
            RGBA.hex(0xB8A38F, 0.58).setStroke(in: ctx)
            ctx.setLineWidth(1.25)
            ctx.addPath(ear)
            ctx.strokePath()
        } else if isGougou {
            // Deep British charcoal-slate ear rim (#262A31) on Gougou's alert ears
            RGBA.hex(0x262A31, 0.76).setStroke(in: ctx)
            ctx.setLineWidth(1.15)
            ctx.addPath(ear)
            ctx.strokePath()
        } else if isDevon {
            // Delicate shell-rose rim (#D5B8B4, 0.62) on Devon Rex's giant translucent pale-ivory elf ears
            RGBA.hex(0xD5B8B4, 0.62).setStroke(in: ctx)
            ctx.setLineWidth(1.05)
            ctx.addPath(ear)
            ctx.strokePath()
        } else if isChubby || isWuhua || isYige {
            (isYige ? RGBA.hex(0xB4BECC, 0.50) : (isWuhua ? RGBA.hex(0x9BA1AB, 0.50) : RGBA.hex(0x838992, 0.48))).setStroke(in: ctx)
            ctx.setLineWidth(1.0)
            ctx.addPath(ear)
            ctx.strokePath()
        }

        // Inner ear hollow for Siamese & all custom home cats
        if isSiamese || isCustomHomeCat(coat) {
            if isDevon {
                // Wide 82% translucent shell-rose inner ear aperture + 2 delicate concha cartilage arcs!
                let inI = CGPoint(x: innerBase3D.x + (tip3D.x - innerBase3D.x) * 0.14 + sign * 1.4,
                                  y: innerBase3D.y + (tip3D.y - innerBase3D.y) * 0.10)
                let outI = CGPoint(x: outerBase3D.x + (tip3D.x - outerBase3D.x) * 0.12 - sign * 2.0,
                                   y: outerBase3D.y + (tip3D.y - outerBase3D.y) * 0.12)
                let tipI = CGPoint(x: (innerBase3D.x + outerBase3D.x) * 0.09 + tip3D.x * 0.82,
                                   y: (innerBase3D.y + outerBase3D.y) * 0.09 + tip3D.y * 0.82 + 1.4)
                let inner = CGMutablePath()
                inner.move(to: inI)
                inner.addQuadCurve(to: tipI, control: CGPoint(x: (inI.x + tipI.x) * 0.5 - sign * 1.0, y: (inI.y + tipI.y) * 0.5 - 1.2))
                inner.addQuadCurve(to: outI, control: CGPoint(x: (outI.x + tipI.x) * 0.5 + sign * 3.4, y: (outI.y + tipI.y) * 0.5 + 1.6))
                inner.closeSubpath()

                ctx.saveGState()
                ctx.addPath(inner)
                ctx.clip()
                if let grad = devonInnerEarGradient {
                    let baseMid = CGPoint(x: (inI.x + outI.x) * 0.5, y: (inI.y + outI.y) * 0.5)
                    ctx.drawLinearGradient(grad, start: tipI, end: baseMid, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
                } else {
                    RGBA.hex(0xDF9596, 0.88).setFill(in: ctx)
                    ctx.addPath(inner)
                    ctx.fillPath()
                }
                // 2 delicate concha cartilage arcs (#B5656B, 0.40) inside the translucent pinna
                RGBA.hex(0xB5656B, 0.40).setStroke(in: ctx)
                ctx.setLineWidth(1.0)
                ctx.setLineCap(.round)
                let cA0 = CGPoint(x: inI.x * 0.72 + tipI.x * 0.28, y: inI.y * 0.72 + tipI.y * 0.28)
                let cA1 = CGPoint(x: outI.x * 0.78 + tipI.x * 0.22 - sign * 1.4, y: outI.y * 0.78 + tipI.y * 0.22)
                let cAC = CGPoint(x: (cA0.x + cA1.x) * 0.5 + sign * 1.6, y: (cA0.y + cA1.y) * 0.5 - 2.6)
                ctx.move(to: cA0)
                ctx.addQuadCurve(to: cA1, control: cAC)

                let cB0 = CGPoint(x: inI.x * 0.55 + outI.x * 0.45, y: inI.y * 0.55 + outI.y * 0.45 - 1.2)
                let cB1 = CGPoint(x: outI.x * 0.90 + tipI.x * 0.10 - sign * 0.6, y: outI.y * 0.90 + tipI.y * 0.10 - 0.5)
                let cBC = CGPoint(x: (cB0.x + cB1.x) * 0.5 + sign * 1.2, y: (cB0.y + cB1.y) * 0.5 - 2.0)
                ctx.move(to: cB0)
                ctx.addQuadCurve(to: cB1, control: cBC)
                ctx.strokePath()
                ctx.restoreGState()
            } else {
            let inI = CGPoint(x: innerBase3D.x + (tip3D.x - innerBase3D.x) * 0.24 + sign * 3.0,
                              y: innerBase3D.y + (tip3D.y - innerBase3D.y) * 0.16)
            let outI = CGPoint(x: outerBase3D.x + (tip3D.x - outerBase3D.x) * 0.20 - sign * 3.8,
                               y: outerBase3D.y + (tip3D.y - outerBase3D.y) * 0.18)
            let tipI = CGPoint(x: (innerBase3D.x + outerBase3D.x) * 0.16 + tip3D.x * 0.68,
                               y: (innerBase3D.y + outerBase3D.y) * 0.14 + tip3D.y * 0.72 + 2.5)
            let inner = CGMutablePath()
            inner.move(to: inI)
            inner.addQuadCurve(to: tipI, control: CGPoint(x: (inI.x + tipI.x) * 0.5 - sign * 0.8, y: (inI.y + tipI.y) * 0.5))
            inner.addQuadCurve(to: outI, control: CGPoint(x: (outI.x + tipI.x) * 0.5 + sign * 1.2, y: (outI.y + tipI.y) * 0.5))
            inner.closeSubpath()
            let innerCol: RGBA
            switch coat {
            case .siamese:        innerCol = siameseInnerEarRGBA
            case .exoticMimi:     innerCol = RGBA.hex(0xCBB59B, 0.78)
            case .tabbyNaonao:    innerCol = RGBA.hex(0xD8BCA3, 0.76)
            case .silverWuhua:    innerCol = RGBA.hex(0xECCED2, 0.86)
            case .silverShaded:   innerCol = RGBA(0.92, 0.84, 0.85, 0.78)
            case .chinchillaYige: innerCol = RGBA.hex(0xF2DCE0, 0.78)
            case .munchkinDobby:  innerCol = RGBA.hex(0xE6CFC6, 0.80)
            case .goldenDatou:    innerCol = RGBA.hex(0xF6F3EC, 0.95)
            case .ragdollTagore:  innerCol = RGBA.hex(0x9A786F, 0.86)
            case .blueWhiteGougou: innerCol = RGBA.hex(0xCFAEB5, 0.80)
            default:              innerCol = RGBA(0.68, 0.58, 0.50, 0.62)
            }
            innerCol.setFill(in: ctx)
            ctx.addPath(inner)
            ctx.fillPath()
            if isYige || isTagore {
                // Part 2 — Airy translucent inner-ear feather cushion + softly draped 2-lobe ear-opening tuft (ZERO stiff outward needles!)
                ctx.saveGState()
                ctx.addPath(inner)
                ctx.clip()
                let fluff = CGMutablePath()
                let fMid = CGPoint(x: (inI.x + outI.x) * 0.50, y: (inI.y + outI.y) * 0.48)
                let highBlend: CGFloat = isYige ? 0.66 : 0.58
                let fHigh = CGPoint(x: inI.x * (1.0 - highBlend) + tipI.x * highBlend, y: inI.y * (1.0 - highBlend) + tipI.y * highBlend)
                let fOuter = CGPoint(x: outI.x * 0.62 + tipI.x * 0.38, y: outI.y * 0.62 + tipI.y * 0.38)
                fluff.move(to: inI)
                fluff.addQuadCurve(to: fHigh, control: CGPoint(x: fMid.x - sign * 2.0, y: fMid.y - 4.2))
                fluff.addQuadCurve(to: fOuter, control: CGPoint(x: fMid.x + sign * 2.4, y: fMid.y - 2.6))
                fluff.addLine(to: outI)
                fluff.closeSubpath()
                (isYige ? RGBA.hex(0xFFFFFF, 0.80) : RGBA.hex(0xEFE7DC, 0.72)).setFill(in: ctx)
                ctx.addPath(fluff)
                ctx.fillPath()
                ctx.restoreGState()

                // Softly draped 2-lobe ear-canal furnishing tuft extending ONLY 1.5–2.8pt past outer ear rim + 2 delicate silk strands
                let outVecX = outerBase3D.x - innerBase3D.x
                let outVecY = outerBase3D.y - innerBase3D.y
                let outLen = max(0.001, hypot(outVecX, outVecY))
                let ux = outVecX / outLen
                let uy = outVecY / outLen
                let px = -uy * sign
                let py = ux * sign

                let tuftFill: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.86) : RGBA.hex(0xEFE7DC, 0.78)
                let tuftRim: RGBA = isYige ? RGBA.hex(0xB8C2D0, 0.20) : RGBA.hex(0x9A8573, 0.20)
                let strandStroke: RGBA = isYige ? RGBA.hex(0xFFFFFF, 0.52) : RGBA.hex(0xF2EAE0, 0.46)

                let tuftConfigs: [(vEdge: CGFloat, pastOut: CGFloat, droop: CGFloat, halfBase: CGFloat)] = isYige
                    ? [(0.42, 2.8, 2.4, 2.1), (0.22, 2.0, 3.2, 1.8)]
                    : [(0.42, 2.0, 2.2, 2.0), (0.22, 1.5, 3.0, 1.7)]

                ctx.saveGState()
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                for tc in tuftConfigs {
                    let rootPt = CGPoint(
                        x: inI.x * (1.0 - tc.vEdge * 0.65) + tipI.x * (tc.vEdge * 0.65) + ux * 1.2,
                        y: inI.y * (1.0 - tc.vEdge * 0.65) + tipI.y * (tc.vEdge * 0.65) + uy * 1.2
                    )
                    let outerEdgePt = CGPoint(
                        x: outerBase3D.x * (1.0 - tc.vEdge) + tipRight.x * tc.vEdge,
                        y: outerBase3D.y * (1.0 - tc.vEdge) + tipRight.y * tc.vEdge
                    )
                    let tipPt = CGPoint(
                        x: outerEdgePt.x + ux * tc.pastOut,
                        y: outerEdgePt.y + uy * tc.pastOut + tc.droop
                    )
                    let baseTop = CGPoint(x: rootPt.x + px * tc.halfBase, y: rootPt.y + py * tc.halfBase)
                    let baseBot = CGPoint(x: rootPt.x - px * tc.halfBase, y: rootPt.y - py * tc.halfBase)
                    let midX = (rootPt.x + tipPt.x) * 0.54
                    let midY = (rootPt.y + tipPt.y) * 0.50 - 0.8
                    let ctrlTop = CGPoint(x: midX + px * (tc.halfBase * 0.60), y: midY + py * (tc.halfBase * 0.60))
                    let ctrlBot = CGPoint(x: midX - px * (tc.halfBase * 0.42), y: midY - py * (tc.halfBase * 0.42) + 1.1)

                    let tuft = CGMutablePath()
                    tuft.move(to: baseTop)
                    tuft.addQuadCurve(to: tipPt, control: ctrlTop)
                    tuft.addQuadCurve(to: baseBot, control: ctrlBot)
                    tuft.closeSubpath()

                    tuftFill.setFill(in: ctx)
                    ctx.addPath(tuft)
                    ctx.fillPath()

                    tuftRim.setStroke(in: ctx)
                    ctx.setLineWidth(0.72)
                    ctx.move(to: baseTop)
                    ctx.addQuadCurve(to: tipPt, control: ctrlTop)
                    ctx.addQuadCurve(to: baseBot, control: ctrlBot)
                    ctx.strokePath()

                    // Delicate curved silk strand sweeping from medial ear hollow into the draped tip
                    strandStroke.setStroke(in: ctx)
                    ctx.setLineWidth(0.85)
                    ctx.move(to: rootPt)
                    ctx.addQuadCurve(to: tipPt, control: CGPoint(x: midX, y: midY - 0.5))
                    ctx.strokePath()
                }
                ctx.restoreGState()
            } else if isDatou {
                // Lush combed snow-white inner-ear fur cushion filling Datou's British Golden Shaded ear hollow!
                ctx.saveGState()
                ctx.addPath(inner)
                ctx.clip()
                let dMedHigh = CGPoint(x: inI.x * 0.16 + tipI.x * 0.84, y: inI.y * 0.16 + tipI.y * 0.84)
                let dLatHigh = CGPoint(x: outI.x * 0.22 + tipI.x * 0.78, y: outI.y * 0.22 + tipI.y * 0.78)
                let dCrestMid = CGPoint(x: (dMedHigh.x + dLatHigh.x) * 0.5, y: (dMedHigh.y + dLatHigh.y) * 0.5 - 1.2)
                let datouFluff = CGMutablePath()
                datouFluff.move(to: inI)
                datouFluff.addLine(to: dMedHigh)
                datouFluff.addQuadCurve(to: dLatHigh, control: dCrestMid)
                datouFluff.addLine(to: outI)
                datouFluff.closeSubpath()
                RGBA.hex(0xFFFFFF, 0.95).setFill(in: ctx)
                ctx.addPath(datouFluff)
                ctx.fillPath()

                // 2 subtle warm-ivory fur-comb depth curves so the white inner-ear fur reads soft & dimensional
                RGBA.hex(0xDDD6CA, 0.42).setStroke(in: ctx)
                ctx.setLineWidth(0.90)
                ctx.setLineCap(.round)
                let comb1Start = CGPoint(x: inI.x * 0.68 + tipI.x * 0.32, y: inI.y * 0.68 + tipI.y * 0.32)
                let comb1End = CGPoint(x: outI.x * 0.72 + tipI.x * 0.28, y: outI.y * 0.72 + tipI.y * 0.28)
                ctx.move(to: comb1Start)
                ctx.addQuadCurve(to: comb1End, control: CGPoint(x: (comb1Start.x + comb1End.x) * 0.5, y: (comb1Start.y + comb1End.y) * 0.5 - 1.8))
                let comb2Start = CGPoint(x: inI.x * 0.42 + tipI.x * 0.58, y: inI.y * 0.42 + tipI.y * 0.58)
                let comb2End = CGPoint(x: outI.x * 0.48 + tipI.x * 0.52, y: outI.y * 0.48 + tipI.y * 0.52)
                ctx.move(to: comb2Start)
                ctx.addQuadCurve(to: comb2End, control: CGPoint(x: (comb2Start.x + comb2End.x) * 0.5, y: (comb2Start.y + comb2End.y) * 0.5 - 1.4))
                ctx.strokePath()

                // 3 soft combed snow-white ear-furnishing strokes fanning horizontally across the ear opening
                RGBA.hex(0xFFFFFF, 0.96).setStroke(in: ctx)
                ctx.setLineWidth(1.55)
                ctx.setLineCap(.round)
                for (frac, endLat) in [(CGFloat(0.20), CGFloat(0.76)), (CGFloat(0.42), CGFloat(0.68)), (CGFloat(0.64), CGFloat(0.56))] {
                    let sPt = CGPoint(x: inI.x * (1.0 - frac) + tipI.x * frac, y: inI.y * (1.0 - frac) + tipI.y * frac)
                    let ePt = CGPoint(x: sPt.x * (1.0 - endLat) + (outI.x * (1.0 - frac * 0.85) + tipI.x * (frac * 0.85)) * endLat,
                                      y: sPt.y * (1.0 - endLat) + (outI.y * (1.0 - frac * 0.85) + tipI.y * (frac * 0.85)) * endLat - 0.6)
                    ctx.move(to: sPt)
                    ctx.addQuadCurve(to: ePt, control: CGPoint(x: (sPt.x + ePt.x) * 0.5, y: (sPt.y + ePt.y) * 0.5 - 1.1))
                }
                ctx.strokePath()
                ctx.restoreGState()
            } else if isWuhua || isExotic || isNaonao || isDobby || isGougou {
                let tuftCol: RGBA = isGougou
                    ? RGBA.hex(0xF5F6F8, 0.88)
                    : (isExotic
                        ? RGBA.hex(0xEFE6D8, 0.88)
                        : (isDobby ? RGBA.hex(0xF8F7F3, 0.86) : (isNaonao ? RGBA.hex(0xF6F2E8, 0.80) : RGBA.hex(0xFAF9F7, 0.88))))
                tuftCol.setStroke(in: ctx)
                ctx.setLineWidth(1.45)
                ctx.setLineCap(.round)
                ctx.move(to: CGPoint(x: inI.x + sign * 0.8, y: inI.y + 1.5))
                ctx.addLine(to: CGPoint(x: (inI.x + outI.x) * 0.52, y: (inI.y + outI.y) * 0.5 - 3.0))
                if isExotic {
                    ctx.move(to: CGPoint(x: inI.x + sign * 2.2, y: inI.y + 3.2))
                    ctx.addLine(to: CGPoint(x: (inI.x + outI.x) * 0.58, y: (inI.y + outI.y) * 0.5 - 0.6))
                }
                ctx.strokePath()
            }
            }
        }
        ctx.restoreGState()
    }

    private static func drawEye3D(
        in ctx: CGContext,
        isLeft: Bool,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        physics: CatPhysics,
        eyeTheme: EyeColorTheme,
        coat: CatCoatTheme
    ) {
        let sign: CGFloat = isLeft ? -1.0 : 1.0
        let eyeRGBA = eyePrimaryRGBA(eyeTheme)

        // Eye sits on the front surface of the 3D head sphere
        let eyeX: CGFloat
        let eyeY: CGFloat
        switch coat {
        case .goldenDatou:    eyeX = 19.6; eyeY = -1.8
        case .exoticMimi:     eyeX = 19.2; eyeY = -1.8
        case .chinchillaYige: eyeX = 19.0; eyeY = -2.2
        case .silverWuhua:     eyeX = 18.8; eyeY = -2.2
        case .blueWhiteGougou: eyeX = 18.4; eyeY = -2.0
        case .ragdollTagore:   eyeX = 18.2; eyeY = -2.0
        case .devonRex:        eyeX = 18.2; eyeY = -1.6
        case .munchkinDobby:  eyeX = 17.6; eyeY = -2.0
        case .tabbyNaonao:    eyeX = 15.6; eyeY = -2.0
        default:              eyeX = 17.2; eyeY = -2.0
        }
        let proj = projectHead3D(x: sign * eyeX, y: eyeY, z: 27.5, yawRad: yawRad, pitchRad: pitchRad)

        // Authentic spherical foreshortening: the eye turning away toward the edge narrows horizontally!
        let eyeNormalAngle = yawRad + sign * 0.34
        let foreshortenX = max(0.64, min(1.06, cos(eyeNormalAngle) / cos(0.34)))
        let foreshortenY = max(0.78, min(1.03, cos(pitchRad * 0.85)))

        ctx.saveGState()
        ctx.translateBy(x: proj.pt.x, y: proj.pt.y)
        ctx.scaleBy(x: foreshortenX, y: foreshortenY)

        // Mode 0: Dizzy spinning spiral eyes (@ @) — appear AFTER initial golden stars warning (>0.28) or shake-dizzy (>0.12)!
        let dizzy = max(0, min(1, physics.dizzyIntensity.value))
        let scruffDizzy = max(0, min(1, physics.scruffDizzyIntensity.value))
        if dizzy > 0.28 || scruffDizzy > 0.12 {
            let dizzyRx: CGFloat = (coat == .exoticMimi) ? 8.6 : 11.5
            let dizzyRy: CGFloat = (coat == .exoticMimi) ? 8.2 : 11.0
            let spiralBase: CGFloat = (coat == .exoticMimi) ? 0.8 : 1.0
            let spiralMax: CGFloat = (coat == .exoticMimi) ? 6.3 : 8.6
            ctx.setFillColor(red: 0.98, green: 0.98, blue: 0.96, alpha: 0.95)
            ctx.fillEllipse(in: CGRect(x: -dizzyRx, y: -dizzyRy, width: dizzyRx * 2.0, height: dizzyRy * 2.0))
            ctx.setStrokeColor(red: 0.14, green: 0.14, blue: 0.18, alpha: 0.95)
            ctx.setLineWidth((coat == .exoticMimi) ? 1.55 : 1.85)
            ctx.setLineCap(.round)
            let spiral = CGMutablePath()
            let spin = physics.dizzyPhase * (isLeft ? 1.0 : -1.0)
            for step in 0...42 {
                let t = CGFloat(step) / 42.0
                let theta = spin + t * .pi * 5.2
                let rad = spiralBase + t * spiralMax
                let px = cos(theta) * rad
                let py = sin(theta) * rad
                if step == 0 { spiral.move(to: CGPoint(x: px, y: py)) }
                else { spiral.addLine(to: CGPoint(x: px, y: py)) }
            }
            ctx.addPath(spiral)
            ctx.strokePath()
            ctx.restoreGState()
            return
        }

        let isDarkEyeArea = (coat == .classicBlack || coat == .siamese || coat == .tabbyMittens || coat == .ragdollTagore)

        // Mode 0b: Milkee .snackMunch happy `> <` & blissful curved foodie eyes during bites!
        if physics.isSoloPlaying && physics.soloPlayKind == .snackMunch && physics.snackCheekPuff > 0.16 {
            if coat == .ragdollTagore {
                RGBA.hex(0x85786E, 0.96).setStroke(in: ctx)
            } else if coat == .blueWhiteGougou {
                RGBA.hex(0x16181C, 0.95).setStroke(in: ctx)
            } else if coat == .devonRex {
                RGBA.hex(0x221712, 0.94).setStroke(in: ctx)
            } else if isDarkEyeArea {
                eyeRGBA.setStroke(in: ctx)
            } else {
                RGBA.hex(0x2B2928, 0.94).setStroke(in: ctx)
            }
            ctx.setLineWidth((coat == .exoticMimi) ? 2.25 : 2.55)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            let bitePulse = abs(sin(physics.snackMunchPhase))
            if physics.snackCheekPuff > 0.34 && bitePulse > 0.42 {
                // Happy `> <` chomping eyes!
                let outerX = sign * ((coat == .exoticMimi) ? 8.2 : 10.6)
                let innerX = -sign * ((coat == .exoticMimi) ? 5.2 : 6.8)
                ctx.move(to: CGPoint(x: outerX, y: -4.4))
                ctx.addQuadCurve(to: CGPoint(x: innerX, y: 0.6), control: CGPoint(x: (outerX + innerX) * 0.5, y: -1.6))
                ctx.addQuadCurve(to: CGPoint(x: outerX, y: 5.2), control: CGPoint(x: (outerX + innerX) * 0.5, y: 2.8))
            } else {
                // Blissful upward-curved `⁀ ⁀` crescent foodie eyes!
                let munchHalfW: CGFloat = (coat == .exoticMimi) ? 8.6 : 11.2
                ctx.move(to: CGPoint(x: -munchHalfW, y: 2.2))
                ctx.addQuadCurve(to: CGPoint(x: munchHalfW, y: 2.2), control: CGPoint(x: 0, y: (coat == .exoticMimi) ? -5.0 : -6.4))
            }
            ctx.strokePath()
            ctx.restoreGState()
            return
        }

        // Mode 1: Happy closed eyes (petting head & Duo snuggle!)
        if physics.isHappyClosedEyes {
            if coat == .ragdollTagore {
                RGBA.hex(0x85786E, 0.96).setStroke(in: ctx)
            } else if coat == .blueWhiteGougou {
                RGBA.hex(0x16181C, 0.95).setStroke(in: ctx)
            } else if coat == .devonRex {
                RGBA.hex(0x221712, 0.94).setStroke(in: ctx)
            } else if isDarkEyeArea {
                eyeRGBA.setStroke(in: ctx)
            } else {
                RGBA.hex(0x2F2D2B, 0.92).setStroke(in: ctx)
            }
            let happyHalfW: CGFloat = (coat == .exoticMimi) ? 8.6 : 11.5
            ctx.setLineWidth((coat == .exoticMimi) ? 2.35 : 2.6)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -happyHalfW, y: 1.0))
            ctx.addQuadCurve(
                to: CGPoint(x: happyHalfW, y: 1.0),
                control: CGPoint(x: sign * 1.2, y: (coat == .exoticMimi) ? 3.0 : 3.6)
            )
            ctx.strokePath()
            ctx.restoreGState()
            return
        }

        // Mode 2: Blissful half-squint (petting back/body!)
        if physics.isBlissfulSquint {
            let squintHalfW: CGFloat = (coat == .exoticMimi) ? 8.6 : 11.5
            let squintBotY: CGFloat = (coat == .exoticMimi) ? 3.8 : 4.8
            eyeRGBA.setFill(in: ctx)
            let slit = CGMutablePath()
            slit.move(to: CGPoint(x: -squintHalfW, y: -0.5))
            slit.addQuadCurve(to: CGPoint(x: squintHalfW, y: -0.5), control: CGPoint(x: 0, y: 0.6))
            slit.addQuadCurve(to: CGPoint(x: -squintHalfW, y: -0.5), control: CGPoint(x: 0, y: squintBotY))
            slit.closeSubpath()
            ctx.addPath(slit)
            ctx.fillPath()
            if !isDarkEyeArea || coat == .ragdollTagore {
                (coat == .ragdollTagore ? RGBA.hex(0x85786E, 0.94) : (coat == .blueWhiteGougou ? RGBA.hex(0x16181C, 0.95) : (coat == .devonRex ? RGBA.hex(0x221712, 0.94) : RGBA.hex(0x2F2D2B, 0.92)))).setStroke(in: ctx)
                ctx.setLineWidth((coat == .exoticMimi) ? 2.0 : 2.2)
                ctx.setLineCap(.round)
                ctx.move(to: CGPoint(x: -squintHalfW, y: -0.5))
                ctx.addQuadCurve(to: CGPoint(x: squintHalfW, y: -0.5), control: CGPoint(x: 0, y: 0.6))
                ctx.strokePath()
            }
            ctx.restoreGState()
            return
        }

        let hunt = max(0, min(1, physics.huntIntensity.value))

        // Subtle feline eye angle (straightens slightly when wide-eyed hunting; ~6° pixie slant on Devon Rex!)
        let baseEyeAngle: CGFloat = (coat == .devonRex) ? 0.105 : ((coat == .exoticMimi) ? 0.025 : ((coat == .blueWhiteGougou) ? 0.055 : 0.06))
        ctx.rotate(by: sign * (baseEyeAngle * (1.0 - hunt * 0.6)))

        // Eyes grow rounder & slightly larger in full hunting focus!
        let isSiameseEye = (coat == .siamese && eyeTheme == .siameseBlue)
        let isExoticEye = (coat == .exoticMimi)
        let isNaonaoEye = (coat == .tabbyNaonao)
        let isBritishRound = (coat == .silverShaded || coat == .goldenDatou)
        let isWuhuaEye = (coat == .silverWuhua)
        let isYigeEye = (coat == .chinchillaYige)
        let isDobbyEye = (coat == .munchkinDobby)
        let isTagoreEye = (coat == .ragdollTagore)
        let isGougouEye = (coat == .blueWhiteGougou)
        let isDevonEye = (coat == .devonRex)
        let rx: CGFloat = isDevonEye
            ? (12.6 + hunt * 0.9)
            : (isWuhuaEye
                ? (12.0 + hunt * 0.9)
                : (isExoticEye ? (9.0 + hunt * 0.85) : (coat == .goldenDatou ? (12.4 + hunt * 1.0) : (isYigeEye ? (12.2 + hunt * 0.9) : (isBritishRound ? (12.2 + hunt * 1.0) : (isTagoreEye ? (12.0 + hunt * 1.0) : (isDobbyEye ? (11.8 + hunt * 1.0) : (isGougouEye ? (11.6 + hunt * 1.1) : (isNaonaoEye ? (10.4 + hunt * 0.95) : (isSiameseEye ? 11.4 + hunt * 1.3 : 12.0 + hunt * 1.1))))))))))
        let ry: CGFloat = isDevonEye
            ? (11.0 + hunt * 1.5)
            : (isWuhuaEye
                ? (11.5 + hunt * 1.2)
                : (isExoticEye ? (8.2 + hunt * 1.15) : (isYigeEye ? (11.6 + hunt * 1.2) : (isBritishRound ? (11.6 + hunt * 1.4) : (isTagoreEye ? (11.2 + hunt * 1.3) : (isDobbyEye ? (11.2 + hunt * 1.3) : (isGougouEye ? (11.0 + hunt * 1.4) : (isNaonaoEye ? (9.9 + hunt * 1.35) : (isSiameseEye ? 9.8 + hunt * 2.0 : 10.8 + hunt * 1.8)))))))))
        let eyeRect = CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2)
        let rawClosure = max(0, min(1, physics.effectiveEyeClosure))
        // Exotic Mimi signature: subtle ~1.35pt relaxed upper-lid hood when awake (< 0.6) for that sleepy-bossy Exotic gaze!
        let closure: CGFloat = (isExoticEye && rawClosure < 0.6)
            ? min(1.0, max(rawClosure, (1.35 / (2.0 * ry)) * (1.0 - hunt * 0.65) + rawClosure * 0.86))
            : rawClosure
        let anger = max(0, min(1, physics.angerIntensity.value))

        // Diagonal clip polygon for angry furrowed V-brow so real forehead fur/stripes show through cleanly!
        let angryCut: CGMutablePath? = anger > 0.15 ? {
            let drop = (isExoticEye ? 5.6 : 7.5) * anger
            let topInY: CGFloat = isExoticEye ? -4.8 : -6.5
            let topOutY: CGFloat = isExoticEye ? -5.6 : -7.5
            let cut = CGMutablePath()
            cut.move(to: CGPoint(x: -sign * (rx + 4.0), y: topInY + drop))
            cut.addLine(to: CGPoint(x: sign * (rx + 4.0), y: topOutY))
            cut.addLine(to: CGPoint(x: sign * (rx + 4.0), y: ry + 4.0))
            cut.addLine(to: CGPoint(x: -sign * (rx + 4.0), y: ry + 4.0))
            cut.closeSubpath()
            return cut
        }() : nil

        // Signature dark eyeliner rim on custom home cats (bold #141617 kohl liner for Chinchilla Yige!)
        if isCustomHomeCat(coat) && closure < 0.85 {
            ctx.saveGState()
            if let cut = angryCut {
                ctx.addPath(cut)
                ctx.clip()
            }
            if closure > 0 {
                ctx.clip(to: CGRect(x: -rx - 3, y: -ry - 2 + (2 * ry + 4) * closure,
                                    width: 2 * rx + 6, height: (2 * ry + 4) * (1 - closure)))
            }
            let linerCol: RGBA
            switch coat {
            case .chinchillaYige: linerCol = RGBA.hex(0x181A1C, 0.96)
            case .silverWuhua:    linerCol = RGBA.hex(0x1B1D1E, 0.90)
            case .exoticMimi:     linerCol = RGBA.hex(0x1A1512, 0.92)
            case .silverShaded:   linerCol = RGBA.hex(0x1C1D1A, 0.92)
            case .goldenDatou:    linerCol = RGBA.hex(0x1E1915, 0.90)
            case .munchkinDobby:   linerCol = RGBA.hex(0x1B1917, 0.90)
            case .blueWhiteGougou: linerCol = RGBA.hex(0x181A1E, 0.95)
            case .devonRex:        linerCol = isLeft ? RGBA.hex(0x8C6266, 0.88) : RGBA.hex(0x221712, 0.94)
            default:               linerCol = RGBA.hex(0x161514, 0.90)
            }
            let linerDx: CGFloat = isYigeEye ? -1.68 : (isExoticEye ? -1.30 : -1.50)
            let linerDy: CGFloat = isYigeEye ? -1.58 : (isExoticEye ? -1.22 : -1.42)
            linerCol.setFill(in: ctx)
            ctx.fillEllipse(in: eyeRect.insetBy(dx: linerDx, dy: linerDy))
            ctx.restoreGState()
        }

        // Clip to the visible opening before painting any iris/pupil pixels.
        // Painting a lid over an antialiased oval leaves a colored fringe.
        if closure < 1 {
            ctx.saveGState()
            ctx.addEllipse(in: eyeRect)
            ctx.clip()

            if closure > 0 {
                ctx.clip(to: CGRect(x: -rx - 2, y: -ry + 2 * ry * closure,
                                    width: 2 * rx + 4, height: 2 * ry * (1 - closure)))
            }
            if let cut = angryCut {
                ctx.addPath(cut)
                ctx.clip()
            }

        // Luminous iris (blitted from @4x 104x104 BGRA8888 sprite cache!)
        if let irisSprite = cachedIrisSprite(for: eyeTheme) {
            ctx.saveGState()
            ctx.translateBy(x: -rx, y: ry)
            ctx.scaleBy(x: 1.0, y: -1.0)
            ctx.draw(irisSprite, in: CGRect(x: 0, y: 0, width: rx * 2.0, height: ry * 2.0))
            ctx.restoreGState()
        } else {
            eyeRGBA.setFill(in: ctx)
            ctx.fill(eyeRect)
        }

        // Pupil morphs smoothly from vertical almond/oval -> HUGE round black boba pupil when hunting!
        let gaze = physics.eyeGaze.point
        let gazeScale: CGFloat = isExoticEye ? 0.74 : (isNaonaoEye ? 0.88 : 1.0)
        let pScale = physics.pupilScale.value
        let isMimiPupil = (isExoticEye || eyeTheme == .mimiCopperAmber)
        let isNaonaoPupil = (isNaonaoEye || eyeTheme == .naonaoJadeGreen)
        let isYigePupil = (isYigeEye || eyeTheme == .yigeEmerald)
        let isDobbyPupil = (isDobbyEye || eyeTheme == .dobbySeafoam)
        let isTagorePupil = (isTagoreEye || eyeTheme == .tagoreOceanBlue)
        let isGougouPupil = (isGougouEye || eyeTheme == .gougouGoldenAmber)
        let isDevonPupil = (isDevonEye || eyeTheme == .devonOliveAmber)
        let basePupilW: CGFloat = isDevonPupil
            ? 7.6
            : (isYigePupil
                ? 6.2
                : (isWuhuaEye ? 14.0 : (isMimiPupil ? 7.4 : (isBritishRound ? 9.4 : (isDobbyPupil ? 8.4 : (isTagorePupil ? 7.8 : (isGougouPupil ? 6.6 : (isNaonaoPupil ? 7.6 : 5.0))))))))
        let basePupilH: CGFloat = isDevonPupil
            ? 13.8
            : (isYigePupil
                ? 13.6
                : (isWuhuaEye ? 16.4 : (isMimiPupil ? 10.5 : (isBritishRound ? 14.6 : (isDobbyPupil ? 13.8 : (isTagorePupil ? 14.0 : (isGougouPupil ? 13.8 : (isNaonaoPupil ? 12.4 : 13.5))))))))
        let normalW: CGFloat = basePupilW * pScale
        let normalH: CGFloat = basePupilH * min(1.12, pScale)
        let huntDiameter: CGFloat = isDevonPupil ? 19.2 : (isWuhuaEye ? 20.2 : (isMimiPupil ? 13.4 : (isGougouPupil ? 18.4 : (isNaonaoEye ? 16.8 : 18.8))))
        let pupilW = normalW + (huntDiameter - normalW) * hunt
        let pupilH = normalH + (huntDiameter - normalH) * hunt
        // Cross-eyed inward gaze toward nose tip during .noseSnowflake (left pupil +X, right pupil -X, clamped cleanly inside iris!)
        let crossEye = max(0, min(1, physics.crossEyeAmount))
        let crossShiftX: CGFloat = crossEye > 0.01 ? (-sign * 3.4 * crossEye) : 0.0
        let rawPx = gaze.x * (4.2 - hunt * 1.2) * gazeScale + crossShiftX
        let maxPupilOffsetX = max(1.6, rx - max(2.6, pupilW * 0.34))
        let px = crossEye > 0.01 ? max(-maxPupilOffsetX, min(maxPupilOffsetX, rawPx)) : rawPx
        let py = gaze.y * (3.6 - hunt * 1.0) * gazeScale
        let pupilRect = CGRect(x: px - pupilW * 0.5, y: py - pupilH * 0.5, width: pupilW, height: pupilH)
        if eyeTheme == .emeraldSilver {
            // Subtle warm olive-amber inner collar right around the pupil (visible in close-up photo!)
            RGBA.hex(0x6D6A49, 0.55).setFill(in: ctx)
            ctx.fillEllipse(in: pupilRect.insetBy(dx: -1.4, dy: -1.2))
        }
        // Photo-sampled hazel: #DAB257 outside, a narrow #8D9180 ring by the pupil (fast pre-cached radial gradient).
        if eyeTheme == .referenceHazel, let collarGrad = referenceHazelCollarGradient {
            let inRx = max(0.5, pupilW * 0.5)
            let inRy = max(0.5, pupilH * 0.5)
            let outRx = inRx + 2.2
            let outRy = inRy + 2.2
            let innerFrac = min(0.95, (inRx / outRx + inRy / outRy) * 0.5)
            ctx.saveGState()
            ctx.translateBy(x: px, y: py)
            ctx.scaleBy(x: outRx, y: outRy)
            ctx.drawRadialGradient(
                collarGrad,
                startCenter: .zero,
                startRadius: innerFrac,
                endCenter: .zero,
                endRadius: 1.0,
                options: [.drawsBeforeStartLocation]
            )
            ctx.restoreGState()
        }
        catBlackRGBA.setFill(in: ctx)
        ctx.fillEllipse(in: pupilRect)

        // Tiny crisp white specular sparkle dot
        if hunt > 0.25 {
            let glintAlpha = min(1.0, (hunt - 0.25) / 0.55) * 0.92
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: glintAlpha)
            let glintR: CGFloat = (isExoticEye ? 1.55 : 2.1) + hunt * (isExoticEye ? 0.65 : 0.9)
            ctx.fillEllipse(in: CGRect(
                x: px - pupilW * 0.22 - glintR * 0.5,
                y: py - pupilH * 0.22 - glintR * 0.5,
                width: glintR * 2,
                height: glintR * 2
            ))
        } else if coat == .silverWuhua {
            // Wuhua's watery twin window catchlights on huge glossy boba pupils (photos 1, 3, 5!)
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.95)
            let mainR: CGFloat = 2.15
            ctx.fillEllipse(in: CGRect(
                x: px - 2.6 - mainR,
                y: py - 3.6 - mainR,
                width: mainR * 2,
                height: mainR * 2
            ))
            ctx.setFillColor(red: 0.94, green: 0.99, blue: 0.98, alpha: 0.62)
            let subR: CGFloat = 1.10
            ctx.fillEllipse(in: CGRect(
                x: px + 2.8 - subR,
                y: py + 2.6 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if isMimiPupil {
            // Pinpoint warm catchlight on Mimi's compact glossy copper-amber eyes (Photos 1 & 2!)
            RGBA.hex(0xFFF8EC, 0.94).setFill(in: ctx)
            let glintR: CGFloat = 1.25
            ctx.fillEllipse(in: CGRect(
                x: px - 2.0 - glintR,
                y: py - 2.5 - glintR,
                width: glintR * 2,
                height: glintR * 2
            ))
            RGBA.hex(0xFFDC9E, 0.46).setFill(in: ctx)
            let subR: CGFloat = 0.72
            ctx.fillEllipse(in: CGRect(
                x: px + 1.8 - subR,
                y: py + 1.9 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if isNaonaoPupil {
            // Bright crystal catchlight on Naonao's wide round curious jade eyes (Photo 3!)
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.94)
            let glintR: CGFloat = 1.85
            ctx.fillEllipse(in: CGRect(
                x: px - 2.6 - glintR,
                y: py - 3.5 - glintR,
                width: glintR * 2,
                height: glintR * 2
            ))
            ctx.setFillColor(red: 0.96, green: 1.0, blue: 0.95, alpha: 0.56)
            let subR: CGFloat = 0.95
            ctx.fillEllipse(in: CGRect(
                x: px + 2.5 - subR,
                y: py + 2.4 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if coat == .silverShaded {
            // Pinpoint top-rim overhead light reflection right at the upper edge of the dark pupil (matches photo 2!)
            ctx.setFillColor(red: 1.0, green: 0.99, blue: 0.95, alpha: 0.92)
            let glintR: CGFloat = 1.55
            ctx.fillEllipse(in: CGRect(
                x: px + 0.6 - glintR,
                y: py - pupilH * 0.44 - glintR,
                width: glintR * 2,
                height: glintR * 2
            ))
        } else if isTagorePupil {
            // Bright crisp twin white catchlights popping against Tagore's deep sapphire-ocean blue eyes!
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.98)
            let mainR: CGFloat = 2.20
            ctx.fillEllipse(in: CGRect(
                x: px - 2.8 - mainR,
                y: py - 3.8 - mainR,
                width: mainR * 2,
                height: mainR * 2
            ))
            ctx.setFillColor(red: 0.94, green: 0.98, blue: 1.0, alpha: 0.72)
            let subR: CGFloat = 1.15
            ctx.fillEllipse(in: CGRect(
                x: px + 2.8 - subR,
                y: py + 2.5 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if isGougouPupil {
            // Crisp white specular catchlight (r = 1.75) + warm amber lower-right glint (#FFE29A, 0.52, r = 0.85) on Gougou's golden-amber eyes!
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.96)
            let mainR: CGFloat = 1.75
            ctx.fillEllipse(in: CGRect(
                x: px - 2.4 - mainR,
                y: py - 3.2 - mainR,
                width: mainR * 2,
                height: mainR * 2
            ))
            RGBA.hex(0xFFE29A, 0.52).setFill(in: ctx)
            let subR: CGFloat = 0.85
            ctx.fillEllipse(in: CGRect(
                x: px + 2.4 - subR,
                y: py + 2.3 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if isDevonPupil {
            // Crisp #FFFDF7 catchlight + warm #FFF3D6 lower-right sub glint on Devon Rex's oversized olive-amber pixie eyes!
            RGBA.hex(0xFFFDF7, 0.97).setFill(in: ctx)
            let mainR: CGFloat = 2.05
            ctx.fillEllipse(in: CGRect(
                x: px - 2.7 - mainR,
                y: py - 3.5 - mainR,
                width: mainR * 2,
                height: mainR * 2
            ))
            RGBA.hex(0xFFF3D6, 0.62).setFill(in: ctx)
            let subR: CGFloat = 1.0
            ctx.fillEllipse(in: CGRect(
                x: px + 2.6 - subR,
                y: py + 2.4 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if isYigePupil || isDobbyPupil || coat == .goldenDatou {
            // Luminous twin crystal catchlights on Yige's emerald, Dobby's seafoam & Datou's lake-green eyes!
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.96)
            let mainR: CGFloat = isYigePupil ? 2.05 : 1.90
            ctx.fillEllipse(in: CGRect(
                x: px - 2.6 - mainR,
                y: py - 3.6 - mainR,
                width: mainR * 2,
                height: mainR * 2
            ))
            ctx.setFillColor(red: 0.95, green: 1.0, blue: 0.98, alpha: 0.60)
            let subR: CGFloat = 1.0
            ctx.fillEllipse(in: CGRect(
                x: px + 2.5 - subR,
                y: py + 2.4 - subR,
                width: subR * 2,
                height: subR * 2
            ))
        } else if eyeTheme == .siameseBlue || coat == .tabbyMittens {
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.86)
            let glintR: CGFloat = 1.65
            ctx.fillEllipse(in: CGRect(
                x: px - 2.9 - glintR,
                y: py - 3.6 - glintR,
                width: glintR * 2,
                height: glintR * 2
            ))
        }

            ctx.restoreGState()
        }

        // Crisp flat upper-lid lash line along Exotic Mimi's hooded upper eyelid when awake!
        if isExoticEye && closure < 0.85 && anger <= 0.15 {
            let lidY = -ry + 2.0 * ry * closure
            let normY = max(-0.98, min(0.98, lidY / ry))
            let halfChord = rx * sqrt(max(0, 1.0 - normY * normY)) + 0.65
            RGBA.hex(0x1E1815, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(1.50)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -halfChord, y: lidY))
            ctx.addQuadCurve(to: CGPoint(x: halfChord, y: lidY), control: CGPoint(x: 0, y: lidY - 0.4))
            ctx.strokePath()
        } else if isGougouEye && closure > 0.06 && closure < 0.72 && anger <= 0.15 {
            // Gougou signature sly flat upper-lid hood ("眼神经常偏猥琐"): tilted subtly +0.4pt lower toward inner corner!
            let lidY = -ry + 2.0 * ry * closure
            let normY = max(-0.98, min(0.98, lidY / ry))
            let halfChord = rx * sqrt(max(0, 1.0 - normY * normY)) + 0.70
            let leftY = lidY + (sign > 0 ? 0.40 : -0.15)
            let rightY = lidY + (sign < 0 ? 0.40 : -0.15)
            RGBA.hex(0x15171B, 0.96).setStroke(in: ctx)
            ctx.setLineWidth(1.55)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -halfChord, y: leftY))
            ctx.addQuadCurve(to: CGPoint(x: halfChord, y: rightY), control: CGPoint(x: 0, y: lidY - 0.15))
            ctx.strokePath()
        } else if isDevonEye && isLeft && closure < 0.85 && anger <= 0.15 {
            // Delicate #2A1E1A upper lash arc framing Devon Rex's white-side left eye over warm rose-plum liner!
            let lidY = -ry + 2.0 * ry * closure
            let normY = max(-0.98, min(0.98, lidY / ry))
            let halfChord = rx * sqrt(max(0, 1.0 - normY * normY))
            RGBA.hex(0x2A1E1A, 0.92).setStroke(in: ctx)
            ctx.setLineWidth(1.45)
            ctx.setLineCap(.round)
            if closure > 0.08 {
                ctx.move(to: CGPoint(x: -halfChord - 0.4, y: lidY))
                ctx.addQuadCurve(to: CGPoint(x: halfChord + 0.4, y: lidY), control: CGPoint(x: 0, y: lidY - 0.8))
            } else {
                ctx.move(to: CGPoint(x: -rx * 0.90, y: -ry * 0.46))
                ctx.addQuadCurve(to: CGPoint(x: rx * 0.86, y: -ry * 0.50), control: CGPoint(x: -rx * 0.04, y: -ry * 1.24))
            }
            ctx.strokePath()
        }

        // Curved sleeping eyelids (︶ ︶) for ALL coats when asleep!
        if closure >= 0.85 {
            let lidT = min(1.0, (closure - 0.85) / 0.12)
            let lidAlpha = lidT * 0.90
            let lidColor: RGBA
            let lidWidth: CGFloat
            if coat == .exoticMimi {
                lidColor = RGBA.hex(0x221C18, lidAlpha)
                lidWidth = 2.1
            } else if coat == .blueWhiteGougou {
                // High-contrast deep obsidian closed eyelids so blinking & sleeping stay razor-sharp against #424750!
                lidColor = RGBA.hex(0x16181C, lidT * 0.95)
                lidWidth = 2.2
            } else if coat == .devonRex {
                lidColor = RGBA.hex(0x221712, lidT * 0.94)
                lidWidth = 2.15
            } else if coat == .ragdollTagore {
                // High-contrast warm taupe closed eyelids so sleeping/blinking eyes stay clearly visible over dark charcoal-seal mask!
                lidColor = RGBA.hex(0x85786E, min(1.0, lidAlpha * 1.08))
                lidWidth = 2.2
            } else if !isDarkEyeArea {
                lidColor = RGBA.hex(0x33302E, lidAlpha)
                lidWidth = 2.1
            } else if coat == .tabbyMittens {
                lidColor = RGBA.hex(0x1B1917, lidAlpha)
                lidWidth = 2.3
            } else if coat == .siamese {
                lidColor = RGBA.hex(0x7A6D63, lidAlpha)
                lidWidth = 2.0
            } else {
                lidColor = RGBA.hex(0x6E7378, lidAlpha)
                lidWidth = 2.0
            }
            let sleepHalfW: CGFloat = (coat == .exoticMimi) ? 8.6 : 10.5
            let sleepCtrlY: CGFloat = (coat == .exoticMimi) ? 5.0 : 6.2
            lidColor.setStroke(in: ctx)
            ctx.setLineWidth(lidWidth)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -sleepHalfW, y: 1.2))
            ctx.addQuadCurve(
                to: CGPoint(x: sleepHalfW, y: 1.2),
                control: CGPoint(x: sign * 0.8, y: sleepCtrlY)
            )
            ctx.strokePath()
        }

        ctx.restoreGState()
    }

    private static func drawWhiskers3D(
        in ctx: CGContext,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme
    ) {
        let wiggle = sin(physics.time * 4.5) * (max(physics.petHeadIntensity, physics.petBodyIntensity) * 1.2)
        ctx.saveGState()
        let wRGBA: RGBA
        if coat == .siamese {
            wRGBA = siameseWhiskerRGBA
        } else if coat == .ragdollTagore {
            wRGBA = RGBA.hex(0xFFFFFF, 0.94) // Crisp bright white whiskers popping against dark charcoal-seal mask!
        } else if coat == .blueWhiteGougou {
            wRGBA = RGBA.hex(0xFFFFFF, 0.92) // Crisp pure white cheek whiskers on Gougou!
        } else if coat == .exoticMimi {
            wRGBA = RGBA.hex(0xFAF8F2, 0.92) // Crisp long creamy-white drooping Exotic whiskers!
        } else if coat == .chinchillaYige {
            wRGBA = RGBA.hex(0xF6F8FB, 0.88) // Long cool frosted-white Persian whiskers!
        } else if coat == .munchkinDobby {
            wRGBA = RGBA.hex(0xFAF9F5, 0.88)
        } else if coat == .goldenDatou {
            wRGBA = RGBA.hex(0xFBF8F1, 0.86)
        } else if coat == .tabbyMittens || coat == .tabbyNaonao {
            wRGBA = RGBA(0.98, 0.98, 0.96, 0.90) // Crisp bright white whiskers over tabby cheeks!
        } else if coat == .silverWuhua {
            wRGBA = RGBA.hex(0x888E96, 0.56)
        } else if coat == .silverShaded {
            wRGBA = RGBA.hex(0x787E86, 0.58)
        } else if patterned(coat) {
            wRGBA = RGBA.hex(0x8D8170, 0.68)
        } else {
            wRGBA = whiskerRGBA.withAlpha(0.68)
        }
        wRGBA.setStroke(in: ctx)
        ctx.setLineWidth((coat == .exoticMimi || coat == .ragdollTagore) ? 1.22 : ((coat == .tabbyMittens || coat == .tabbyNaonao || coat == .chinchillaYige || coat == .blueWhiteGougou) ? 1.15 : 1.0))
        ctx.setLineCap(.round)

        if coat == .devonRex {
            // Signature Devon Rex short crinkled S/J-hooked whiskers (#FAF7F2, 0.88, 0.98pt) + 2 tiny S-curled brow antennas!
            RGBA.hex(0xFAF7F2, 0.88).setStroke(in: ctx)
            ctx.setLineWidth(0.98)
            ctx.setLineCap(.round)
            for sign in [-1.0, 1.0] as [CGFloat] {
                let rows: [(y0: CGFloat, xEnd: CGFloat, yEnd: CGFloat, wave: CGFloat)] = [
                    ( 9.4, 24.4,  7.4 + wiggle,       -1.8),
                    (12.2, 26.4, 11.6 + wiggle * 0.5,  1.8),
                    (15.0, 22.8, 16.2 - wiggle * 0.4, -1.6)
                ]
                for row in rows {
                    let p0 = projectHead3D(x: sign * 14.5, y: row.y0, z: 27.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let p3 = projectHead3D(x: sign * row.xEnd, y: row.yEnd, z: 18.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let c1 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.36, y: p0.y + row.wave)
                    let c2 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.80, y: p3.y - row.wave * 1.25)
                    ctx.move(to: p0)
                    ctx.addCurve(to: p3, control1: c1, control2: c2)
                }
            }
            ctx.strokePath()

            // 2 tiny S-curled brow antennas per side: (13.2,-10.6)->(17.8,-16.8), (16.2,-11.0)->(20.6,-15.4)
            RGBA.hex(0xFAF7F2, 0.82).setStroke(in: ctx)
            ctx.setLineWidth(0.84)
            for sign in [-1.0, 1.0] as [CGFloat] {
                for (bx0, by0, bx1, by1, bend): (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) in [
                    (13.2, -10.6, 17.8, -16.8, 1.6),
                    (16.2, -11.0, 20.6, -15.4, -1.5)
                ] {
                    let b0 = projectHead3D(x: sign * bx0, y: by0, z: 27.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let b3 = projectHead3D(x: sign * bx1, y: by1, z: 22.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let c1 = CGPoint(x: b0.x + (b3.x - b0.x) * 0.35 + sign * bend, y: b0.y + (b3.y - b0.y) * 0.30)
                    let c2 = CGPoint(x: b0.x + (b3.x - b0.x) * 0.72 - sign * bend * 0.8, y: b0.y + (b3.y - b0.y) * 0.78)
                    ctx.move(to: b0)
                    ctx.addCurve(to: b3, control1: c1, control2: c2)
                }
            }
            ctx.strokePath()
            ctx.restoreGState()
            return
        }

        if coat == .exoticMimi {
            // Exotic Mimi signature: long creamy-white whiskers emerging from puffy peanut pads and drooping gently downward (+3.5pt lower yEnd!)
            for sign in [-1.0, 1.0] as [CGFloat] {
                let rows: [(CGFloat, CGFloat, CGFloat)] = [
                    (8.4,  45.8, 12.3 + wiggle),
                    (10.8, 48.2, 17.7 + wiggle * 0.5),
                    (13.2, 44.0, 23.1 - wiggle * 0.4)
                ]
                for (y0, xEnd, yEnd) in rows {
                    let p0 = projectHead3D(x: sign * 14.0, y: y0, z: 27.6, yawRad: yawRad, pitchRad: pitchRad).pt
                    let p2 = projectHead3D(x: sign * xEnd, y: yEnd, z: 12.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let ctrl = CGPoint(x: (p0.x + p2.x) * 0.52, y: (p0.y + p2.y) * 0.5 - 2.4)
                    ctx.move(to: p0)
                    ctx.addQuadCurve(to: p2, control: ctrl)
                }
            }
            ctx.strokePath()
            // Delicate arched creamy-white supraorbital brow whiskers sweeping upward toward inner ear above Mimi's ry=8.2 eyes!
            RGBA.hex(0xFAF8F2, 0.56).setStroke(in: ctx)
            ctx.setLineWidth(0.82)
            for sign in [-1.0, 1.0] as [CGFloat] {
                for (bx0, by0, bx1, by1): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                    (14.4, -9.8, 21.2, -21.2),
                    (17.2, -10.2, 24.4, -19.2)
                ] {
                    let b0 = projectHead3D(x: sign * bx0, y: by0, z: 27.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let b2 = projectHead3D(x: sign * bx1, y: by1, z: 21.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let bc = CGPoint(x: b0.x + (b2.x - b0.x) * 0.36, y: (b0.y + b2.y) * 0.52 - 1.4)
                    ctx.move(to: b0)
                    ctx.addQuadCurve(to: b2, control: bc)
                }
            }
            ctx.strokePath()
            ctx.restoreGState()
            return
        }

        // 3D cheek whiskers — when turning left, left whiskers naturally poke past silhouette
        // while right whiskers sweep inward across the cheek (exact Xiaohongshu effect!)
        let whiskerRootX: CGFloat = (coat == .tabbyNaonao) ? 20.5 : (coat == .goldenDatou ? 25.5 : (coat == .chinchillaYige ? 21.5 : 24.0))
        let whiskerEndScale: CGFloat = (coat == .tabbyNaonao) ? 0.91 : ((coat == .chinchillaYige || coat == .ragdollTagore) ? 1.14 : (coat == .goldenDatou ? 1.10 : 1.0))
        for sign in [-1.0, 1.0] as [CGFloat] {
            let rows: [(CGFloat, CGFloat, CGFloat)] = [
                (10.5, 36.5 * whiskerEndScale, 8.8 + wiggle),
                (14.2, 37.8 * whiskerEndScale, 14.2 + wiggle * 0.5),
                (18.0, 35.5 * whiskerEndScale, 19.6 - wiggle * 0.4)
            ]
            for (y0, xEnd, yEnd) in rows {
                let p0 = projectHead3D(x: sign * whiskerRootX, y: y0, z: 23.0, yawRad: yawRad, pitchRad: pitchRad).pt
                let p2 = projectHead3D(x: sign * xEnd, y: yEnd, z: 14.0, yawRad: yawRad, pitchRad: pitchRad).pt
                let ctrl = CGPoint(x: (p0.x + p2.x) * 0.5, y: (p0.y + p2.y) * 0.5 - 0.8)
                ctx.move(to: p0)
                ctx.addQuadCurve(to: p2, control: ctrl)
            }
        }
        ctx.strokePath()
        // Crisp bright white supraorbital brow vibrissae for Ragdoll Tagore, Chinchilla Yige & British Bicolor Gougou!
        if coat == .ragdollTagore || coat == .chinchillaYige || coat == .blueWhiteGougou {
            let browAlpha: CGFloat = (coat == .ragdollTagore) ? 0.80 : (coat == .blueWhiteGougou ? 0.76 : 0.58)
            RGBA.hex(0xFFFFFF, browAlpha).setStroke(in: ctx)
            ctx.setLineWidth(0.88)
            for sign in [-1.0, 1.0] as [CGFloat] {
                for (bx0, by0, bx1, by1): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                    (13.8, -11.4, 21.8, -23.0),
                    (16.8, -11.8, 25.4, -20.8)
                ] {
                    let b0 = projectHead3D(x: sign * bx0, y: by0, z: 27.0, yawRad: yawRad, pitchRad: pitchRad).pt
                    let b2 = projectHead3D(x: sign * bx1, y: by1, z: 20.5, yawRad: yawRad, pitchRad: pitchRad).pt
                    let bc = CGPoint(x: b0.x + (b2.x - b0.x) * 0.36, y: (b0.y + b2.y) * 0.52 - 1.5)
                    ctx.move(to: b0)
                    ctx.addQuadCurve(to: b2, control: bc)
                }
            }
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    // MARK: - Front Paws (Idle Sitting & Dynamic Reaching with Signature Outlines / Siamese Socks)

    private static func drawFrontPaws(
        in ctx: CGContext,
        seatX: CGFloat,
        seatY: CGFloat,
        breath: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme,
        pawFilter: FrontPawDrawFilter = .all
    ) {
        let leftOverridden = (physics.duoPawOverride.left != nil)
        let rightOverridden = (physics.duoPawOverride.right != nil)
        let drawLeft: Bool
        let drawRight: Bool
        switch pawFilter {
        case .all:
            drawLeft = true
            drawRight = true
        case .skipOverridden:
            drawLeft = !leftOverridden
            drawRight = !rightOverridden
        case .overriddenOnly:
            drawLeft = leftOverridden
            drawRight = rightOverridden
        }
        guard drawLeft || drawRight else { return }

        let lPos = physics.leftPaw.point
        let rPos = physics.rightPaw.point

        let lDist = hypot(lPos.x - CatPhysics.leftPawRest.x, lPos.y - CatPhysics.leftPawRest.y)
        let rDist = hypot(rPos.x - CatPhysics.rightPawRest.x, rPos.y - CatPhysics.rightPawRest.y)

        // Attach to the transformed chest, below the moving face rather than its white blaze.
        let isSiamese = (coat == .siamese)
        let isExotic = (coat == .exoticMimi)
        let isChubby = (coat == .silverShaded)
        let isNaonao = (coat == .tabbyNaonao)
        let isSlim = (coat == .tabbyMittens)
        let isYige = (coat == .chinchillaYige)
        let isDobby = (coat == .munchkinDobby)
        let isDatou = (coat == .goldenDatou)
        let isTagore = (coat == .ragdollTagore)
        let isGougou = (coat == .blueWhiteGougou)
        let isDevon = (coat == .devonRex)
        let isCustomCat = isCustomHomeCat(coat)
        let siameseLift: CGFloat = isSiamese ? -3.0 : 0.0
        let lie = max(0, min(1, physics.lieIntensity.value))
        let lieS = lie * lie * (3.0 - 2.0 * lie)
        // Smoothly hide BOTH desk & mouse paws during .loaf (揣手趴睡) and .pawOverFace (小爪捂脸睡)
        // even if leftPawOnMouse is true or lDist >= 6.0 (eliminates the "3rd paw" bug & lets .loaf tuck cleanly!)
        let hideForTuckedSleep = (physics.sleepStyle == .loaf || physics.sleepStyle == .pawOverFace)
            && !physics.leftPawTyping
            && !physics.rightPawTyping
            && !leftOverridden
            && !rightOverridden
            && !physics.isSoloPlaying
            && lieS > 0.54
        if hideForTuckedSleep && lieS >= 0.74 {
            return
        }
        let sleepPawFadeAlpha: CGFloat = hideForTuckedSleep
            ? max(0, 1.0 - (lieS - 0.54) / 0.20)
            : 1.0
        if sleepPawFadeAlpha < 0.999 {
            ctx.saveGState()
            ctx.setAlpha(sleepPawFadeAlpha)
        }
        defer {
            if sleepPawFadeAlpha < 0.999 {
                ctx.restoreGState()
            }
        }
        // When curling into a cozy sleeping ball, tuck front legs neatly inward underneath the chin (揣手手)!
        let idleTopX: CGFloat = (isDevon ? 14.6 : (isDatou ? 23.8 : (isExotic ? 19.0 : (isYige ? 21.5 : (isTagore ? 20.8 : (isChubby ? 20.5 : (isDobby ? 19.2 : (isGougou ? 17.6 : (isNaonao ? 15.2 : (isSlim ? 15.2 : (isSiamese ? 16.5 : 18.0))))))))))) - lieS * (isDevon ? 4.4 : (isDatou ? 5.2 : (isDobby ? 4.5 : (isGougou ? 4.8 : 5.0))))
        let idleBotX: CGFloat = (isDevon ? 13.2 : (isDatou ? 21.6 : (isExotic ? 17.0 : (isYige ? 19.2 : (isTagore ? 18.6 : (isChubby ? 18.5 : (isDobby ? 17.2 : (isGougou ? 15.8 : (isNaonao ? 13.8 : (isSlim ? 14.0 : (isSiamese ? 15.0 : 16.0))))))))))) - lieS * (isDevon ? 3.8 : (isDatou ? 4.6 : (isDobby ? 4.0 : (isGougou ? 4.3 : 4.5))))
        let idleBotY: CGFloat = isDobby
            ? (seatY + 9.5 - lieS * 3.0)
            : (seatY + (isExotic ? 11.4 : (isDatou ? 11.6 : 12.0)) - lieS * 4.0)

        if isCustomCat {
            // Unified continuous arm rendering for all custom home cats
            let customStartW: CGFloat
            let customEndW: CGFloat
            switch coat {
            case .exoticMimi:     customStartW = 18.0; customEndW = 15.6
            case .goldenDatou:    customStartW = 20.4; customEndW = 17.8
            case .chinchillaYige: customStartW = 20.2; customEndW = 17.2
            case .silverShaded:   customStartW = 18.0; customEndW = 15.0
            case .ragdollTagore:  customStartW = 19.0; customEndW = 15.8
            case .munchkinDobby:   customStartW = 17.2; customEndW = 14.8
            case .blueWhiteGougou: customStartW = 15.8; customEndW = 13.4
            case .tabbyMittens:    customStartW = 15.0; customEndW = 12.6
            case .devonRex:        customStartW = 13.4; customEndW = 11.4
            case .tabbyNaonao:    customStartW = 13.0; customEndW = 11.2
            default:              customStartW = 16.5; customEndW = 14.0
            }
            func customShoulder(_ x: CGFloat) -> CGPoint {
                let sy = physics.bodySquash.value * (1.0 - lieS * 0.42)
                let sx = (1.0 + (1.0 - physics.bodySquash.value) * 0.55) * (1.0 + lieS * 0.03)
                let c = cos(physics.bodyTilt.value), s = sin(physics.bodyTilt.value)
                let baseUp: CGFloat = isDobby
                    ? (17.5 - lieS * 11.0)
                    : ((isExotic ? 28.0 : 31.0) - lieS * (isExotic ? 21.0 : 24.0))
                let headDrop = headLift(for: coat)
                let faceBottom = 126 + headDrop + physics.headOffsetY.value + physics.headPitch.value * 4.8 + breath * 1.1 + (isExotic ? 40.0 : (isDobby ? 36.0 : 42.0))
                let rawY = max(seatY + x * sx * s - baseUp * sy * c, faceBottom)
                let clampedY = isDobby ? min(idleBotY - 8.5, rawY) : rawY
                return CGPoint(
                    x: seatX + x * sx * c + baseUp * sy * s,
                    y: clampedY
                )
            }
            let leftShoulder = customShoulder(-idleTopX)
            let rightShoulder = customShoulder(idleTopX)
            let idleHideLieS: CGFloat = isDobby ? 0.62 : 0.78
            let elbowLift: CGFloat = isDobby ? 2.5 : 6.0

            if drawLeft {
                let leftActive = lDist >= 6.0 || physics.leftPawOnMouse || physics.leftPawTyping || leftOverridden
                if lieS < idleHideLieS || leftActive {
                    let lReach = min(1.0, max(0.0, (lDist - 1.0) / 10.0))
                    let lIdleEnd = CGPoint(x: seatX - idleBotX, y: idleBotY)
                    let lEnd = CGPoint(
                        x: lIdleEnd.x + (lPos.x - lIdleEnd.x) * lReach,
                        y: lIdleEnd.y + (lPos.y - lIdleEnd.y) * lReach
                    )
                    let lMid = CGPoint(
                        x: (leftShoulder.x + lEnd.x) * 0.5 - (physics.leftPawOnMouse ? 8.0 : 4.0) * lReach,
                        y: (leftShoulder.y + lEnd.y) * 0.5 - elbowLift * lReach
                    )
                    drawLimb(
                        in: ctx,
                        start: leftShoulder,
                        control: lMid,
                        end: lEnd,
                        startWidth: customStartW,
                        endWidth: customEndW,
                        outlineOnLeftSide: false,
                        outlineAlpha: 0.78,
                        coat: coat
                    )
                }
            }

            if drawRight {
                let rightActive = rDist >= 6.0 || physics.rightPawTyping || rightOverridden
                if lieS < idleHideLieS || rightActive {
                    let rReach = min(1.0, max(0.0, (rDist - 1.0) / 10.0))
                    let rIdleEnd = CGPoint(x: seatX + idleBotX, y: idleBotY)
                    let rEnd = CGPoint(
                        x: rIdleEnd.x + (rPos.x - rIdleEnd.x) * rReach,
                        y: rIdleEnd.y + (rPos.y - rIdleEnd.y) * rReach
                    )
                    let rMid = CGPoint(
                        x: (rightShoulder.x + rEnd.x) * 0.5 + 4.0 * rReach,
                        y: (rightShoulder.y + rEnd.y) * 0.5 - elbowLift * rReach
                    )
                    drawLimb(
                        in: ctx,
                        start: rightShoulder,
                        control: rMid,
                        end: rEnd,
                        startWidth: customStartW,
                        endWidth: customEndW,
                        outlineOnLeftSide: true,
                        outlineAlpha: 0.78,
                        coat: coat
                    )
                }
            }
            return
        }

        let limbStartW: CGFloat = isSiamese ? 16.5 : 18.0
        let limbEndW: CGFloat = isSiamese ? 12.5 : 13.5
        func shoulder(_ x: CGFloat) -> CGPoint {
            let sy = physics.bodySquash.value * (1.0 - lieS * 0.42)
            let sx = (1.0 + (1.0 - physics.bodySquash.value) * 0.55) * (1.0 + lieS * 0.03)
            let c = cos(physics.bodyTilt.value), s = sin(physics.bodyTilt.value)
            let baseUp: CGFloat = (isSiamese ? 31.0 : 30.0) - lieS * 24.0
            let faceBottom = 126 + siameseLift + physics.headOffsetY.value + physics.headPitch.value * 4.8 + breath * 1.1 + 42
            return CGPoint(x: seatX + x * sx * c + baseUp * sy * s,
                           y: max(seatY + x * sx * s - baseUp * sy * c, faceBottom))
        }
        let leftShoulder = shoulder(-idleTopX)
        let rightShoulder = shoulder(idleTopX)

        // Left arm
        if drawLeft {
            if lDist < 6.0 && !physics.leftPawOnMouse && !physics.leftPawTyping && !leftOverridden {
                if lieS < 0.78 {
                    drawIdleFrontLeg(in: ctx, top: leftShoulder, bottom: CGPoint(x: seatX - idleBotX, y: idleBotY), isLeft: true, coat: coat)
                }
            } else {
                let mid = CGPoint(
                    x: (leftShoulder.x + lPos.x) * 0.5 - (physics.leftPawOnMouse ? 8 : 4),
                    y: (leftShoulder.y + lPos.y) * 0.5 - 6
                )
                drawLimb(
                    in: ctx,
                    start: leftShoulder,
                    control: mid,
                    end: lPos,
                    startWidth: limbStartW,
                    endWidth: limbEndW,
                    outlineOnLeftSide: false,
                    outlineAlpha: 0.78,
                    coat: coat
                )
            }
        }

        // Right arm
        if drawRight {
            if rDist < 6.0 && !physics.rightPawTyping && !rightOverridden {
                if lieS < 0.78 {
                    drawIdleFrontLeg(in: ctx, top: rightShoulder, bottom: CGPoint(x: seatX + idleBotX, y: idleBotY), isLeft: false, coat: coat)
                }
            } else {
                let mid = CGPoint(
                    x: (rightShoulder.x + rPos.x) * 0.5 + 4,
                    y: (rightShoulder.y + rPos.y) * 0.5 - 6
                )
                drawLimb(
                    in: ctx,
                    start: rightShoulder,
                    control: mid,
                    end: rPos,
                    startWidth: limbStartW,
                    endWidth: limbEndW,
                    outlineOnLeftSide: true,
                    outlineAlpha: 0.78,
                    coat: coat
                )
            }
        }
    }

    /// Signature tucked sitting front legs (black with mint lines OR Siamese cream-to-chocolate socks!)
    private static func drawIdleFrontLeg(in ctx: CGContext, top: CGPoint, bottom: CGPoint, isLeft: Bool, coat: CatCoatTheme) {
        let sign: CGFloat = isLeft ? -1.0 : 1.0
        ctx.saveGState()

        if coat == .siamese {
            // Creamy upper leg dipping smoothly into adorable seal-point chocolate socks resting on the keyboard!
            let legRect = CGRect(x: bottom.x - 7.5, y: top.y, width: 15.0, height: bottom.y - top.y + 5.0)
            let legPath = CGPath(roundedRect: legRect, cornerWidth: 6.5, cornerHeight: 6.5, transform: nil)
            ctx.saveGState()
            ctx.addPath(legPath)
            ctx.clip()
            if let grad = siameseLegGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: top.x, y: top.y),
                    end: CGPoint(x: bottom.x, y: bottom.y + 5.0),
                    options: []
                )
            }
            ctx.restoreGState()
        }

        if coat == .tabbyMittens {
            // Dark striped tabby upper leg + crisp snow-white mitten socks resting on the keyboard!
            let legRect = CGRect(x: bottom.x - 6.8, y: top.y + 3.0, width: 13.6, height: bottom.y - top.y)
            let legPath = CGPath(roundedRect: legRect, cornerWidth: 6.0, cornerHeight: 6.0, transform: nil)
            limbRGBA(coat).setFill(in: ctx)
            ctx.addPath(legPath)
            ctx.fillPath()
            // Dark tabby arm bands
            RGBA.hex(0x1B1A18, 0.85).setStroke(in: ctx)
            ctx.setLineWidth(2.6)
            for ry: CGFloat in [top.y + 13.0, top.y + 21.0] {
                ctx.move(to: CGPoint(x: bottom.x - 6.0, y: ry))
                ctx.addLine(to: CGPoint(x: bottom.x + 6.0, y: ry))
            }
            ctx.strokePath()
        }

        if patterned(coat) || coat == .classicBlack {
            let cuffW: CGFloat = coat == .exoticMimi
                ? 17.0
                : (coat == .silverShaded ? 17.5 : (coat == .silverWuhua ? 15.8 : (coat == .tabbyNaonao ? 12.6 : (coat == .tabbyMittens ? 14.6 : 15.0))))
            let cuffH: CGFloat = coat == .exoticMimi ? 15.8 : (coat == .tabbyNaonao ? 18.8 : (coat == .tabbyMittens ? 19.5 : 18.0))
            let cuff = CGRect(x: bottom.x - cuffW * 0.5, y: bottom.y - (cuffH - 5.0), width: cuffW, height: cuffH)
            let cuffPath = CGPath(roundedRect: cuff, cornerWidth: cuffW * 0.44, cornerHeight: cuffW * 0.44, transform: nil)
            if coat == .classicBlack {
                ctx.saveGState()
                blackOutlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(blackOutlineWidth * 1.8)
                ctx.setLineCap(.round)
                ctx.addArc(center: CGPoint(x: bottom.x, y: bottom.y - 1.5), radius: 7.2, startAngle: 0.15, endAngle: .pi - 0.15, clockwise: false)
                ctx.strokePath()
                ctx.restoreGState()
            }
            pawRGBA(coat).setFill(in: ctx)
            ctx.addPath(cuffPath)
            ctx.fillPath()
            if coat == .silverWuhua {
                // Cute mangosteen toe-cleft lines on Wuhua's neatly together white front paws (photo 2!)
                RGBA.hex(0x9DA3AC, 0.48).setStroke(in: ctx)
                ctx.setLineWidth(1.0)
                ctx.setLineCap(.round)
                for dx: CGFloat in [-2.3, 2.3] {
                    ctx.move(to: CGPoint(x: bottom.x + dx, y: bottom.y + 0.5))
                    ctx.addLine(to: CGPoint(x: bottom.x + dx, y: bottom.y + 4.5))
                }
                ctx.strokePath()
            }
        }
        let lineRGBA = (coat == .siamese) ? siameseCreaseRGBA : (coat == .classicBlack ? blackOutlineRGBA.withAlpha(0.75) : creaseRGBA(coat))
        lineRGBA.setStroke(in: ctx)
        ctx.setLineWidth(1.45)
        ctx.setLineCap(.round)

        // Outer separation crease
        ctx.move(to: CGPoint(x: top.x + sign * 8.5, y: top.y))
        ctx.addQuadCurve(
            to: CGPoint(x: bottom.x + sign * 7.5, y: bottom.y - 1),
            control: CGPoint(x: top.x + sign * 9.5, y: (top.y + bottom.y) * 0.5)
        )
        // Inner separation crease
        ctx.move(to: CGPoint(x: top.x - sign * 7.0, y: top.y + 4))
        ctx.addQuadCurve(
            to: CGPoint(x: bottom.x - sign * 6.0, y: bottom.y - 1),
            control: CGPoint(x: top.x - sign * 6.5, y: (top.y + bottom.y) * 0.5)
        )
        ctx.strokePath()
        ctx.restoreGState()
    }

    /// Smooth tapered limb + plump rounded paw (matte black OR Siamese cream-to-espresso chocolate socks!)
    private static func drawLimb(
        in ctx: CGContext,
        start: CGPoint,
        control: CGPoint,
        end: CGPoint,
        startWidth: CGFloat,
        endWidth: CGFloat,
        outlineOnLeftSide: Bool,
        outlineAlpha: CGFloat,
        coat: CatCoatTheme
    ) {
        let steps = 14
        let count = steps + 1
        withUnsafeTemporaryAllocation(of: CGPoint.self, capacity: count * 2) { buf in
            for i in 0...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let p = quadPoint(start, control, end, t: t)
                let tan = quadTangent(start, control, end, t: t)
                let len = max(0.001, hypot(tan.x, tan.y))
                let nx = -tan.y / len
                let ny = tan.x / len
                let halfW = (startWidth + (endWidth - startWidth) * t) * 0.5
                buf[i] = CGPoint(x: p.x + nx * halfW, y: p.y + ny * halfW)
                buf[count + i] = CGPoint(x: p.x - nx * halfW, y: p.y - ny * halfW)
            }

            let limbPath = CGMutablePath()
            limbPath.move(to: buf[0])
            for idx in 1..<count { limbPath.addLine(to: buf[idx]) }
            for idx in stride(from: count - 1, through: 0, by: -1) { limbPath.addLine(to: buf[count + idx]) }
            let tangent = quadTangent(start, control, end, t: 0)
            let length = max(0.001, hypot(tangent.x, tangent.y))
            limbPath.addQuadCurve(to: buf[0], control: CGPoint(
                x: start.x - tangent.x / length * startWidth * 0.5,
                y: start.y - tangent.y / length * startWidth * 0.5
            ))
            limbPath.closeSubpath()

            let pawR = endWidth * 0.58
            let pawRect = CGRect(x: end.x - pawR, y: end.y - pawR * 0.85, width: pawR * 2, height: pawR * 1.7)
            let limbSpan = max(14.0, hypot(end.x - start.x, end.y - start.y))
            let cuffEndScale = min(1.0, max(0.55, (limbSpan - pawR * 0.88) / (0.78 * limbSpan)))
            let cuffGradEnd = CGPoint(
                x: start.x + (end.x - start.x) * cuffEndScale,
                y: start.y + (end.y - start.y) * cuffEndScale
            )
            func drawFeatheredMittenCuff(_ cuffGrad: CGGradient?) {
                let first = max(1, Int(CGFloat(steps) * 0.46))
                let cuff = CGMutablePath()
                cuff.move(to: buf[first])
                for idx in (first + 1)..<count { cuff.addLine(to: buf[idx]) }
                for idx in stride(from: count - 1, through: first, by: -1) { cuff.addLine(to: buf[count + idx]) }
                cuff.closeSubpath()
                ctx.saveGState()
                ctx.addPath(cuff)
                ctx.clip()
                if let cuffGrad {
                    ctx.drawLinearGradient(cuffGrad, start: start, end: cuffGradEnd, options: [.drawsAfterEndLocation])
                }
                ctx.restoreGState()
                pawRGBA(coat).setFill(in: ctx)
                ctx.fillEllipse(in: pawRect)
            }

            ctx.saveGState()
            if coat == .classicBlack {
                blackOutlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(blackOutlineWidth * 2.0)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                let startIdx = 2
                if count > startIdx + 1 {
                    ctx.move(to: buf[startIdx])
                    for idx in (startIdx + 1)..<count { ctx.addLine(to: buf[idx]) }
                    ctx.strokePath()
                    ctx.move(to: buf[count + startIdx])
                    for idx in (startIdx + 1)..<count { ctx.addLine(to: buf[count + idx]) }
                    ctx.strokePath()
                }
                ctx.strokeEllipse(in: pawRect)
            }
            if isCustomHomeCat(coat) {
                // Custom home cats (.silverWuhua, .silverShaded, .tabbyMittens, .tabbyNaonao, .exoticMimi):
                // Upper arm melts seamlessly from alpha=0 at shoulder into chest fur!
                let customGrad: CGGradient?
                switch coat {
                case .silverWuhua:    customGrad = silverWuhuaLimbGradient
                case .silverShaded:   customGrad = silverShadedLimbGradient
                case .exoticMimi:     customGrad = exoticMimiLimbGradient
                case .tabbyNaonao:    customGrad = tabbyNaonaoLimbGradient
                case .chinchillaYige: customGrad = chinchillaYigeLimbGradient
                case .munchkinDobby:  customGrad = munchkinDobbyLimbGradient
                case .goldenDatou:     customGrad = goldenDatouLimbGradient
                case .ragdollTagore:   customGrad = ragdollTagoreLimbGradient
                case .blueWhiteGougou: customGrad = blueWhiteGougouLimbGradient
                case .devonRex:        customGrad = devonRexLimbGradient
                default:               customGrad = tabbyMittensLimbGradient
                }
                ctx.saveGState()
                ctx.addPath(limbPath)
                ctx.clip()
                if let grad = customGrad {
                    ctx.drawLinearGradient(grad, start: start, end: end, options: [.drawsAfterEndLocation])
                }
                if coat == .tabbyMittens {
                    // Tabby arm stripes along the opaque lower-mid sleeve before the white mitten cuff
                    RGBA.hex(0x191816, 0.86).setStroke(in: ctx)
                    ctx.setLineWidth(3.1)
                    for idx in [5, 8] where idx < count {
                        ctx.move(to: buf[idx])
                        ctx.addLine(to: buf[count + idx])
                    }
                    ctx.strokePath()
                } else if coat == .munchkinDobby {
                    // Dobby's 2 soft pale taupe tabby arm rings (#7E766D) across stubby frosted-cream radish forelegs!
                    RGBA.hex(0x7E766D, 0.66).setStroke(in: ctx)
                    ctx.setLineWidth(2.8)
                    ctx.setLineCap(.round)
                    for idx in [5, 8] where idx < count {
                        ctx.move(to: buf[idx])
                        ctx.addLine(to: buf[count + idx])
                    }
                    ctx.strokePath()
                } else if coat == .devonRex {
                    // 2 short horizontal S-wave ripples (amp = ±1.1pt, #CFC3B6 0.42) at t = 0.45, 0.68 on each slender ivory foreleg!
                    RGBA.hex(0xCFC3B6, 0.42).setStroke(in: ctx)
                    ctx.setLineWidth(1.15)
                    ctx.setLineCap(.round)
                    for rt: CGFloat in [0.45, 0.68] {
                        let p = quadPoint(start, control, end, t: rt)
                        let tan = quadTangent(start, control, end, t: rt)
                        let tLen = max(0.001, hypot(tan.x, tan.y))
                        let tx = tan.x / tLen, ty = tan.y / tLen
                        let nx = -ty, ny = tx
                        let hw = (startWidth + (endWidth - startWidth) * rt) * 0.38
                        ctx.move(to: CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
                        ctx.addCurve(
                            to: CGPoint(x: p.x + nx * hw, y: p.y + ny * hw),
                            control1: CGPoint(x: p.x - nx * (hw * 0.35) - tx * 1.1, y: p.y - ny * (hw * 0.35) - ty * 1.1),
                            control2: CGPoint(x: p.x + nx * (hw * 0.35) + tx * 1.1, y: p.y + ny * (hw * 0.35) + ty * 1.1)
                        )
                    }
                    ctx.strokePath()
                } else if coat == .exoticMimi || coat == .tabbyNaonao {
                    // 3 bold dark tabby rings wrapping across both idle and active arms!
                    let ringColor = (coat == .exoticMimi) ? RGBA.hex(0x211B16, 0.86) : RGBA.hex(0x1D1915, 0.86)
                    ringColor.setStroke(in: ctx)
                    ctx.setLineWidth(coat == .exoticMimi ? 3.2 : 3.0)
                    ctx.setLineCap(.round)
                    for idx in [4, 7, 10] where idx < count {
                        let a = buf[idx]
                        let b = buf[count + idx]
                        let tanDir = quadTangent(start, control, end, t: CGFloat(idx) / CGFloat(steps))
                        let tLen = max(0.001, hypot(tanDir.x, tanDir.y))
                        let bow = CGPoint(
                            x: (a.x + b.x) * 0.5 + (tanDir.x / tLen) * 1.6,
                            y: (a.y + b.y) * 0.5 + (tanDir.y / tLen) * 1.6
                        )
                        ctx.move(to: a)
                        ctx.addQuadCurve(to: b, control: bow)
                    }
                    ctx.strokePath()
                }
                ctx.restoreGState()

                if coat == .exoticMimi || coat == .goldenDatou {
                    // Exotic Mimi & Golden Datou: NO white mittens! Thick solid bear-paws + 3 vertical toe-cleft lines!
                    let bearPawW = max(coat == .exoticMimi ? 17.4 : 18.8, endWidth * 1.06)
                    let bearPawH = min(coat == .exoticMimi ? 15.0 : 16.0, endWidth * 0.88)
                    let bearPawRect = CGRect(x: end.x - bearPawW * 0.5, y: end.y - bearPawH * 0.5, width: bearPawW, height: bearPawH)
                    pawRGBA(coat).setFill(in: ctx)
                    ctx.fillEllipse(in: bearPawRect)
                    (coat == .goldenDatou ? RGBA.hex(0x8D7050, 0.52) : RGBA.hex(0x3B2818, 0.50)).setStroke(in: ctx)
                    ctx.setLineWidth(1.05)
                    ctx.strokeEllipse(in: bearPawRect)

                    (coat == .goldenDatou ? RGBA.hex(0x4A3C2F, 0.82) : RGBA.hex(0x2B2018, 0.80)).setStroke(in: ctx)
                    ctx.setLineWidth(1.28)
                    ctx.setLineCap(.round)
                    for dx: CGFloat in [-3.6, 0.0, 3.6] {
                        ctx.move(to: CGPoint(x: end.x + dx, y: end.y + 0.2))
                        ctx.addLine(to: CGPoint(x: end.x + dx, y: end.y + bearPawH * 0.45))
                    }
                    ctx.strokePath()
                } else if coat == .tabbyNaonao {
                    // Naonao: NO tall white socks! Slender olive-taupe paw with ONLY shallow snow-white French-tip toes (#FAF9F5) along front edge!
                    let naoPawW = max(12.6, endWidth * 1.12)
                    let naoPawH = naoPawW * 0.86
                    let naoPawRect = CGRect(x: end.x - naoPawW * 0.5, y: end.y - naoPawH * 0.5, width: naoPawW, height: naoPawH)
                    RGBA.hex(0x746A58).setFill(in: ctx)
                    ctx.fillEllipse(in: naoPawRect)
                    ctx.saveGState()
                    ctx.addEllipse(in: naoPawRect)
                    ctx.clip()
                    pawRGBA(coat).setFill(in: ctx)
                    let naoR = naoPawW * 0.5
                    for (dx, dy, rxT, ryT): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                        (-naoR * 0.50, naoR * 0.48, naoR * 0.40, naoR * 0.42),
                        ( 0.0,         naoR * 0.54, naoR * 0.42, naoR * 0.44),
                        ( naoR * 0.50, naoR * 0.48, naoR * 0.40, naoR * 0.42)
                    ] {
                        ctx.fillEllipse(in: CGRect(x: end.x + dx - rxT, y: end.y + dy - ryT, width: rxT * 2.0, height: ryT * 2.0))
                    }
                    RGBA.hex(0x9E9890, 0.55).setStroke(in: ctx)
                    ctx.setLineWidth(0.95)
                    ctx.setLineCap(.round)
                    for dx: CGFloat in [-pawR * 0.26, pawR * 0.26] {
                        ctx.move(to: CGPoint(x: end.x + dx, y: end.y + pawR * 0.22))
                        ctx.addLine(to: CGPoint(x: end.x + dx, y: end.y + pawR * 0.82))
                    }
                    ctx.strokePath()
                    ctx.restoreGState()
                } else {
                    // Smooth feathered mitten-cuff transition (~0.60 -> 0.78) along start -> end + solid rounded paw tip!
                    let cuffGrad: CGGradient?
                    switch coat {
                    case .tabbyMittens:   cuffGrad = tabbyMittensCuffGradient
                    case .silverShaded:   cuffGrad = silverShadedCuffGradient
                    case .munchkinDobby:  cuffGrad = munchkinDobbyCuffGradient
                    case .ragdollTagore:  cuffGrad = ragdollTagoreCuffGradient
                    case .devonRex:       cuffGrad = devonRexCuffGradient
                    default:              cuffGrad = silverWuhuaCuffGradient
                    }
                    drawFeatheredMittenCuff(cuffGrad)
                    if coat == .ragdollTagore {
                        // Delicate warm smoky-taupe forearm rim so Tagore's seal-brown sleeves stay legible on dark backgrounds + crisp warm-ivory mittens & dainty toe-clefts!
                        let outerBase = outlineOnLeftSide ? count : 0
                        if count > 4 {
                            RGBA.hex(0x8C7563, 0.42).setStroke(in: ctx)
                            ctx.setLineWidth(1.05)
                            ctx.setLineCap(.round)
                            ctx.move(to: buf[outerBase + 3])
                            for idx in 4..<count { ctx.addLine(to: buf[outerBase + idx]) }
                            ctx.strokePath()
                        }
                        RGBA.hex(0xB5A698, 0.52).setStroke(in: ctx)
                        ctx.setLineWidth(1.05)
                        ctx.strokeEllipse(in: pawRect)
                        RGBA.hex(0xB5A698, 0.48).setStroke(in: ctx)
                        ctx.setLineWidth(1.0)
                        ctx.setLineCap(.round)
                        for dx: CGFloat in [-2.5, 2.5] {
                            ctx.move(to: CGPoint(x: end.x + dx, y: end.y + 0.5))
                            ctx.addLine(to: CGPoint(x: end.x + dx, y: end.y + 4.5))
                        }
                        ctx.strokePath()
                    }
                }

                if (coat == .silverShaded || coat == .chinchillaYige) && end.y < start.y - 6.0 {
                    // Crisp soft plush contour when lifting white/frosted paw up over chest/chin!
                    RGBA.hex(coat == .chinchillaYige ? 0xB4BECC : 0x838A94, coat == .chinchillaYige ? 0.52 : 0.58).setStroke(in: ctx)
                    ctx.setLineWidth(1.1)
                    ctx.setLineCap(.round)
                    ctx.strokeEllipse(in: pawRect)
                }

                if coat == .silverWuhua || coat == .chinchillaYige || coat == .blueWhiteGougou || coat == .devonRex {
                    // Subtle soft silver-slate / pearl / lambskin-taupe contour around snow-white/ivory arm & paw
                    let armContour: RGBA = (coat == .blueWhiteGougou)
                        ? RGBA.hex(0x8D94A0, 0.56)
                        : (coat == .devonRex
                            ? RGBA.hex(0x9E9288, 0.46)
                            : RGBA.hex(coat == .chinchillaYige ? 0xB4BECC : 0x9EA4AE, coat == .chinchillaYige ? 0.48 : 0.54))
                    armContour.setStroke(in: ctx)
                    ctx.setLineWidth(1.05)
                    ctx.setLineCap(.round)
                    let outerBase = outlineOnLeftSide ? count : 0
                    if count > 5 {
                        ctx.move(to: buf[outerBase + 4])
                        for idx in 5..<count { ctx.addLine(to: buf[outerBase + idx]) }
                        ctx.strokePath()
                    }
                    ctx.strokeEllipse(in: pawRect)

                    // Soft toe-cleft lines on white/frosted/ivory front paws
                    let toeCleft: RGBA = (coat == .blueWhiteGougou)
                        ? RGBA.hex(0x8D94A0, 0.52)
                        : (coat == .devonRex
                            ? RGBA.hex(0xA6988D, 0.44)
                            : RGBA.hex(coat == .chinchillaYige ? 0xB4BECC : 0x9DA3AC, 0.46))
                    toeCleft.setStroke(in: ctx)
                    ctx.setLineWidth(1.0)
                    ctx.setLineCap(.round)
                    for dx: CGFloat in [-2.4, 2.4] {
                        ctx.move(to: CGPoint(x: end.x + dx, y: end.y + 0.5))
                        ctx.addLine(to: CGPoint(x: end.x + dx, y: end.y + 4.5))
                    }
                    ctx.strokePath()
                }

                // Part 5 — Fluffy Feathered Forelegs ("Fur Pants") & Paw Toe-Tufts (Chinchilla Yige only; Tagore's seal-mitted forearms stay smooth & plush when moving!)
                if coat == .chinchillaYige {
                    let isYigeLimb = (coat == .chinchillaYige)
                    let outerBase = outlineOnLeftSide ? count : 0
                    let outSign: CGFloat = outlineOnLeftSide ? -1.0 : 1.0
                    let furSpecs: [(t: CGFloat, len: CGFloat)] = [(0.36, 7.2), (0.56, 6.8), (0.74, 5.6)]

                    ctx.saveGState()
                    ctx.setLineCap(.round)
                    ctx.setLineJoin(.round)
                    for fs in furSpecs {
                        let idx = max(2, min(count - 2, Int((fs.t * CGFloat(steps)).rounded())))
                        let edgePt = buf[outerBase + idx]
                        let prevPt = buf[outerBase + max(0, idx - 1)]
                        let nextPt = buf[outerBase + min(count - 1, idx + 1)]
                        let tan = quadTangent(start, control, end, t: fs.t)
                        let tLen = max(0.001, hypot(tan.x, tan.y))
                        let tx = tan.x / tLen
                        let ty = tan.y / tLen
                        let ox = (-ty) * outSign
                        let oy = tx * outSign

                        let rootTop = CGPoint(x: prevPt.x - ox * 1.8, y: prevPt.y - oy * 1.8)
                        let rootBot = CGPoint(x: nextPt.x - ox * 1.6, y: nextPt.y - oy * 1.6)
                        let tipPt = CGPoint(x: edgePt.x + ox * fs.len + tx * 2.8, y: edgePt.y + oy * fs.len + ty * 2.8)
                        let cTop = CGPoint(x: edgePt.x + ox * (fs.len * 0.58), y: edgePt.y + oy * (fs.len * 0.58))
                        let cBot = CGPoint(x: nextPt.x + ox * (fs.len * 0.36) + tx * 1.4, y: nextPt.y + oy * (fs.len * 0.36) + ty * 1.4)

                        let tuftFill: RGBA
                        let tuftRim: RGBA
                        if isYigeLimb {
                            tuftFill = RGBA.hex(0xFFFFFF, 0.98)
                            tuftRim = RGBA.hex(0xB4BECC, 0.45)
                        } else if fs.t <= 0.46 || fs.t >= 0.72 {
                            // Matches Tagore's snow-white upper arm (0.0..0.48) and snow-white mitten cuff (0.72..1.0)!
                            tuftFill = RGBA.hex(0xFAF9F6, 0.98)
                            tuftRim = RGBA.hex(0xB8AFA4, 0.48)
                        } else {
                            // Warm muted walnut-seal mid-forearm fur tuft
                            tuftFill = RGBA.hex(0x755E4E, 0.98)
                            tuftRim = RGBA.hex(0xA89688, 0.48)
                        }

                        let tuft = CGMutablePath()
                        tuft.move(to: rootTop)
                        tuft.addQuadCurve(to: tipPt, control: cTop)
                        tuft.addQuadCurve(to: rootBot, control: cBot)
                        tuft.closeSubpath()
                        tuftFill.setFill(in: ctx)
                        ctx.addPath(tuft)
                        ctx.fillPath()

                        let tuftEdge = CGMutablePath()
                        tuftEdge.move(to: rootTop)
                        tuftEdge.addQuadCurve(to: tipPt, control: cTop)
                        tuftEdge.addQuadCurve(to: rootBot, control: cBot)
                        tuftRim.setStroke(in: ctx)
                        ctx.setLineWidth(0.85)
                        ctx.addPath(tuftEdge)
                        ctx.strokePath()
                    }

                    // 2 tiny delicate white toe-tuft wisps (3.5pt) peeking out from sides/front of each paw!
                    let toeFill: RGBA = isYigeLimb ? RGBA.hex(0xFFFFFF, 0.98) : RGBA.hex(0xFAF9F6, 0.98)
                    let toeRim: RGBA = isYigeLimb ? RGBA.hex(0xB4BECC, 0.46) : RGBA.hex(0xA89C92, 0.50)
                    for sideDir: CGFloat in [-1.0, 1.0] {
                        let basePt = CGPoint(x: end.x + sideDir * (pawR * 0.70), y: end.y + pawR * 0.40)
                        let wispTop = CGPoint(x: basePt.x - sideDir * 1.2, y: basePt.y - 1.6)
                        let wispBot = CGPoint(x: basePt.x - sideDir * 1.8, y: basePt.y + 1.4)
                        let wispTip = CGPoint(x: basePt.x + sideDir * 3.4, y: basePt.y + 1.8)
                        let toeWisp = CGMutablePath()
                        toeWisp.move(to: wispTop)
                        toeWisp.addQuadCurve(to: wispTip, control: CGPoint(x: basePt.x + sideDir * 1.6, y: basePt.y - 0.3))
                        toeWisp.addQuadCurve(to: wispBot, control: CGPoint(x: basePt.x + sideDir * 0.8, y: basePt.y + 1.8))
                        toeWisp.closeSubpath()
                        toeFill.setFill(in: ctx)
                        ctx.addPath(toeWisp)
                        ctx.fillPath()

                        let toeEdge = CGMutablePath()
                        toeEdge.move(to: wispTop)
                        toeEdge.addQuadCurve(to: wispTip, control: CGPoint(x: basePt.x + sideDir * 1.6, y: basePt.y - 0.3))
                        toeEdge.addQuadCurve(to: wispBot, control: CGPoint(x: basePt.x + sideDir * 0.8, y: basePt.y + 1.8))
                        toeRim.setStroke(in: ctx)
                        ctx.setLineWidth(0.75)
                        ctx.addPath(toeEdge)
                        ctx.strokePath()
                    }
                    ctx.restoreGState()
                }
            } else if coat != .siamese {
                let useDarkArmSleeve = (coat == .tabbyMittens || coat == .silverShaded || !patterned(coat))
                (useDarkArmSleeve ? limbRGBA(coat) : pawRGBA(coat)).setFill(in: ctx)
                ctx.addPath(limbPath)
                ctx.fillPath()
                if !patterned(coat) { ctx.fillEllipse(in: pawRect) }
                if patterned(coat) {
                    drawFeatheredMittenCuff(classicMittenCuffGradient)
                }
            } else {
                // Siamese chocolate-dipped socks gradient along the limb!
                // Starts transparent at shoulder (0.0) so it melts 100% seamlessly into the creamy chest!
                ctx.saveGState()
                ctx.addPath(limbPath)
                ctx.clip()
                if let grad = siameseLimbGradient {
                    ctx.drawLinearGradient(grad, start: start, end: end, options: [.drawsAfterEndLocation])
                }
                ctx.restoreGState()

                // Solid rich espresso-chocolate rounded paw tip (no winding-rule overlap artifacts!)
                siamesePointRGBA.setFill(in: ctx)
                ctx.fillEllipse(in: pawRect)

                // Clean outer edge outline on Siamese arm (fading in below shoulder) so it reads crisply over light backgrounds
                siameseOutlineRGBA.withAlpha(0.72).setStroke(in: ctx)
                ctx.setLineWidth(1.25)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                let outerBase = outlineOnLeftSide ? count : 0
                if count > 4 {
                    ctx.move(to: buf[outerBase + 3])
                    for idx in 4..<(count - 1) { ctx.addLine(to: buf[outerBase + idx]) }
                    ctx.strokePath()
                }
            }

            // Crisp separation stroke along upper-to-mid arm where it crosses the torso
            let highlightBase = outlineOnLeftSide ? 0 : count
            if count > 6 && coat != .classicBlack {
                let strokeRGBA: RGBA
                if coat == .siamese {
                    strokeRGBA = siameseOutlineRGBA.withAlpha(siameseOutlineRGBA.a * outlineAlpha * 0.78)
                } else {
                    let base = creaseRGBA(coat)
                    strokeRGBA = base.withAlpha(base.a * outlineAlpha * 0.9)
                }
                strokeRGBA.setStroke(in: ctx)
                ctx.setLineWidth(1.35)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                let startIdx = isCustomHomeCat(coat) ? 4 : 2
                let endIdx = Int(CGFloat(count - 1) * 0.68)
                ctx.move(to: buf[highlightBase + startIdx])
                for idx in (startIdx + 1)...endIdx {
                    ctx.addLine(to: buf[highlightBase + idx])
                }
                ctx.strokePath()
            }
            ctx.restoreGState()
        }
    }

    // MARK: - Floating Mechanical Keycap Popups

    private static func drawFloatingKeycaps(in ctx: CGContext, physics: CatPhysics) {
        let isFlipped = CatSettings.shared.flipHorizontal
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
            let styleID = badge.label.count <= 1 ? 0 : 1
            let tl = cachedTextLine(badge.label, styleID: styleID)
            let w: CGFloat = max(23, ceil(tl.width) + 12)
            let h: CGFloat = 22

            ctx.saveGState()
            ctx.setAlpha(alpha)
            ctx.translateBy(x: badge.position.x, y: badge.position.y)
            ctx.rotate(by: badge.rotation)
            ctx.scaleBy(x: isFlipped ? -scale : scale, y: scale)

            // 3D bottom keycap edge / shadow
            let baseRect = CGRect(x: -w * 0.5, y: -h * 0.5 + 2.5, width: w, height: h)
            let basePath = CGPath(roundedRect: baseRect, cornerWidth: 5.5, cornerHeight: 5.5, transform: nil)
            ctx.setFillColor(red: 0.15, green: 0.15, blue: 0.17, alpha: 0.95)
            ctx.addPath(basePath)
            ctx.fillPath()

            // Crisp white mechanical keycap top face
            let faceRect = CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: h)
            let facePath = CGPath(roundedRect: faceRect, cornerWidth: 5.2, cornerHeight: 5.2, transform: nil)
            ctx.setFillColor(red: 0.975, green: 0.972, blue: 0.952, alpha: 1.0)
            ctx.addPath(facePath)
            ctx.fillPath()

            ctx.setStrokeColor(red: 0.16, green: 0.16, blue: 0.18, alpha: 1.0)
            ctx.setLineWidth(1.45)
            ctx.addPath(facePath)
            ctx.strokePath()

            // Centered bold key label via cached CoreText CTLine (zero allocations!)
            drawCenteredTextLine(tl, in: ctx, centerX: 0, centerY: 0, yOffset: -0.5)

            ctx.restoreGState()
        }
    }

    // MARK: - Solo Play Vector Props (Yarn Ball & Butterfly)

    private static func soloPropAlpha(progress: CGFloat, fadeIn: CGFloat = 0.10, fadeOut: CGFloat = 0.12) -> CGFloat {
        let p = max(0, min(1, progress))
        if p < fadeIn {
            let u = p / max(0.001, fadeIn)
            return u * u * (3.0 - 2.0 * u)
        }
        if p > 1.0 - fadeOut {
            let u = max(0, (1.0 - p) / max(0.001, fadeOut))
            return u * u * (3.0 - 2.0 * u)
        }
        return 1.0
    }

    private static func drawSoloPlayProps(
        in ctx: CGContext,
        physics: CatPhysics,
        coat: CatCoatTheme,
        headCenter: CGPoint
    ) {
        switch physics.soloPlayKind {
        case .yarnBall:
            drawSoloYarnBall(in: ctx, physics: physics)
        case .butterflyChase:
            drawSoloButterfly(in: ctx, physics: physics)
        case .snackMunch:
            drawSoloSnackMunch(in: ctx, physics: physics, coat: coat, headCenter: headCenter)
        case .ornamentBat, .giftUnwrap:
            if CatSettings.shared.effectiveChristmasActive {
                ChristmasStageRenderer.drawSoloFestivePlayProps(in: ctx, physics: physics, coat: coat, headCenter: headCenter)
            }
        default:
            break
        }
    }

    // MARK: - All-Coat Fish-Treat Munch: .snackMunch (掏出一把小鱼干塞嘴里吃)

    private static func drawSnackMunchMouth(
        in ctx: CGContext,
        yawRad: CGFloat,
        pitchRad: CGFloat,
        physics: CatPhysics,
        coat: CatCoatTheme
    ) {
        let chew = abs(sin(physics.snackMunchPhase))
        let puff = max(0, min(1, physics.snackCheekPuff))
        let yShift: CGFloat
        switch coat {
        case .exoticMimi:     yShift = -3.4
        case .siamese:        yShift = -2.2
        case .chinchillaYige: yShift = -1.8
        case .devonRex:       yShift = -1.2
        default:              yShift = 0.0
        }

        let philtrumTop = projectHead3D(x: 0, y: 12.1 + yShift, z: 30.0, yawRad: yawRad, pitchRad: pitchRad).pt
        let lipCenter   = projectHead3D(x: 0, y: 14.3 + yShift - chew * 0.5, z: 30.1, yawRad: yawRad, pitchRad: pitchRad).pt
        let lipLeft     = projectHead3D(x: -(6.2 + puff * 1.3), y: 14.2 + yShift - chew * 0.7, z: 29.5, yawRad: yawRad, pitchRad: pitchRad).pt
        let lipRight    = projectHead3D(x:  (6.2 + puff * 1.3), y: 14.2 + yShift - chew * 0.7, z: 29.5, yawRad: yawRad, pitchRad: pitchRad).pt
        let ctrlLeft    = projectHead3D(x: -(3.2 + puff * 0.7), y: 17.6 + yShift - chew * 0.4, z: 29.8, yawRad: yawRad, pitchRad: pitchRad).pt
        let ctrlRight   = projectHead3D(x:  (3.2 + puff * 0.7), y: 17.6 + yShift - chew * 0.4, z: 29.8, yawRad: yawRad, pitchRad: pitchRad).pt

        let mouthCenter = projectHead3D(x: 0, y: 15.8 + yShift + chew * 1.4, z: 30.0, yawRad: yawRad, pitchRad: pitchRad).pt
        let rx: CGFloat = 2.8 + chew * 2.9 + puff * 0.7
        let ry: CGFloat = 0.8 + chew * 3.5

        ctx.saveGState()

        // Animated open `nom-nom` mouth cavity + tiny pink tongue + crunchy kibble bit!
        if ry > 1.05 {
            let cavity = CGMutablePath()
            cavity.move(to: CGPoint(x: mouthCenter.x - rx, y: mouthCenter.y - ry * 0.35))
            cavity.addQuadCurve(
                to: CGPoint(x: mouthCenter.x + rx, y: mouthCenter.y - ry * 0.35),
                control: CGPoint(x: mouthCenter.x, y: mouthCenter.y - ry * 0.92)
            )
            cavity.addCurve(
                to: CGPoint(x: mouthCenter.x - rx, y: mouthCenter.y - ry * 0.35),
                control1: CGPoint(x: mouthCenter.x + rx * 0.92, y: mouthCenter.y + ry * 1.35),
                control2: CGPoint(x: mouthCenter.x - rx * 0.92, y: mouthCenter.y + ry * 1.35)
            )
            cavity.closeSubpath()

            RGBA.hex(0x882332, 0.96).setFill(in: ctx)
            ctx.addPath(cavity)
            ctx.fillPath()

            ctx.saveGState()
            ctx.addPath(cavity)
            ctx.clip()

            // Tiny sweet pink tongue bobbing inside
            RGBA.hex(0xFF8DA3, 0.95).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(
                x: mouthCenter.x - rx * 0.68,
                y: mouthCenter.y + ry * 0.05,
                width: rx * 1.36,
                height: ry * 1.15
            ))

            // Tiny crunchy golden kibble morsel peeking mid-bite!
            if chew > 0.44 {
                RGBA.hex(0xC68642, 0.95).setFill(in: ctx)
                ctx.fillEllipse(in: CGRect(
                    x: mouthCenter.x + 0.4,
                    y: mouthCenter.y - ry * 0.42,
                    width: 2.8,
                    height: 2.2
                ))
            }
            ctx.restoreGState()

            RGBA.hex(0x521C25, 0.78).setStroke(in: ctx)
            ctx.setLineWidth(0.85)
            ctx.addPath(cavity)
            ctx.strokePath()
        }

        // Cute bouncy `ω` upper peanut-cheek smile curves above the chomping jaw
        let lipCol: RGBA
        switch coat {
        case .classicBlack:
            lipCol = RGBA(0.80, 0.82, 0.85, 0.72)
        case .siamese:
            lipCol = RGBA(0.82, 0.70, 0.60, 0.78)
        case .tabbyMittens:
            lipCol = RGBA.hex(0x3D3732, 0.84)
        default:
            lipCol = RGBA.hex(0x56595F, 0.84)
        }
        lipCol.setStroke(in: ctx)
        ctx.setLineWidth(1.22)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: philtrumTop)
        ctx.addLine(to: lipCenter)
        ctx.move(to: lipLeft)
        ctx.addQuadCurve(to: lipCenter, control: ctrlLeft)
        ctx.addQuadCurve(to: lipRight, control: ctrlRight)
        ctx.strokePath()

        ctx.restoreGState()
    }

    private static func drawKibblePiece(
        in ctx: CGContext,
        center: CGPoint,
        size: CGFloat,
        rotation: CGFloat,
        kind: Int
    ) {
        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: rotation)

        let outline = RGBA.hex(0x744519, 0.88)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        if kind == 0 {
            // Cute mini golden fish-cracker (小鱼干饼干)!
            let fish = CGMutablePath()
            fish.move(to: CGPoint(x: -size * 1.15, y: 0))
            fish.addQuadCurve(to: CGPoint(x: size * 0.55, y: -size * 0.62), control: CGPoint(x: -size * 0.35, y: -size * 0.88))
            fish.addLine(to: CGPoint(x: size * 1.22, y: -size * 0.68))
            fish.addLine(to: CGPoint(x: size * 0.88, y: 0))
            fish.addLine(to: CGPoint(x: size * 1.22, y: size * 0.68))
            fish.addLine(to: CGPoint(x: size * 0.55, y: size * 0.62))
            fish.addQuadCurve(to: CGPoint(x: -size * 1.15, y: 0), control: CGPoint(x: -size * 0.35, y: size * 0.88))
            fish.closeSubpath()

            RGBA.hex(0xD38E43).setFill(in: ctx)
            ctx.addPath(fish)
            ctx.fillPath()

            outline.setStroke(in: ctx)
            ctx.setLineWidth(0.82)
            ctx.addPath(fish)
            ctx.strokePath()

            RGBA.hex(0xF6C683, 0.72).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -size * 0.55, y: -size * 0.32, width: size * 0.65, height: size * 0.30))
        } else if kind == 1 {
            // Crunchy 4-lobed star/clover kibble pellet
            let star = CGMutablePath()
            for k in 0..<8 {
                let rad = (k % 2 == 0) ? size * 0.96 : size * 0.56
                let ang = CGFloat(k) * (.pi * 0.25)
                let pt = CGPoint(x: cos(ang) * rad, y: sin(ang) * rad)
                if k == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
            }
            star.closeSubpath()

            RGBA.hex(0xC68642).setFill(in: ctx)
            ctx.addPath(star)
            ctx.fillPath()

            outline.setStroke(in: ctx)
            ctx.setLineWidth(0.80)
            ctx.addPath(star)
            ctx.strokePath()

            RGBA.hex(0xE8AF6B, 0.65).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -size * 0.35, y: -size * 0.38, width: size * 0.52, height: size * 0.42))
        } else {
            // Plump roasted round/oval kibble pellet (#A86B2D / #C68642)
            let rect = CGRect(x: -size * 0.92, y: -size * 0.76, width: size * 1.84, height: size * 1.52)
            RGBA.hex(kind % 2 == 0 ? 0xA86B2D : 0xBF7E3A).setFill(in: ctx)
            ctx.fillEllipse(in: rect)

            outline.setStroke(in: ctx)
            ctx.setLineWidth(0.80)
            ctx.strokeEllipse(in: rect)

            RGBA.hex(0xE6AD6C, 0.62).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -size * 0.45, y: -size * 0.42, width: size * 0.68, height: size * 0.40))
        }

        ctx.restoreGState()
    }

    private static func drawSnackMunchBowl(in ctx: CGContext, physics: CatPhysics) {
        let alpha = soloPropAlpha(progress: physics.soloPlayProgress, fadeIn: 0.08, fadeOut: 0.12)
        guard alpha > 0.01 else { return }

        let isOuterLeft = physics.soloSideSign < 0
        let pawPt = physics.rightPaw.point
        let bowlRefX: CGFloat = isOuterLeft ? 146.0 : 222.0
        let dipDirect = max(0, 1.0 - hypot(pawPt.x - bowlRefX, pawPt.y - 236.0) / 22.0)
        let dipScoop = max(0, 1.0 - abs(pawPt.y - 236.0) / 18.0) * 0.75
        let dipProximity = max(dipDirect, dipScoop)
        let jiggleRot = sin(physics.snackMunchPhase * 1.4) * 0.06 * dipProximity
        let popScale = 0.86 + 0.14 * alpha
        let cx: CGFloat = isOuterLeft ? 132.0 : 235.5
        let cy: CGFloat = (isOuterLeft ? 238.5 : 241.5) + dipProximity * 1.1
        let baseTilt: CGFloat = isOuterLeft ? -0.07 : 0.08

        ctx.saveGState()
        ctx.setAlpha(alpha)

        // Soft desk shadow under snack pouch/bowl
        RGBA(0.05, 0.04, 0.06, 0.20).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: cx - 16.5 * popScale, y: cy + 5.2, width: 33.0 * popScale, height: 7.4 * popScale))

        ctx.translateBy(x: cx, y: cy)
        ctx.scaleBy(x: popScale, y: popScale)
        ctx.rotate(by: baseTilt + jiggleRot)

        // Back inner rim of pastel sakura-cream cat-food bowl
        RGBA.hex(0xD98B9E).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -13.5, y: -6.8, width: 27.0, height: 8.4))

        // Heaped mound of crunchy golden kibble & fish-crackers inside bowl!
        let moundOffsets: [(CGFloat, CGFloat, CGFloat, CGFloat, Int)] = [
            (-7.2, -3.6, 2.8, -0.3, 2),
            (-2.4, -5.2, 3.0,  0.4, 1),
            ( 3.2, -4.8, 3.1, -0.2, 0),
            ( 7.6, -3.2, 2.7,  0.6, 3),
            (-4.6, -1.8, 2.9,  0.2, 0),
            ( 0.8, -2.0, 2.9, -0.5, 2),
            ( 5.4, -1.6, 2.7,  0.1, 1)
        ]
        for (ox, oy, sz, rot, kind) in moundOffsets {
            drawKibblePiece(in: ctx, center: CGPoint(x: ox, y: oy), size: sz, rotation: rot, kind: kind)
        }

        // Cute flared ceramic pastel treat bowl front body
        let bowl = CGMutablePath()
        bowl.move(to: CGPoint(x: -13.8, y: -2.4))
        bowl.addQuadCurve(to: CGPoint(x: 13.8, y: -2.4), control: CGPoint(x: 0, y: 1.6))
        bowl.addLine(to: CGPoint(x: 15.6, y: 7.6))
        bowl.addQuadCurve(to: CGPoint(x: -15.6, y: 7.6), control: CGPoint(x: 0, y: 11.4))
        bowl.closeSubpath()

        RGBA.hex(0xFFE6EE).setFill(in: ctx)
        ctx.addPath(bowl)
        ctx.fillPath()

        // Pastel rose upper lip band
        let rim = CGMutablePath()
        rim.move(to: CGPoint(x: -14.2, y: -2.5))
        rim.addQuadCurve(to: CGPoint(x: 14.2, y: -2.5), control: CGPoint(x: 0, y: 1.5))
        RGBA.hex(0xF4A6B8).setStroke(in: ctx)
        ctx.setLineWidth(2.2)
        ctx.setLineCap(.round)
        ctx.addPath(rim)
        ctx.strokePath()

        RGBA.hex(0xBA7286, 0.82).setStroke(in: ctx)
        ctx.setLineWidth(1.0)
        ctx.addPath(bowl)
        ctx.strokePath()

        // Tiny cute pink fish emblem on front of the bowl
        RGBA.hex(0xF28CA4, 0.90).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -3.2, y: 2.6, width: 5.2, height: 3.1))
        let tail = CGMutablePath()
        tail.move(to: CGPoint(x: 1.6, y: 4.15))
        tail.addLine(to: CGPoint(x: 4.0, y: 2.5))
        tail.addLine(to: CGPoint(x: 4.0, y: 5.8))
        tail.closeSubpath()
        ctx.addPath(tail)
        ctx.fillPath()

        ctx.restoreGState()
    }

    private static func drawSoloSnackMunch(
        in ctx: CGContext,
        physics: CatPhysics,
        coat: CatCoatTheme,
        headCenter: CGPoint
    ) {
        let alpha = soloPropAlpha(progress: physics.soloPlayProgress, fadeIn: 0.07, fadeOut: 0.12)
        guard alpha > 0.01 else { return }

        ctx.saveGState()
        ctx.setAlpha(alpha)

        // 1. Handful of 5–6 crunchy golden kibble pellets & fish-crackers held right on Milkee's scooping rightPaw!
        let pawPt = physics.rightPaw.point
        let remainingFrac = max(0, min(1, (0.94 - physics.soloPlayProgress) / 0.20))
        if remainingFrac > 0.05 {
            let wobbleX = sin(physics.snackMunchPhase * 1.5) * 0.7
            let wobbleY = cos(physics.snackMunchPhase * 1.5) * 0.6
            // Keep kibble cluster slightly lower-outer on the palm when near mouth so the nom-nom mouth & pink tongue stay visible!
            let nearMouth = max(0, min(1, (182.0 - pawPt.y) / 26.0))
            let holdCenter = CGPoint(
                x: pawPt.x - 1.2 + nearMouth * 3.2 + wobbleX,
                y: pawPt.y - 2.4 + nearMouth * 4.2 + wobbleY
            )

            ctx.saveGState()
            ctx.setAlpha(alpha * min(1.0, remainingFrac * 1.25))

            let kibbleCluster: [(CGFloat, CGFloat, CGFloat, CGFloat, Int)] = [
                (-4.8, -2.6, 3.5, -0.38, 0), // Mini golden fish-cracker
                ( 3.0, -3.8, 3.2,  0.25, 2), // Roasted round kibble
                (-0.6, -5.8, 3.3,  0.52, 1), // Star/clover kibble
                ( 5.2,  0.3, 3.4,  0.44, 0), // Second fish-cracker
                (-5.2,  1.3, 3.0, -0.20, 3), // Plump oval kibble
                ( 0.5,  0.6, 3.2,  0.12, 1)  // Center crunchy star kibble
            ]
            let visibleCount = max(2, Int(ceil(CGFloat(kibbleCluster.count) * remainingFrac)))
            for idx in 0..<visibleCount {
                let item = kibbleCluster[idx]
                drawKibblePiece(
                    in: ctx,
                    center: CGPoint(x: holdCenter.x + item.0, y: holdCenter.y + item.1),
                    size: item.2,
                    rotation: item.3 + sin(physics.snackMunchPhase * 0.5 + CGFloat(idx)) * 0.12,
                    kind: item.4
                )
            }

            // Cute mitten paw fingers cupping the bottom of the kibble handful (all 15 coats)!
            let pawCol = pawRGBA(coat)
            let rimCol: RGBA = (coat == .classicBlack)
                ? blackOutlineRGBA.withAlpha(0.75)
                : ((coat == .siamese || coat == .ragdollTagore) ? RGBA.hex(0x2C211C, 0.65) : RGBA.hex(0x888F98, 0.58))
            for (dx, dy, rxT, ryT): (CGFloat, CGFloat, CGFloat, CGFloat) in [
                (-4.2, 3.4, 2.9, 2.3),
                ( 0.0, 4.1, 3.1, 2.4),
                ( 4.2, 3.3, 2.9, 2.3)
            ] {
                let toeRect = CGRect(x: holdCenter.x + dx - rxT, y: holdCenter.y + dy - ryT, width: rxT * 2, height: ryT * 2)
                pawCol.setFill(in: ctx)
                ctx.fillEllipse(in: toeRect)
                rimCol.setStroke(in: ctx)
                ctx.setLineWidth(0.85)
                ctx.strokeEllipse(in: toeRect)
            }

            ctx.restoreGState()
        }

        // 2. 4 tiny golden kibble crumbs bouncing playfully off chin/whiskers synchronized with snackMunchPhase!
        if physics.snackCheekPuff > 0.14 {
            let crumbFade = min(1.0, (physics.snackCheekPuff - 0.14) / 0.25)
            let chinOffsetY: CGFloat = (coat == .exoticMimi) ? 13.6 : 16.2
            let chinOrigin = CGPoint(
                x: headCenter.x + physics.headYaw.value * 4.0,
                y: headCenter.y + chinOffsetY + physics.headPitch.value * 2.5
            )
            let baseCycle = physics.snackMunchPhase / (.pi * 1.15)
            for i in 0..<4 {
                let rawU = (baseCycle + CGFloat(i) * 0.25).truncatingRemainder(dividingBy: 1.0)
                let u = rawU < 0 ? rawU + 1.0 : rawU
                let cAlpha = sin(u * .pi) * crumbFade
                guard cAlpha > 0.04 else { continue }

                let sign: CGFloat = (i % 2 == 0) ? -1.0 : 1.0
                let spread: CGFloat = (i < 2) ? 1.0 : 0.72
                let cx = chinOrigin.x + sign * (5.5 + u * 22.0 * spread)
                let cy = chinOrigin.y - u * (9.5 * spread) + u * u * 27.0
                let r: CGFloat = (1.9 - u * 0.45) * ((i % 2 == 0) ? 1.05 : 0.90)

                ctx.saveGState()
                ctx.setAlpha(alpha * cAlpha)
                ctx.translateBy(x: cx, y: cy)
                ctx.rotate(by: u * 5.2 * sign + CGFloat(i))

                let cRect = CGRect(x: -r, y: -r * 0.82, width: r * 2.0, height: r * 1.64)
                (i % 2 == 0 ? RGBA.hex(0xC68642) : RGBA.hex(0xE0A25B)).setFill(in: ctx)
                ctx.fillEllipse(in: cRect)
                RGBA.hex(0x744519, 0.80).setStroke(in: ctx)
                ctx.setLineWidth(0.65)
                ctx.strokeEllipse(in: cRect)
                ctx.restoreGState()
            }
        }

        ctx.restoreGState()
    }

    // MARK: - Milkee Exclusive 2: .bellyUpCute (肚皮朝上对着我卖萌)

    private static func drawBellyUpBuddy(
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
            let tailStrokeBase = ctx.path
            ctx.strokePath()

            if patterned(coat), let line = tailStrokeBase {
                ctx.saveGState()
                ctx.addPath(line.copy(strokingWithWidth: tailW, lineCap: .round, lineJoin: .round, miterLimit: 10))
                ctx.clip()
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
                        let nx = -dy / len * 9.0, ny = dx / len * 9.0
                        ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                        ctx.addLine(to: CGPoint(x: p.x - nx, y: p.y - ny))
                        ctx.strokePath()
                    }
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
                        let hw = tailW * 0.44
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
                let tipScale: CGFloat
                if isDatou {
                    tipCol = RGBA.hex(0x1B1714, 0.98); tipScale = 0.66
                } else if isGougou {
                    tipCol = RGBA.hex(0x2A2E36, 0.96); tipScale = 0.63
                } else if isDobby {
                    tipCol = RGBA.hex(0x635C55, 0.84); tipScale = 0.62
                } else if isDevon {
                    tipCol = RGBA.hex(0x4B382B, 0.94); tipScale = 0.62
                } else if isExotic {
                    tipCol = RGBA.hex(0x1F1A15, 0.95); tipScale = 0.62
                } else if coat == .tabbyMittens || isNaonao {
                    tipCol = RGBA.hex(0x181716, 0.92); tipScale = 0.62
                } else if coat == .silverWuhua {
                    tipCol = RGBA.hex(0x787E87, 0.48); tipScale = 0.62
                } else {
                    tipCol = RGBA.hex(0x636870, 0.56); tipScale = 0.62
                }
                tipCol.setFill(in: ctx)
                let capR = tailW * tipScale
                ctx.fillEllipse(in: CGRect(x: tTip.x - capR, y: tTip.y - capR, width: capR * 2, height: capR * 2))
                ctx.restoreGState()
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

                if let irisSprite = cachedIrisSprite(for: eyeTheme) {
                    ctx.saveGState()
                    ctx.translateBy(x: -rx, y: ry)
                    ctx.scaleBy(x: 1.0, y: -1.0)
                    ctx.draw(irisSprite, in: CGRect(x: 0, y: 0, width: rx * 2.0, height: ry * 2.0))
                    ctx.restoreGState()
                } else {
                    eyePrimaryRGBA(eyeTheme).setFill(in: ctx)
                    ctx.fill(eyeRect)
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
                if eyeTheme == .emeraldSilver {
                    RGBA.hex(0x6D6A49, 0.50).setFill(in: ctx)
                    ctx.fillEllipse(in: pupilRect.insetBy(dx: -1.2, dy: -1.2))
                }
                catBlackRGBA.setFill(in: ctx)
                ctx.fillEllipse(in: pupilRect)

                // Glossy catchlights!
                let gScale: CGFloat = isExotic ? 0.68 : 1.0
                ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.96)
                ctx.fillEllipse(in: CGRect(x: px - 5.2 * gScale, y: py - 5.8 * gScale, width: 4.8 * gScale, height: 4.6 * gScale))
                ctx.setFillColor(red: 1.0, green: 0.98, blue: 0.99, alpha: 0.72)
                ctx.fillEllipse(in: CGRect(x: px + 2.2 * gScale, y: py + 2.0 * gScale, width: 2.5 * gScale, height: 2.5 * gScale))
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
                let armCurve = CGMutablePath()
                armCurve.move(to: shoulderPt)
                armCurve.addQuadCurve(to: wristPt, control: bunnyCtrl)
                ctx.saveGState()
                ctx.addPath(armCurve.copy(strokingWithWidth: bunnyArmW, lineCap: .round, lineJoin: .round, miterLimit: 10))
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

    static func drawPosePawFoot(
        in ctx: CGContext,
        at pt: CGPoint,
        angle: CGFloat,
        rx: CGFloat,
        ry: CGFloat,
        coat: CatCoatTheme,
        showBeans: Bool
    ) {
        let isDarkRim = (coat == .classicBlack)
        let rim = poseOuterRimRGBA(coat)
        let fillCol: RGBA = (coat == .classicBlack) ? catBlackRGBA : pawRGBA(coat)
        ctx.saveGState()
        ctx.translateBy(x: pt.x, y: pt.y)
        ctx.rotate(by: angle)
        let rect = CGRect(x: -rx, y: -ry, width: rx * 2.0, height: ry * 2.0)
        fillCol.setFill(in: ctx)
        ctx.fillEllipse(in: rect)
        rim.setStroke(in: ctx)
        ctx.setLineWidth(isDarkRim ? 1.5 : 1.0)
        ctx.strokeEllipse(in: rect)

        if showBeans {
            let beans = posePawBeanColors(coat)
            beans.shade.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -rx * 0.34, y: -ry * 0.05, width: rx * 0.68, height: ry * 0.56))
            beans.fill.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: -rx * 0.30, y: -ry * 0.10, width: rx * 0.60, height: ry * 0.48))
            for (bx, by): (CGFloat, CGFloat) in [(-rx * 0.44, -ry * 0.34), (0, -ry * 0.48), (rx * 0.44, -ry * 0.34)] {
                ctx.fillEllipse(in: CGRect(x: bx - 1.55, y: by - 1.45, width: 3.1, height: 2.9))
            }
        } else {
            // Subtle spread toe separation lines for planted stretching paws
            creaseRGBA(coat).setStroke(in: ctx)
            ctx.setLineWidth(0.95)
            ctx.setLineCap(.round)
            for ty: CGFloat in [-ry * 0.28, ry * 0.24] {
                ctx.move(to: CGPoint(x: -rx * 0.85, y: ty))
                ctx.addLine(to: CGPoint(x: -rx * 0.32, y: ty + 0.4))
            }
            ctx.strokePath()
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
        let pathCopy = ctx.path
        ctx.strokePath()

        if let line = pathCopy {
            ctx.saveGState()
            ctx.addPath(line.copy(strokingWithWidth: width, lineCap: .round, lineJoin: .round, miterLimit: 10))
            ctx.clip()

            if let strokeCol = poseStripeColor(coat) {
                strokeCol.setStroke(in: ctx)
                ctx.setLineWidth(3.4)
                ctx.setLineCap(.butt)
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
                    let nx = -ty * (width * 0.56), ny = tx * (width * 0.56)
                    ctx.move(to: CGPoint(x: p.x + nx, y: p.y + ny))
                    ctx.addQuadCurve(
                        to: CGPoint(x: p.x - nx, y: p.y - ny),
                        control: CGPoint(x: p.x + tx * 1.0, y: p.y + ty * 1.0)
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
                    let nx = -ty * (width * 0.44), ny = tx * (width * 0.44)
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
            switch coat {
            case .goldenDatou:     tipCapCol = RGBA.hex(0x1B1714, 0.96)
            case .blueWhiteGougou: tipCapCol = RGBA.hex(0x2A2E36, 0.94)
            case .devonRex:        tipCapCol = RGBA.hex(0x4B382B, 0.94)
            case .exoticMimi:      tipCapCol = RGBA.hex(0x1F1A15, 0.94)
            case .tabbyMittens, .tabbyNaonao: tipCapCol = RGBA.hex(0x181716, 0.92)
            case .munchkinDobby:   tipCapCol = RGBA.hex(0x635C55, 0.84)
            case .orangeWhite:     tipCapCol = RGBA.hex(0xFAF8F2, 0.94)
            case .silverShaded:    tipCapCol = RGBA.hex(0x636870, 0.50)
            case .silverWuhua:     tipCapCol = RGBA.hex(0x787E87, 0.44)
            default:               tipCapCol = nil
            }
            if let tipCapCol {
                tipCapCol.setFill(in: ctx)
                let capR = width * 0.62
                ctx.fillEllipse(in: CGRect(x: tip.x - capR, y: tip.y - capR, width: capR * 2.0, height: capR * 2.0))
            }
            ctx.restoreGState()
        }
        ctx.restoreGState()
    }

    static func drawPoseLegStroke(
        in ctx: CGContext,
        start: CGPoint,
        control: CGPoint,
        end: CGPoint,
        width: CGFloat,
        coat: CatCoatTheme,
        withSock: Bool = true,
        drawOutline: Bool = true
    ) {
        let isDarkRim = (coat == .classicBlack)
        let legCol: RGBA = (coat == .orangeWhite) ? RGBA.hex(0xD89049) : limbRGBA(coat)
        ctx.saveGState()
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        if drawOutline {
            if isDarkRim {
                blackOutlineRGBA.setStroke(in: ctx)
                ctx.setLineWidth(width + blackOutlineWidth * 2.0)
            } else {
                poseOuterRimRGBA(coat).setStroke(in: ctx)
                ctx.setLineWidth(width + 1.8)
            }
            ctx.move(to: start)
            ctx.addQuadCurve(to: end, control: control)
            ctx.strokePath()
        }

        legCol.setStroke(in: ctx)
        ctx.setLineWidth(width)
        ctx.move(to: start)
        ctx.addQuadCurve(to: end, control: control)
        let basePath = ctx.path
        ctx.strokePath()

        if let line = basePath {
            ctx.saveGState()
            ctx.addPath(line.copy(strokingWithWidth: width, lineCap: .round, lineJoin: .round, miterLimit: 10))
            ctx.clip()

            if let stripeCol = poseStripeColor(coat) {
                stripeCol.setStroke(in: ctx)
                ctx.setLineWidth(2.8)
                for rt: CGFloat in [0.28, 0.48, 0.66] {
                    let pt = quadPoint(start, control, end, t: rt)
                    let tan = quadTangent(start, control, end, t: rt)
                    let len = max(0.001, hypot(tan.x, tan.y))
                    let nx = -tan.y / len * (width * 0.62)
                    let ny = tan.x / len * (width * 0.62)
                    ctx.move(to: CGPoint(x: pt.x + nx, y: pt.y + ny))
                    ctx.addLine(to: CGPoint(x: pt.x - nx, y: pt.y - ny))
                }
                ctx.strokePath()
            }

            if withSock && coat != .classicBlack && coat != .siamese && coat != .exoticMimi {
                let sockStart = quadPoint(start, control, end, t: 0.72)
                pawRGBA(coat).setStroke(in: ctx)
                ctx.setLineWidth(width + 1.0)
                ctx.move(to: sockStart)
                ctx.addLine(to: end)
                ctx.strokePath()
            }
            ctx.restoreGState()
        }
        ctx.restoreGState()
    }

    /// Builds & draws a low-angle tapered stretched feline forearm with coat gradient, tabby rings, white mitten sock & 3 spread gripping toes!
    static func makeStretchForearmPath(
        shoulder: CGPoint,
        control: CGPoint,
        wrist: CGPoint,
        startW: CGFloat,
        endW: CGFloat
    ) -> CGPath {
        let steps = 12
        var upper: [CGPoint] = []
        var lower: [CGPoint] = []
        upper.reserveCapacity(steps + 1)
        lower.reserveCapacity(steps + 1)
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let p = quadPoint(shoulder, control, wrist, t: t)
            let tan = quadTangent(shoulder, control, wrist, t: t)
            let len = max(0.001, hypot(tan.x, tan.y))
            let nx = -tan.y / len, ny = tan.x / len
            let hw = (startW + (endW - startW) * t) * 0.5
            upper.append(CGPoint(x: p.x + nx * hw, y: p.y + ny * hw))
            lower.append(CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
        }
        let path = CGMutablePath()
        path.move(to: upper[0])
        for i in 1...steps { path.addLine(to: upper[i]) }
        path.addQuadCurve(
            to: lower[steps],
            control: CGPoint(x: wrist.x - 5.0, y: wrist.y + 1.0)
        )
        for i in stride(from: steps - 1, through: 0, by: -1) { path.addLine(to: lower[i]) }
        path.closeSubpath()
        return path
    }

    /// Open-shoulder outer rim path for stretched/sprawled forearms (NEVER strokes across the shoulder base so there is ZERO blunt cutoff seam!)
    static func makeStretchForearmRimPath(
        shoulder: CGPoint,
        control: CGPoint,
        wrist: CGPoint,
        startW: CGFloat,
        endW: CGFloat
    ) -> CGPath {
        let steps = 12
        var upper: [CGPoint] = []
        var lower: [CGPoint] = []
        upper.reserveCapacity(steps + 1)
        lower.reserveCapacity(steps + 1)
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let p = quadPoint(shoulder, control, wrist, t: t)
            let tan = quadTangent(shoulder, control, wrist, t: t)
            let len = max(0.001, hypot(tan.x, tan.y))
            let nx = -tan.y / len, ny = tan.x / len
            let hw = (startW + (endW - startW) * t) * 0.5
            upper.append(CGPoint(x: p.x + nx * hw, y: p.y + ny * hw))
            lower.append(CGPoint(x: p.x - nx * hw, y: p.y - ny * hw))
        }
        let path = CGMutablePath()
        let startIdx = 2
        path.move(to: upper[startIdx])
        for i in (startIdx + 1)...steps { path.addLine(to: upper[i]) }
        path.addQuadCurve(
            to: lower[steps],
            control: CGPoint(x: wrist.x - 5.0, y: wrist.y + 1.0)
        )
        for i in stride(from: steps - 1, through: startIdx, by: -1) { path.addLine(to: lower[i]) }
        return path
    }

    // MARK: - Wearable Wardrobe: 5 Hats (`drawHat`) & 6 Scarves/Collars (`drawNeckAccessory`)

    private static func drawHat(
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

    private static func drawNeckAccessory(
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

    private static func drawSoloYarnBall(in ctx: CGContext, physics: CatPhysics) {
        let alpha = soloPropAlpha(progress: physics.soloPlayProgress, fadeIn: 0.10, fadeOut: 0.12)
        guard alpha > 0.005 else { return }

        let pos = physics.yarnBallPos
        let r: CGFloat = 13.5
        let popScale: CGFloat = 0.84 + 0.16 * alpha
        let lift = max(0, 254.0 - pos.y)

        ctx.saveGState()
        ctx.setAlpha(alpha)

        // 1. Soft drop shadow underneath on the keyboard
        let shadowScale = max(0.55, 1.0 - lift / 36.0) * popScale
        let shadowY: CGFloat = 266.5
        let outerShadowRect = CGRect(
            x: pos.x - r * 1.12 * shadowScale,
            y: shadowY - 4.4 * shadowScale,
            width: r * 2.24 * shadowScale,
            height: 8.8 * shadowScale
        )
        RGBA(0.05, 0.04, 0.06, 0.18 * shadowScale).setFill(in: ctx)
        ctx.fillEllipse(in: outerShadowRect)

        let innerShadowRect = CGRect(
            x: pos.x - r * 0.72 * shadowScale,
            y: shadowY - 2.5 * shadowScale,
            width: r * 1.44 * shadowScale,
            height: 5.0 * shadowScale
        )
        RGBA(0.05, 0.04, 0.06, 0.22 * shadowScale).setFill(in: ctx)
        ctx.fillEllipse(in: innerShadowRect)

        // 2. Playful trailing loose yarn thread curving gracefully behind the ball
        let t = physics.soloPlayElapsed
        let trailDir = -cos(t * 2.55) // Smoothly trails opposite to horizontal rolling velocity
        let wave = sin(t * 7.2) * 3.2
        let tailStart = CGPoint(x: pos.x + trailDir * 6.5 * popScale, y: pos.y + r * 0.62 * popScale)
        let tailCtrl1 = CGPoint(x: pos.x + trailDir * 17.5 * popScale, y: pos.y + (r * 0.95 + wave) * popScale)
        let tailCtrl2 = CGPoint(x: pos.x + trailDir * 23.0 * popScale, y: pos.y + (r * 0.35 - wave * 0.85) * popScale)
        let tailEnd   = CGPoint(x: pos.x + trailDir * 30.5 * popScale, y: pos.y + (r * 0.78 + wave * 0.5) * popScale)

        let threadPath = CGMutablePath()
        threadPath.move(to: tailStart)
        threadPath.addCurve(to: tailEnd, control1: tailCtrl1, control2: tailCtrl2)

        let isFestiveYarn = CatSettings.shared.effectiveChristmasActive

        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        (isFestiveYarn ? RGBA.hex(0x7E121B, 0.58) : RGBA.hex(0xC8564D, 0.55)).setStroke(in: ctx)
        ctx.setLineWidth(3.1 * popScale)
        ctx.addPath(threadPath)
        ctx.strokePath()

        (isFestiveYarn ? RGBA.hex(0xC9242E, 0.96) : RGBA.hex(0xF27D72, 0.96)).setStroke(in: ctx)
        ctx.setLineWidth(2.1 * popScale)
        ctx.addPath(threadPath)
        ctx.strokePath()

        (isFestiveYarn ? RGBA.hex(0xF48A90, 0.66) : RGBA.hex(0xFFB3A7, 0.68)).setStroke(in: ctx)
        ctx.setLineWidth(0.85 * popScale)
        ctx.addPath(threadPath)
        ctx.strokePath()

        // 3. Rich coral-pink (or Christmas crimson-and-pine!) sphere with rotated crossing yarn-strand bundles
        ctx.saveGState()
        ctx.translateBy(x: pos.x, y: pos.y)
        ctx.scaleBy(x: popScale, y: popScale)

        let ballRect = CGRect(x: -r, y: -r, width: r * 2.0, height: r * 2.0)
        let ballPath = CGPath(ellipseIn: ballRect, transform: nil)

        ctx.saveGState()
        ctx.addPath(ballPath)
        ctx.clip()

        if let grad = isFestiveYarn ? festiveYarnBallGradient : yarnBallGradient {
            ctx.drawRadialGradient(
                grad,
                startCenter: CGPoint(x: -r * 0.34, y: -r * 0.36),
                startRadius: 0.6,
                endCenter: CGPoint(x: r * 0.14, y: r * 0.16),
                endRadius: r * 1.18,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        } else {
            (isFestiveYarn ? RGBA.hex(0xC9242E) : RGBA.hex(0xF27D72)).setFill(in: ctx)
            ctx.fill(ballRect)
        }

        // Rotated yarn-strand curves in 3 crossing bundles so the ball visibly rolls
        ctx.saveGState()
        ctx.rotate(by: physics.yarnBallSpin)
        ctx.setLineCap(.round)
        let bundleAngles: [CGFloat] = [0.22, 1.28, 2.34]
        let strandOffsets: [CGFloat] = [-5.2, 0.0, 5.2]
        for (bIdx, angle) in bundleAngles.enumerated() {
            ctx.saveGState()
            ctx.rotate(by: angle)
            let isPineStripeBundle = isFestiveYarn && (bIdx != 0)
            for (sIdx, offset) in strandOffsets.enumerated() {
                let strand = CGMutablePath()
                strand.move(to: CGPoint(x: -r * 1.18, y: offset - 2.4))
                strand.addQuadCurve(
                    to: CGPoint(x: r * 1.18, y: offset + 2.4),
                    control: CGPoint(x: 0, y: offset + 5.0)
                )
                let usePine = isPineStripeBundle && (sIdx == 1 || bIdx == 1)
                let strandStroke = isFestiveYarn
                    ? (usePine ? RGBA.hex(0x1E683E, 0.86) : RGBA.hex(0x88141D, 0.52))
                    : RGBA.hex(0xB8473F, 0.48)
                strandStroke.setStroke(in: ctx)
                ctx.setLineWidth(usePine ? 2.45 : 2.15)
                ctx.addPath(strand)
                ctx.strokePath()

                let highlight = CGMutablePath()
                highlight.move(to: CGPoint(x: -r * 1.18, y: offset - 3.1))
                highlight.addQuadCurve(
                    to: CGPoint(x: r * 1.18, y: offset + 1.7),
                    control: CGPoint(x: 0, y: offset + 4.2)
                )
                let hiStroke = isFestiveYarn
                    ? (usePine ? RGBA.hex(0x52B57A, 0.64) : RGBA.hex(0xF58A90, 0.56))
                    : RGBA.hex(0xFFD0C7, 0.56)
                hiStroke.setStroke(in: ctx)
                ctx.setLineWidth(0.95)
                ctx.addPath(highlight)
                ctx.strokePath()
            }
            ctx.restoreGState()
        }
        ctx.restoreGState()

        // Anchored upper-left soft sheen so 3D lighting stays consistent as yarn spins
        (isFestiveYarn ? RGBA.hex(0xFFD6D9, 0.30) : RGBA.hex(0xFFE4DE, 0.30)).setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -r * 0.68, y: -r * 0.72, width: r * 0.76, height: r * 0.46))

        ctx.restoreGState()

        // Crisp deeper rim outline
        (isFestiveYarn ? RGBA.hex(0x7A1018, 0.86) : RGBA.hex(0xC8564D, 0.80)).setStroke(in: ctx)
        ctx.setLineWidth(1.15)
        ctx.addPath(ballPath)
        ctx.strokePath()

        ctx.restoreGState()
        ctx.restoreGState()
    }

    private static func drawSoloButterfly(in ctx: CGContext, physics: CatPhysics) {
        let alpha = soloPropAlpha(progress: physics.soloPlayProgress, fadeIn: 0.10, fadeOut: 0.12)
        guard alpha > 0.005 else { return }

        let pos = physics.butterflyPos
        let t = physics.soloPlayElapsed
        let popScale: CGFloat = 0.80 + 0.20 * alpha

        ctx.saveGState()
        ctx.setAlpha(alpha)

        // 1. Subtle dotted flutter trail along recent figure-8 trajectory
        let centerX = pos.x - sin(t * 2.6) * 54.0
        for i in 1...6 {
            let pastT = t - CGFloat(i) * 0.068
            guard pastT > 0 else { continue }
            let tx = centerX + sin(pastT * 2.6) * 54.0
            let ty = 74.0 + sin(pastT * 5.2) * 14.0
            let frac = 1.0 - CGFloat(i) / 7.0
            let dotR: CGFloat = 0.9 + frac * 1.45
            let dotColor = (i % 2 == 1)
                ? RGBA.hex(0x9AD4FF, 0.56 * frac)
                : RGBA.hex(0xFFE27A, 0.54 * frac)
            dotColor.setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: tx - dotR, y: ty - dotR, width: dotR * 2.0, height: dotR * 2.0))
        }

        // 2. Delicate pastel vector butterfly with flapping wings
        let vx = cos(t * 2.6) * 54.0 * 2.6
        let vy = cos(t * 5.2) * 14.0 * 5.2
        let bankAngle = max(-0.36, min(0.36, vx * 0.0022 + vy * 0.0010))
        let flap = abs(cos(physics.butterflyWingPhase))
        let wingScaleX: CGFloat = 0.24 + 0.76 * flap

        ctx.saveGState()
        ctx.translateBy(x: pos.x, y: pos.y)
        ctx.scaleBy(x: popScale, y: popScale)
        ctx.rotate(by: bankAngle)

        // Upper & lower wings (mirrored left & right)
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            ctx.saveGState()
            ctx.scaleBy(x: side * wingScaleX, y: 1.0)

            // Upper wing (soft sky-lavender)
            let upperWing = CGMutablePath()
            upperWing.move(to: CGPoint(x: 0.4, y: -1.4))
            upperWing.addCurve(
                to: CGPoint(x: 13.8, y: -6.8),
                control1: CGPoint(x: 4.5, y: -11.5),
                control2: CGPoint(x: 13.2, y: -12.6)
            )
            upperWing.addCurve(
                to: CGPoint(x: 0.4, y: 2.2),
                control1: CGPoint(x: 14.4, y: -1.0),
                control2: CGPoint(x: 7.4, y: 2.6)
            )
            upperWing.closeSubpath()

            ctx.saveGState()
            ctx.addPath(upperWing)
            ctx.clip()
            if let grad = butterflyUpperWingGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: 13.5, y: -10.5),
                    end: CGPoint(x: 0.5, y: 2.0),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0x9AD4FF, 0.95).setFill(in: ctx)
                ctx.fillPath()
            }
            // Warm-gold inner wing spot & pearly catchlight
            RGBA.hex(0xFFE27A, 0.80).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: 5.6, y: -7.2, width: 4.2, height: 3.4))
            RGBA.white.withAlpha(0.55).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: 9.8, y: -8.6, width: 1.9, height: 1.6))
            ctx.restoreGState()

            RGBA.hex(0x5B89BD, 0.58).setStroke(in: ctx)
            ctx.setLineWidth(0.85)
            ctx.addPath(upperWing)
            ctx.strokePath()

            // Lower wing (warm-gold)
            let lowerWing = CGMutablePath()
            lowerWing.move(to: CGPoint(x: 0.4, y: 1.4))
            lowerWing.addCurve(
                to: CGPoint(x: 9.8, y: 7.4),
                control1: CGPoint(x: 7.4, y: 1.6),
                control2: CGPoint(x: 11.4, y: 4.0)
            )
            lowerWing.addCurve(
                to: CGPoint(x: 0.4, y: 5.8),
                control1: CGPoint(x: 8.2, y: 10.8),
                control2: CGPoint(x: 2.6, y: 9.8)
            )
            lowerWing.closeSubpath()

            ctx.saveGState()
            ctx.addPath(lowerWing)
            ctx.clip()
            if let grad = butterflyLowerWingGradient {
                ctx.drawLinearGradient(
                    grad,
                    start: CGPoint(x: 1.0, y: 1.5),
                    end: CGPoint(x: 9.5, y: 9.5),
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
            } else {
                RGBA.hex(0xFFE27A, 0.95).setFill(in: ctx)
                ctx.fillPath()
            }
            RGBA.hex(0x9AD4FF, 0.58).setFill(in: ctx)
            ctx.fillEllipse(in: CGRect(x: 4.0, y: 4.4, width: 3.0, height: 2.4))
            ctx.restoreGState()

            RGBA.hex(0xC2903A, 0.56).setStroke(in: ctx)
            ctx.setLineWidth(0.85)
            ctx.addPath(lowerWing)
            ctx.strokePath()

            ctx.restoreGState()
        }

        // Crisp dark body & tiny curling antennae
        let bodyColor = RGBA.hex(0x2B2538, 0.95)
        bodyColor.setFill(in: ctx)
        ctx.fillEllipse(in: CGRect(x: -1.35, y: -4.2, width: 2.7, height: 10.6))
        ctx.fillEllipse(in: CGRect(x: -1.65, y: -6.2, width: 3.3, height: 3.1))

        bodyColor.setStroke(in: ctx)
        ctx.setLineWidth(0.85)
        ctx.setLineCap(.round)
        for side in [-1.0 as CGFloat, 1.0 as CGFloat] {
            let antenna = CGMutablePath()
            antenna.move(to: CGPoint(x: side * 0.6, y: -5.6))
            antenna.addQuadCurve(
                to: CGPoint(x: side * 4.2, y: -10.2),
                control: CGPoint(x: side * 1.6, y: -9.4)
            )
            ctx.addPath(antenna)
            ctx.strokePath()
            ctx.fillEllipse(in: CGRect(x: side * 4.2 - 0.85, y: -10.2 - 0.85, width: 1.7, height: 1.7))
        }

        ctx.restoreGState()
        ctx.restoreGState()
    }

    // MARK: - Subtle Petting Sparkles & Sleep Z

    private static func drawSparkles(in ctx: CGContext, physics: CatPhysics, eyeTheme: EyeColorTheme, isFlipped: Bool) {
        let primaryRGBA = eyePrimaryRGBA(eyeTheme)
        for sp in physics.sparkles {
            let p = sp.age / sp.lifetime
            let alpha = sin(min(1.0, p) * .pi)
            ctx.saveGState()
            ctx.setAlpha(alpha * 0.85)
            if sp.isSleepZ {
                let zLine = cachedTextLine("z", styleID: 5)
                let zScale = (11.0 + p * 3.0) / 12.0
                primaryRGBA.setFill(in: ctx)
                ctx.translateBy(x: sp.position.x, y: sp.position.y)
                ctx.scaleBy(x: isFlipped ? -zScale : zScale, y: zScale)
                ctx.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
                ctx.textPosition = CGPoint(x: -zLine.width * 0.5, y: zLine.ascent)
                CTLineDraw(zLine.line, ctx)
            } else {
                // Tiny glowing chartreuse 4-point star
                let r: CGFloat = 3.5 + p * 1.5
                ctx.translateBy(x: sp.position.x, y: sp.position.y)
                primaryRGBA.setFill(in: ctx)
                let star = CGMutablePath()
                star.move(to: CGPoint(x: 0, y: -r))
                star.addQuadCurve(to: CGPoint(x: r, y: 0), control: CGPoint(x: 0.8, y: -0.8))
                star.addQuadCurve(to: CGPoint(x: 0, y: r), control: CGPoint(x: 0.8, y: 0.8))
                star.addQuadCurve(to: CGPoint(x: -r, y: 0), control: CGPoint(x: -0.8, y: 0.8))
                star.addQuadCurve(to: CGPoint(x: 0, y: -r), control: CGPoint(x: -0.8, y: -0.8))
                star.closeSubpath()
                ctx.addPath(star)
                ctx.fillPath()
            }
            ctx.restoreGState()
        }
    }

    // MARK: - Non-Intrusive Permission Pill

    private static func drawPermissionPill(in ctx: CGContext, text: String) {
        let r = permissionPillRect
        let path = CGPath(roundedRect: r, cornerWidth: 11, cornerHeight: 11, transform: nil)

        ctx.saveGState()
        ctx.setFillColor(red: 0.11, green: 0.11, blue: 0.13, alpha: 0.90)
        ctx.addPath(path)
        ctx.fillPath()

        ctx.setStrokeColor(red: 0.79, green: 0.95, blue: 0.25, alpha: 0.90)
        ctx.setLineWidth(1.2)
        ctx.addPath(path)
        ctx.strokePath()

        let tl = cachedTextLine(text, styleID: 4)
        drawCenteredTextLine(tl, in: ctx, centerX: r.midX, centerY: r.midY, yOffset: -0.5)

        ctx.restoreGState()
    }

    // MARK: - Geometry & Color Helpers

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

    static func quadPoint(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, t: CGFloat) -> CGPoint {
        let mt = 1 - t
        return CGPoint(
            x: mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x,
            y: mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y
        )
    }

    static func quadTangent(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, t: CGFloat) -> CGPoint {
        let mt = 1 - t
        return CGPoint(
            x: 2 * mt * (p1.x - p0.x) + 2 * t * (p2.x - p1.x),
            y: 2 * mt * (p1.y - p0.y) + 2 * t * (p2.y - p1.y)
        )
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

    static func drawRadialGlow(in ctx: CGContext, center: CGPoint, radius: CGFloat, color: RGBA) {
        guard radius > 0, color.a > 0.001, let mask = radialGlowMask else { return }
        let drawR = radius * (32.0 / 31.0)
        let rect = CGRect(x: center.x - drawR, y: center.y - drawR, width: drawR * 2, height: drawR * 2)
        ctx.saveGState()
        ctx.clip(to: rect, mask: mask)
        color.setFill(in: ctx)
        ctx.fill(rect)
        ctx.restoreGState()
    }
}

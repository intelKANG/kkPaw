// Hand-authored custom companion coat patterns and lookup dispatcher.
// Kept separate from CoatPatterns.swift so running scripts/generate-coat-patterns.py
// can never overwrite custom companion artwork.
import CoreGraphics

extension CoatPatterns {
    static let silverShaded: [CoatMark] = [
        // Plush bright silver-white chest & belly ruff on the chubby torso
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xF7F6F2, alpha: 0.95, points: [
            CGPoint(x: 0, y: -74), CGPoint(x: 20, y: -70), CGPoint(x: 36, y: -58), CGPoint(x: 44, y: -40),
            CGPoint(x: 45, y: -18), CGPoint(x: 39, y: 4), CGPoint(x: 28, y: 23), CGPoint(x: 13, y: 35),
            CGPoint(x: 0, y: 38), CGPoint(x: -13, y: 35), CGPoint(x: -28, y: 23), CGPoint(x: -39, y: 4),
            CGPoint(x: -45, y: -18), CGPoint(x: -44, y: -40), CGPoint(x: -36, y: -58), CGPoint(x: -20, y: -70)
        ]),
        // Soft diffused silver-tipped flank shading on chubby sides (never harsh stripes!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 5.5, rgb: 0x9A9EA4, alpha: 0.18, points: [
            CGPoint(x: -57, y: -36), CGPoint(x: -49, y: -37), CGPoint(x: -42, y: -34)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 5.2, rgb: 0x9A9EA4, alpha: 0.16, points: [
            CGPoint(x: -58, y: -15), CGPoint(x: -50, y: -16), CGPoint(x: -43, y: -13)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 5.5, rgb: 0x9A9EA4, alpha: 0.18, points: [
            CGPoint(x: 57, y: -36), CGPoint(x: 49, y: -37), CGPoint(x: 42, y: -34)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 5.2, rgb: 0x9A9EA4, alpha: 0.16, points: [
            CGPoint(x: 58, y: -15), CGPoint(x: 50, y: -16), CGPoint(x: 43, y: -13)
        ]),
        // Extra-chubby cream-white lower cheeks, round peanut whisker pads & plush chin
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF8F7F3, alpha: 0.97, points: [
            CGPoint(x: 0, y: 1), CGPoint(x: -12, y: 3), CGPoint(x: -28, y: 7), CGPoint(x: -43, y: 13),
            CGPoint(x: -46, y: 21), CGPoint(x: -39, y: 30), CGPoint(x: -25, y: 36), CGPoint(x: -11, y: 39),
            CGPoint(x: 0, y: 40), CGPoint(x: 11, y: 39), CGPoint(x: 25, y: 36), CGPoint(x: 39, y: 30),
            CGPoint(x: 46, y: 21), CGPoint(x: 43, y: 13), CGPoint(x: 28, y: 7), CGPoint(x: 12, y: 3)
        ]),
        // Photo-accurate soft misty central silver brow line + delicate flanking shading (photo 2!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.4, rgb: 0x6F7378, alpha: 0.46, points: [
            CGPoint(x: 0, y: -30), CGPoint(x: -0.2, y: -23), CGPoint(x: 0.1, y: -16), CGPoint(x: 0, y: -9)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.6, rgb: 0x7D8187, alpha: 0.28, points: [
            CGPoint(x: -10.5, y: -29), CGPoint(x: -9.5, y: -23), CGPoint(x: -8.0, y: -16)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.6, rgb: 0x7D8187, alpha: 0.28, points: [
            CGPoint(x: 10.5, y: -29), CGPoint(x: 9.5, y: -23), CGPoint(x: 8.0, y: -16)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.2, rgb: 0x888C92, alpha: 0.20, points: [
            CGPoint(x: -19.5, y: -26), CGPoint(x: -18.0, y: -20), CGPoint(x: -16.0, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.2, rgb: 0x888C92, alpha: 0.20, points: [
            CGPoint(x: 19.5, y: -26), CGPoint(x: 18.0, y: -20), CGPoint(x: 16.0, y: -15)
        ]),
        // Subtle soft cheek shading arcs
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.4, rgb: 0x8A8E94, alpha: 0.22, points: [
            CGPoint(x: -32, y: 0), CGPoint(x: -38, y: 2.2), CGPoint(x: -44, y: 4.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.4, rgb: 0x8A8E94, alpha: 0.22, points: [
            CGPoint(x: 32, y: 0), CGPoint(x: 38, y: 2.2), CGPoint(x: 44, y: 4.0)
        ]),
    ]

    static let tabbyMittens: [CoatMark] = [
        // Subtle compact white chest locket tucked neatly BELOW a dark tabby collar band (never merging into a long beard!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xF6F5F0, alpha: 0.96, points: [
            CGPoint(x: -2, y: -54), CGPoint(x: 11, y: -52), CGPoint(x: 15, y: -44), CGPoint(x: 11, y: -35.5),
            CGPoint(x: 0, y: -33), CGPoint(x: -12, y: -35.5), CGPoint(x: -17, y: -43), CGPoint(x: -13, y: -51)
        ]),
        // Dark tabby collar band cleanly separating the white chin from the chest locket (photo 1 & 3!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.4, rgb: 0x1D1C1A, alpha: 0.88, points: [
            CGPoint(x: -24, y: -60.0), CGPoint(x: -12, y: -56.5), CGPoint(x: 0, y: -55.5), CGPoint(x: 12, y: -56.5), CGPoint(x: 24, y: -60.0)
        ]),
        // Rich charcoal-black mackerel tabby stripes along slim torso & shoulders
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.6, rgb: 0x1D1C1A, alpha: 0.86, points: [
            CGPoint(x: -42, y: -48), CGPoint(x: -35, y: -47), CGPoint(x: -28, y: -43), CGPoint(x: -22, y: -38)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.6, rgb: 0x1D1C1A, alpha: 0.86, points: [
            CGPoint(x: 42, y: -48), CGPoint(x: 35, y: -47), CGPoint(x: 28, y: -43), CGPoint(x: 22, y: -38)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.8, rgb: 0x1D1C1A, alpha: 0.86, points: [
            CGPoint(x: -43, y: -32), CGPoint(x: -35, y: -32), CGPoint(x: -27, y: -28), CGPoint(x: -20, y: -22)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.8, rgb: 0x1D1C1A, alpha: 0.86, points: [
            CGPoint(x: 43, y: -32), CGPoint(x: 35, y: -32), CGPoint(x: 27, y: -28), CGPoint(x: 20, y: -22)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.6, rgb: 0x1D1C1A, alpha: 0.84, points: [
            CGPoint(x: -42, y: -15), CGPoint(x: -34, y: -16), CGPoint(x: -26, y: -13), CGPoint(x: -19, y: -8)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.6, rgb: 0x1D1C1A, alpha: 0.84, points: [
            CGPoint(x: 42, y: -15), CGPoint(x: 34, y: -16), CGPoint(x: 26, y: -13), CGPoint(x: 19, y: -8)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.2, rgb: 0x1D1C1A, alpha: 0.80, points: [
            CGPoint(x: -39, y: 0), CGPoint(x: -32, y: -1), CGPoint(x: -24, y: 2)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.2, rgb: 0x1D1C1A, alpha: 0.80, points: [
            CGPoint(x: 39, y: 0), CGPoint(x: 32, y: -1), CGPoint(x: 24, y: 2)
        ]),
        // Lower tabby necklace band below the chest locket
        CoatMark(head: false, skull: false, clipToBib: false, width: 2.8, rgb: 0x1D1C1A, alpha: 0.78, points: [
            CGPoint(x: -18, y: -30), CGPoint(x: -9, y: -26), CGPoint(x: 0, y: -25), CGPoint(x: 9, y: -26), CGPoint(x: 18, y: -30)
        ]),
        // Warm rufous caramel-ochre nose bridge & right whisker pad tint (photo 3 signature!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x9C6F49, alpha: 0.65, points: [
            CGPoint(x: -4, y: -6), CGPoint(x: 5, y: -6), CGPoint(x: 9, y: 4), CGPoint(x: 15, y: 12),
            CGPoint(x: 12, y: 18), CGPoint(x: 2, y: 19), CGPoint(x: -6, y: 14), CGPoint(x: -5, y: 3)
        ]),
        // Bold charcoal-black forehead 'M' & crown stripes
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.9, rgb: 0x191817, alpha: 0.92, points: [
            CGPoint(x: 0, y: -33), CGPoint(x: 0.2, y: -25), CGPoint(x: 0, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x191817, alpha: 0.92, points: [
            CGPoint(x: -9.5, y: -32), CGPoint(x: -9.0, y: -24), CGPoint(x: -6.8, y: -14), CGPoint(x: -12.5, y: -10)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x191817, alpha: 0.92, points: [
            CGPoint(x: 9.5, y: -32), CGPoint(x: 9.0, y: -24), CGPoint(x: 6.8, y: -14), CGPoint(x: 12.5, y: -10)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.6, rgb: 0x191817, alpha: 0.88, points: [
            CGPoint(x: -19, y: -29), CGPoint(x: -17.5, y: -21), CGPoint(x: -15.5, y: -14)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.6, rgb: 0x191817, alpha: 0.88, points: [
            CGPoint(x: 19, y: -29), CGPoint(x: 17.5, y: -21), CGPoint(x: 15.5, y: -14)
        ]),
        // Crisp double Egyptian cheek stripes on both sides
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x191817, alpha: 0.90, points: [
            CGPoint(x: -28, y: 1), CGPoint(x: -34, y: 3.5), CGPoint(x: -39, y: 5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x191817, alpha: 0.88, points: [
            CGPoint(x: -26, y: 10), CGPoint(x: -33, y: 12.5), CGPoint(x: -38, y: 13.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x191817, alpha: 0.90, points: [
            CGPoint(x: 28, y: 1), CGPoint(x: 34, y: 3.5), CGPoint(x: 39, y: 5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x191817, alpha: 0.88, points: [
            CGPoint(x: 26, y: 10), CGPoint(x: 33, y: 12.5), CGPoint(x: 38, y: 13.5)
        ]),
        // Delicate white nose-bridge hairline streak + asymmetric viewer-left white muzzle pad & neat white chin!
        CoatMark(head: true, skull: false, clipToBib: false, width: 1.5, rgb: 0xF7F6F2, alpha: 0.92, points: [
            CGPoint(x: 0.6, y: -9.5), CGPoint(x: -0.4, y: -3.5), CGPoint(x: -1.8, y: 4.5), CGPoint(x: -4.2, y: 9.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF7F6F2, alpha: 0.98, points: [
            CGPoint(x: -3.5, y: 7.2), CGPoint(x: -9.8, y: 9.5), CGPoint(x: -14.8, y: 13.8),
            CGPoint(x: -16.2, y: 19.2), CGPoint(x: -13.0, y: 24.5), CGPoint(x: -6.5, y: 27.2),
            CGPoint(x: 0.5, y: 27.5), CGPoint(x: 7.5, y: 26.5), CGPoint(x: 11.8, y: 23.0),
            CGPoint(x: 11.2, y: 18.2), CGPoint(x: 6.2, y: 15.8), CGPoint(x: 1.2, y: 14.5),
            CGPoint(x: -1.8, y: 10.8)
        ]),
    ]

    static let silverWuhua: [CoatMark] = [
        // Pure snow-cream front chest & belly plush fur (NS12 chinchilla-bright!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xFAF9F6, alpha: 0.97, points: [
            CGPoint(x: 0, y: -76), CGPoint(x: 21, y: -72), CGPoint(x: 35, y: -58), CGPoint(x: 41, y: -38),
            CGPoint(x: 41, y: -16), CGPoint(x: 36, y: 6), CGPoint(x: 25, y: 24), CGPoint(x: 11, y: 35),
            CGPoint(x: 0, y: 37), CGPoint(x: -11, y: 35), CGPoint(x: -25, y: 24), CGPoint(x: -36, y: 6),
            CGPoint(x: -41, y: -16), CGPoint(x: -41, y: -38), CGPoint(x: -35, y: -58), CGPoint(x: -21, y: -72)
        ]),
        // Photo 2 & 4 signature: soft diffused warm champagne-cream neck ruff wash (smooth plush area, never harsh stripes!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xEADFD0, alpha: 0.48, points: [
            CGPoint(x: 0, y: -64), CGPoint(x: 22, y: -60), CGPoint(x: 34, y: -50), CGPoint(x: 32, y: -38),
            CGPoint(x: 18, y: -32), CGPoint(x: 0, y: -30), CGPoint(x: -18, y: -32), CGPoint(x: -32, y: -38),
            CGPoint(x: -34, y: -50), CGPoint(x: -22, y: -60)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.8, rgb: 0xDFD1BC, alpha: 0.30, points: [
            CGPoint(x: -25, y: -47), CGPoint(x: -13, y: -43), CGPoint(x: 0, y: -42), CGPoint(x: 13, y: -43), CGPoint(x: 25, y: -47)
        ]),
        // Very faint silver-tipped outer hip/shoulder whisper shading (matching photo 2)
        CoatMark(head: false, skull: false, clipToBib: false, width: 4.5, rgb: 0xAEB3BA, alpha: 0.22, points: [
            CGPoint(x: -47, y: -34), CGPoint(x: -40, y: -35), CGPoint(x: -34, y: -32)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 4.5, rgb: 0xAEB3BA, alpha: 0.22, points: [
            CGPoint(x: 47, y: -34), CGPoint(x: 40, y: -35), CGPoint(x: 34, y: -32)
        ]),
        // Bright snow-milk full round cheeks, chubby peanut whisker pads & chin!
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xFCFBF9, alpha: 0.96, points: [
            CGPoint(x: 0, y: -8), CGPoint(x: -15, y: -6), CGPoint(x: -32, y: 0), CGPoint(x: -43, y: 10),
            CGPoint(x: -44, y: 20), CGPoint(x: -37, y: 29), CGPoint(x: -24, y: 35), CGPoint(x: -10, y: 38),
            CGPoint(x: 0, y: 39), CGPoint(x: 10, y: 38), CGPoint(x: 24, y: 35), CGPoint(x: 37, y: 29),
            CGPoint(x: 44, y: 20), CGPoint(x: 43, y: 10), CGPoint(x: 32, y: 0), CGPoint(x: 15, y: -6)
        ]),
        // Subtle warm biscuit blush on outer lower cheek edges (photo 1, 2 & 4!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 4.4, rgb: 0xE5D8C3, alpha: 0.34, points: [
            CGPoint(x: -42, y: 12), CGPoint(x: -36, y: 21), CGPoint(x: -26, y: 27)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 4.4, rgb: 0xE5D8C3, alpha: 0.34, points: [
            CGPoint(x: 42, y: 12), CGPoint(x: 36, y: 21), CGPoint(x: 26, y: 27)
        ]),
        // Photo 1, 2, 4, 5 signature: soft velvety silver-taupe smudge right on the nose bridge above the pink nose!
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xB4B0AC, alpha: 0.44, points: [
            CGPoint(x: 0, y: -4.5), CGPoint(x: 5.5, y: -2.0), CGPoint(x: 6.2, y: 4.2),
            CGPoint(x: 3.8, y: 8.2), CGPoint(x: -3.8, y: 8.2), CGPoint(x: -6.2, y: 4.2),
            CGPoint(x: -5.5, y: -2.0)
        ]),
        // Delicate parted silver-tipped forehead wisps (photo 2 & 4: parted center-M wisps, airy and soft!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.3, rgb: 0x8C9096, alpha: 0.36, points: [
            CGPoint(x: -5.5, y: -30), CGPoint(x: -4.8, y: -23), CGPoint(x: -3.5, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.3, rgb: 0x8C9096, alpha: 0.36, points: [
            CGPoint(x: 5.5, y: -30), CGPoint(x: 4.8, y: -23), CGPoint(x: 3.5, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.0, rgb: 0x9599A0, alpha: 0.30, points: [
            CGPoint(x: -13.5, y: -29), CGPoint(x: -12.0, y: -22), CGPoint(x: -9.8, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.0, rgb: 0x9599A0, alpha: 0.30, points: [
            CGPoint(x: 13.5, y: -29), CGPoint(x: 12.0, y: -22), CGPoint(x: 9.8, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 1.8, rgb: 0xA2A6AC, alpha: 0.24, points: [
            CGPoint(x: -22, y: -25), CGPoint(x: -19.5, y: -19), CGPoint(x: -17.5, y: -14)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 1.8, rgb: 0xA2A6AC, alpha: 0.24, points: [
            CGPoint(x: 22, y: -25), CGPoint(x: 19.5, y: -19), CGPoint(x: 17.5, y: -14)
        ]),
        // Faint outer-eye silver-grey cheek contour flicks (photo 2)
        CoatMark(head: true, skull: false, clipToBib: false, width: 1.8, rgb: 0x9CA0A6, alpha: 0.30, points: [
            CGPoint(x: -31, y: 1.0), CGPoint(x: -37, y: 3.2), CGPoint(x: -42, y: 5.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 1.8, rgb: 0x9CA0A6, alpha: 0.30, points: [
            CGPoint(x: 31, y: 1.0), CGPoint(x: 37, y: 3.2), CGPoint(x: 42, y: 5.0)
        ]),
    ]

    static let exoticMimi: [CoatMark] = [
        // Soft warm sandy-ochre front chest highlight wash so bold necklace bands pop cleanly (Photo 1!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xB9966E, alpha: 0.36, points: [
            CGPoint(x: 0, y: -65), CGPoint(x: 18, y: -61), CGPoint(x: 27, y: -49), CGPoint(x: 25.5, y: -28),
            CGPoint(x: 16.5, y: -4), CGPoint(x: 0, y: 12), CGPoint(x: -16.5, y: -4), CGPoint(x: -25.5, y: -28),
            CGPoint(x: -27, y: -49), CGPoint(x: -18, y: -61)
        ]),
        // Double bold dark charcoal necklace bands across Mimi's plush chest (y ~ -58 and y ~ -42, Photo 1!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.5, rgb: 0x211B17, alpha: 0.86, points: [
            CGPoint(x: -26.5, y: -62), CGPoint(x: -17.5, y: -59.2), CGPoint(x: -8.2, y: -57.6),
            CGPoint(x: 0, y: -57.0),
            CGPoint(x: 8.2, y: -57.6), CGPoint(x: 17.5, y: -59.2), CGPoint(x: 26.5, y: -62)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.5, rgb: 0x211B17, alpha: 0.86, points: [
            CGPoint(x: -30.0, y: -46.8), CGPoint(x: -19.2, y: -43.5), CGPoint(x: -9.2, y: -41.6),
            CGPoint(x: 0, y: -41.0),
            CGPoint(x: 9.2, y: -41.6), CGPoint(x: 19.2, y: -43.5), CGPoint(x: 30.0, y: -46.8)
        ]),
        // Broken lower pectoral tabby bars above the front legs (Photo 1!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.0, rgb: 0x211B17, alpha: 0.78, points: [
            CGPoint(x: -23.8, y: -29.5), CGPoint(x: -15.6, y: -27.2), CGPoint(x: -7.5, y: -26.2)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.0, rgb: 0x211B17, alpha: 0.78, points: [
            CGPoint(x: 23.8, y: -29.5), CGPoint(x: 15.6, y: -27.2), CGPoint(x: 7.5, y: -26.2)
        ]),
        // Dark mackerel shoulder & flank tabby bars along left & right chubby torso (Photos 1 & 4!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.7, rgb: 0x211B17, alpha: 0.86, points: [
            CGPoint(x: -44.5, y: -49), CGPoint(x: -37.0, y: -48), CGPoint(x: -29.5, y: -44), CGPoint(x: -23.0, y: -39)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.7, rgb: 0x211B17, alpha: 0.86, points: [
            CGPoint(x: 44.5, y: -49), CGPoint(x: 37.0, y: -48), CGPoint(x: 29.5, y: -44), CGPoint(x: 23.0, y: -39)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.8, rgb: 0x211B17, alpha: 0.86, points: [
            CGPoint(x: -47.2, y: -33), CGPoint(x: -38.8, y: -32.5), CGPoint(x: -30.5, y: -28.5), CGPoint(x: -22.2, y: -23)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.8, rgb: 0x211B17, alpha: 0.86, points: [
            CGPoint(x: 47.2, y: -33), CGPoint(x: 38.8, y: -32.5), CGPoint(x: 30.5, y: -28.5), CGPoint(x: 22.2, y: -23)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.7, rgb: 0x211B17, alpha: 0.84, points: [
            CGPoint(x: -47.2, y: -16), CGPoint(x: -38.8, y: -16.2), CGPoint(x: -29.6, y: -12.8), CGPoint(x: -21.4, y: -7.5)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.7, rgb: 0x211B17, alpha: 0.84, points: [
            CGPoint(x: 47.2, y: -16), CGPoint(x: 38.8, y: -16.2), CGPoint(x: 29.6, y: -12.8), CGPoint(x: 21.4, y: -7.5)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.4, rgb: 0x211B17, alpha: 0.80, points: [
            CGPoint(x: -43.5, y: 0), CGPoint(x: -35.2, y: -0.5), CGPoint(x: -26.8, y: 3)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.4, rgb: 0x211B17, alpha: 0.80, points: [
            CGPoint(x: 43.5, y: 0), CGPoint(x: 35.2, y: -0.5), CGPoint(x: 26.8, y: 3)
        ]),
        // Warm golden-ochre (0xB9966E, alpha 0.45) subtle eye-surround & wide cheek highlight wash (Photos 1 & 4!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xB9966E, alpha: 0.45, points: [
            CGPoint(x: -9, y: -9.5), CGPoint(x: -20, y: -11.5), CGPoint(x: -29.5, y: -6.5), CGPoint(x: -37.5, y: 3.5),
            CGPoint(x: -35.8, y: 13.5), CGPoint(x: -25.0, y: 16.5), CGPoint(x: -14, y: 12.5), CGPoint(x: -8, y: 2.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xB9966E, alpha: 0.45, points: [
            CGPoint(x: 9, y: -9.5), CGPoint(x: 20, y: -11.5), CGPoint(x: 29.5, y: -6.5), CGPoint(x: 37.5, y: 3.5),
            CGPoint(x: 35.8, y: 13.5), CGPoint(x: 25.0, y: 16.5), CGPoint(x: 14, y: 12.5), CGPoint(x: 8, y: 2.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.8, rgb: 0xB9966E, alpha: 0.45, points: [
            CGPoint(x: -23.0, y: 2.8), CGPoint(x: -31.8, y: 5.5), CGPoint(x: -40.2, y: 8.4)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.8, rgb: 0xB9966E, alpha: 0.45, points: [
            CGPoint(x: 23.0, y: 2.8), CGPoint(x: 31.8, y: 5.5), CGPoint(x: 40.2, y: 8.4)
        ]),
        // Forehead bold espresso-black (0x1F1A16, alpha 0.90) Exotic 'M' & 7 dense crisp crown/brow vertical stripes!
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: 0, y: -28.5), CGPoint(x: 0.1, y: -21.0), CGPoint(x: 0, y: -12.5), CGPoint(x: 0, y: -5.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.0, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: -6.2, y: -28.0), CGPoint(x: -5.8, y: -20.5), CGPoint(x: -4.8, y: -11.5),
            CGPoint(x: -9.6, y: -8.6), CGPoint(x: -14.2, y: -11.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.0, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: 6.2, y: -28.0), CGPoint(x: 5.8, y: -20.5), CGPoint(x: 4.8, y: -11.5),
            CGPoint(x: 9.6, y: -8.6), CGPoint(x: 14.2, y: -11.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: -13.2, y: -27.2), CGPoint(x: -12.6, y: -19.5), CGPoint(x: -14.2, y: -11.2), CGPoint(x: -17.6, y: -6.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: 13.2, y: -27.2), CGPoint(x: 12.6, y: -19.5), CGPoint(x: 14.2, y: -11.2), CGPoint(x: 17.6, y: -6.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x1F1A16, alpha: 0.88, points: [
            CGPoint(x: -20.5, y: -25.2), CGPoint(x: -19.8, y: -18.5), CGPoint(x: -21.2, y: -12.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x1F1A16, alpha: 0.88, points: [
            CGPoint(x: 20.5, y: -25.2), CGPoint(x: 19.8, y: -18.5), CGPoint(x: 21.2, y: -12.2)
        ]),
        // Signature double thick dark tabby cheek stripes sweeping horizontally across Mimi's cheeks (x: ±23.2 -> ±42.4, y: -2...12)
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.4, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: -23.2, y: -1.8), CGPoint(x: -30.4, y: 0.4), CGPoint(x: -37.0, y: 2.8), CGPoint(x: -42.4, y: 5.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.1, rgb: 0x1F1A16, alpha: 0.88, points: [
            CGPoint(x: -23.6, y: 6.8), CGPoint(x: -30.8, y: 9.2), CGPoint(x: -37.2, y: 10.9), CGPoint(x: -41.8, y: 11.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.4, rgb: 0x1F1A16, alpha: 0.90, points: [
            CGPoint(x: 23.2, y: -1.8), CGPoint(x: 30.4, y: 0.4), CGPoint(x: 37.0, y: 2.8), CGPoint(x: 42.4, y: 5.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.1, rgb: 0x1F1A16, alpha: 0.88, points: [
            CGPoint(x: 23.6, y: 6.8), CGPoint(x: 30.8, y: 9.2), CGPoint(x: 37.2, y: 10.9), CGPoint(x: 41.8, y: 11.8)
        ]),
    ]

    static let tabbyNaonao: [CoatMark] = [
        // Warm apricot-gold flank fur (0xD89A58, alpha 0.50) bordering Naonao's snow-white chest & belly (Photos 1 & 3!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xD89A58, alpha: 0.50, points: [
            CGPoint(x: -16, y: -58), CGPoint(x: -34, y: -52), CGPoint(x: -44, y: -32), CGPoint(x: -43, y: -6),
            CGPoint(x: -35, y: 18), CGPoint(x: -20, y: 28), CGPoint(x: -12, y: 12), CGPoint(x: -14, y: -24)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xD89A58, alpha: 0.50, points: [
            CGPoint(x: 16, y: -58), CGPoint(x: 34, y: -52), CGPoint(x: 44, y: -32), CGPoint(x: 43, y: -6),
            CGPoint(x: 35, y: 18), CGPoint(x: 20, y: 28), CGPoint(x: 12, y: 12), CGPoint(x: 14, y: -24)
        ]),
        // Creamy snow-white lower belly center flowing continuously down from the chest bib (Photo 1!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xFAF9F5, alpha: 0.94, points: [
            CGPoint(x: 0, y: -28), CGPoint(x: 15, y: -24), CGPoint(x: 17, y: -4), CGPoint(x: 14, y: 18),
            CGPoint(x: 7, y: 31), CGPoint(x: 0, y: 33), CGPoint(x: -7, y: 31), CGPoint(x: -14, y: 18),
            CGPoint(x: -17, y: -4), CGPoint(x: -15, y: -24)
        ]),
        // Big continuous snow-white bib (0xFAF9F5) anchored below chin seam (x: -22...+22, y: -56...-21.5) — NO dark collar!
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xFAF9F5, alpha: 0.98, points: [
            CGPoint(x: 0, y: -56), CGPoint(x: 13, y: -54), CGPoint(x: 20, y: -45), CGPoint(x: 22, y: -33),
            CGPoint(x: 11, y: -23), CGPoint(x: 0, y: -21.5), CGPoint(x: -11, y: -23), CGPoint(x: -22, y: -33),
            CGPoint(x: -20, y: -45), CGPoint(x: -13, y: -54)
        ]),
        // Dark charcoal mackerel stripes (0x1E1A16) along shoulders & flanks outside the big white bib
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.5, rgb: 0x1E1A16, alpha: 0.86, points: [
            CGPoint(x: -45, y: -49), CGPoint(x: -37, y: -48), CGPoint(x: -29, y: -44)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.5, rgb: 0x1E1A16, alpha: 0.86, points: [
            CGPoint(x: 45, y: -49), CGPoint(x: 37, y: -48), CGPoint(x: 29, y: -44)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.6, rgb: 0x1E1A16, alpha: 0.86, points: [
            CGPoint(x: -47, y: -33), CGPoint(x: -38, y: -32.5), CGPoint(x: -29, y: -28.5), CGPoint(x: -24, y: -25)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.6, rgb: 0x1E1A16, alpha: 0.86, points: [
            CGPoint(x: 47, y: -33), CGPoint(x: 38, y: -32.5), CGPoint(x: 29, y: -28.5), CGPoint(x: 24, y: -25)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.5, rgb: 0x1E1A16, alpha: 0.84, points: [
            CGPoint(x: -46, y: -16), CGPoint(x: -37, y: -16), CGPoint(x: -28, y: -12.5), CGPoint(x: -21, y: -8)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.5, rgb: 0x1E1A16, alpha: 0.84, points: [
            CGPoint(x: 46, y: -16), CGPoint(x: 37, y: -16), CGPoint(x: 28, y: -12.5), CGPoint(x: 21, y: -8)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.2, rgb: 0x1E1A16, alpha: 0.80, points: [
            CGPoint(x: -43, y: 0), CGPoint(x: -34, y: -0.5), CGPoint(x: -25, y: 3)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.2, rgb: 0x1E1A16, alpha: 0.80, points: [
            CGPoint(x: 43, y: 0), CGPoint(x: 34, y: -0.5), CGPoint(x: 25, y: 3)
        ]),
        // Symmetrical warm apricot-gold cheek wash on both sides (NO one-sided caramel muzzle blotch!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xD89A58, alpha: 0.38, points: [
            CGPoint(x: -10, y: -7), CGPoint(x: -24, y: -8), CGPoint(x: -36, y: 0),
            CGPoint(x: -35, y: 12), CGPoint(x: -22, y: 15), CGPoint(x: -11, y: 7)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xD89A58, alpha: 0.38, points: [
            CGPoint(x: 10, y: -7), CGPoint(x: 24, y: -8), CGPoint(x: 36, y: 0),
            CGPoint(x: 35, y: 12), CGPoint(x: 22, y: 15), CGPoint(x: 11, y: 7)
        ]),
        // Crisp charcoal 'M' forehead stripes (0x1E1A16)
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.7, rgb: 0x1E1A16, alpha: 0.90, points: [
            CGPoint(x: 0, y: -33), CGPoint(x: 0.1, y: -24), CGPoint(x: 0, y: -14.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x1E1A16, alpha: 0.90, points: [
            CGPoint(x: -9.0, y: -32), CGPoint(x: -8.4, y: -23.5), CGPoint(x: -6.4, y: -13.8), CGPoint(x: -12.6, y: -9.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.8, rgb: 0x1E1A16, alpha: 0.90, points: [
            CGPoint(x: 9.0, y: -32), CGPoint(x: 8.4, y: -23.5), CGPoint(x: 6.4, y: -13.8), CGPoint(x: 12.6, y: -9.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x1E1A16, alpha: 0.88, points: [
            CGPoint(x: -18.5, y: -29), CGPoint(x: -17.0, y: -21), CGPoint(x: -15.2, y: -13.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x1E1A16, alpha: 0.88, points: [
            CGPoint(x: 18.5, y: -29), CGPoint(x: 17.0, y: -21), CGPoint(x: 15.2, y: -13.8)
        ]),
        // Crisp double cheek stripes on both sides (Photo 3 bold horizontal outer-eye eyeliner flick!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.9, rgb: 0x1E1A16, alpha: 0.90, points: [
            CGPoint(x: -27.5, y: -1.2), CGPoint(x: -34.5, y: 1.0), CGPoint(x: -41.0, y: 3.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x1E1A16, alpha: 0.88, points: [
            CGPoint(x: -25.5, y: 8.5), CGPoint(x: -33.0, y: 11.2), CGPoint(x: -39.5, y: 12.8)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.9, rgb: 0x1E1A16, alpha: 0.90, points: [
            CGPoint(x: 27.5, y: -1.2), CGPoint(x: 34.5, y: 1.0), CGPoint(x: 41.0, y: 3.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x1E1A16, alpha: 0.88, points: [
            CGPoint(x: 25.5, y: 8.5), CGPoint(x: 33.0, y: 11.2), CGPoint(x: 39.5, y: 12.8)
        ]),
        // Centered straight white nose-bridge flame (x: 0, y: -11...6) + symmetrical milk-white inverted-V muzzle & full white chin!
        CoatMark(head: true, skull: false, clipToBib: false, width: 1.9, rgb: 0xFAF9F5, alpha: 0.96, points: [
            CGPoint(x: 0, y: -11.0), CGPoint(x: 0, y: -5.0), CGPoint(x: 0, y: 2.0), CGPoint(x: 0, y: 6.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xFAF9F5, alpha: 0.98, points: [
            CGPoint(x: 0, y: -9.8),
            CGPoint(x: -1.8, y: -3.5), CGPoint(x: -3.8, y: 2.8), CGPoint(x: -9.5, y: 8.2),
            CGPoint(x: -16.8, y: 13.0), CGPoint(x: -21.0, y: 18.8), CGPoint(x: -18.5, y: 25.8),
            CGPoint(x: -10.8, y: 30.8), CGPoint(x: 0, y: 32.5), CGPoint(x: 10.8, y: 30.8),
            CGPoint(x: 18.5, y: 25.8), CGPoint(x: 21.0, y: 18.8), CGPoint(x: 16.8, y: 13.0),
            CGPoint(x: 9.5, y: 8.2), CGPoint(x: 3.8, y: 2.8), CGPoint(x: 1.8, y: -3.5)
        ]),
    ]

    static let chinchillaYige: [CoatMark] = [
        // Pure radiant snow-white chest & plush Persian belly (通体雪白, zero tabby stripes)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xFFFFFF, alpha: 0.98, points: [
            CGPoint(x: 0, y: -68), CGPoint(x: 20, y: -64), CGPoint(x: 35, y: -52), CGPoint(x: 42, y: -34),
            CGPoint(x: 42, y: -14), CGPoint(x: 36, y: 6), CGPoint(x: 25, y: 24), CGPoint(x: 12, y: 35),
            CGPoint(x: 0, y: 38), CGPoint(x: -12, y: 35), CGPoint(x: -25, y: 24), CGPoint(x: -36, y: 6),
            CGPoint(x: -42, y: -14), CGPoint(x: -42, y: -34), CGPoint(x: -35, y: -52), CGPoint(x: -20, y: -64)
        ]),
        // Whisper-soft porcelain-pearl nasal-bridge / inner-eye-socket volume shading (#DCE3EC)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xDCE3EC, alpha: 0.30, points: [
            CGPoint(x: 0, y: -5.5), CGPoint(x: 4.8, y: -2.8), CGPoint(x: 5.5, y: 2.5),
            CGPoint(x: 3.6, y: 7.5), CGPoint(x: -3.6, y: 7.5), CGPoint(x: -5.5, y: 2.5),
            CGPoint(x: -4.8, y: -2.8)
        ]),
        // Pure snow-white peanut muzzle pads (#FFFFFF)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xFFFFFF, alpha: 0.98, points: [
            CGPoint(x: -2, y: 6.5), CGPoint(x: -12, y: 7.0), CGPoint(x: -19, y: 12.5),
            CGPoint(x: -16, y: 19.5), CGPoint(x: -6, y: 20.5), CGPoint(x: -1, y: 15.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xFFFFFF, alpha: 0.98, points: [
            CGPoint(x: 2, y: 6.5), CGPoint(x: 12, y: 7.0), CGPoint(x: 19, y: 12.5),
            CGPoint(x: 16, y: 19.5), CGPoint(x: 6, y: 20.5), CGPoint(x: 1, y: 15.0)
        ]),
    ]

    static let munchkinDobby: [CoatMark] = [
        // Snow-white chest bib & belly (#F9F8F5) strictly anchored at neck/collar seam y = -63
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xF9F8F5, alpha: 0.98, points: [
            CGPoint(x: 0, y: -63), CGPoint(x: 15, y: -60), CGPoint(x: 25, y: -49), CGPoint(x: 30, y: -32),
            CGPoint(x: 29, y: -10), CGPoint(x: 24, y: 14), CGPoint(x: 14, y: 31), CGPoint(x: 0, y: 36),
            CGPoint(x: -14, y: 31), CGPoint(x: -24, y: 14), CGPoint(x: -29, y: -10), CGPoint(x: -30, y: -32),
            CGPoint(x: -25, y: -49), CGPoint(x: -15, y: -60)
        ]),
        // Pale frosted silver-cream upper shoulder coat transition (#CCC5B9)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xCCC5B9, alpha: 0.28, points: [
            CGPoint(x: -54, y: -48), CGPoint(x: -32, y: -50), CGPoint(x: -28, y: -26), CGPoint(x: -52, y: -18)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xCCC5B9, alpha: 0.28, points: [
            CGPoint(x: 54, y: -48), CGPoint(x: 32, y: -50), CGPoint(x: 28, y: -26), CGPoint(x: 52, y: -18)
        ]),
        // Soft frosted silver-taupe flank bars (#847D74 / #7E766D)
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.4, rgb: 0x847D74, alpha: 0.56, points: [
            CGPoint(x: -52, y: -44), CGPoint(x: -43, y: -45), CGPoint(x: -35, y: -41)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.2, rgb: 0x7E766D, alpha: 0.58, points: [
            CGPoint(x: -53, y: -26), CGPoint(x: -44, y: -27), CGPoint(x: -36, y: -23)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 2.8, rgb: 0x847D74, alpha: 0.50, points: [
            CGPoint(x: -49, y: -10), CGPoint(x: -41, y: -11), CGPoint(x: -34, y: -8)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.4, rgb: 0x847D74, alpha: 0.56, points: [
            CGPoint(x: 52, y: -44), CGPoint(x: 43, y: -45), CGPoint(x: 35, y: -41)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 3.2, rgb: 0x7E766D, alpha: 0.58, points: [
            CGPoint(x: 53, y: -26), CGPoint(x: 44, y: -27), CGPoint(x: 36, y: -23)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 2.8, rgb: 0x847D74, alpha: 0.50, points: [
            CGPoint(x: 49, y: -10), CGPoint(x: 41, y: -11), CGPoint(x: 34, y: -8)
        ]),
        // Pale frosted silver-cream upper crown & cheek base wash (#D2CBC0)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xD2CBC0, alpha: 0.24, points: [
            CGPoint(x: 0, y: -35), CGPoint(x: 24, y: -31), CGPoint(x: 39, y: -15), CGPoint(x: 41, y: 6),
            CGPoint(x: 26, y: 12), CGPoint(x: 0, y: 9), CGPoint(x: -26, y: 12), CGPoint(x: -41, y: 6),
            CGPoint(x: -39, y: -15), CGPoint(x: -24, y: -31)
        ]),
        // Bright ivory spectacle highlights framing both eyes (#F7F5F0)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF7F5F0, alpha: 0.88, points: [
            CGPoint(x: -17.5, y: -12.0), CGPoint(x: -9.5, y: -9.8), CGPoint(x: -7.5, y: -1.5),
            CGPoint(x: -11.5, y: 5.6), CGPoint(x: -21.5, y: 5.8), CGPoint(x: -27.2, y: -1.0),
            CGPoint(x: -25.2, y: -9.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF7F5F0, alpha: 0.88, points: [
            CGPoint(x: 17.5, y: -12.0), CGPoint(x: 9.5, y: -9.8), CGPoint(x: 7.5, y: -1.5),
            CGPoint(x: 11.5, y: 5.6), CGPoint(x: 21.5, y: 5.8), CGPoint(x: 27.2, y: -1.0),
            CGPoint(x: 25.2, y: -9.2)
        ]),
        // Soft creamy nose bridge (#DDD0BE)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xDDD0BE, alpha: 0.48, points: [
            CGPoint(x: 0, y: -10.5), CGPoint(x: 5.2, y: -5.0), CGPoint(x: 5.8, y: 3.5),
            CGPoint(x: 3.6, y: 8.6), CGPoint(x: -3.6, y: 8.6), CGPoint(x: -5.8, y: 3.5),
            CGPoint(x: -5.2, y: -5.0)
        ]),
        // Soft mushroom silver-taupe 5-stroke forehead 'M' (#7A736B)
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x7A736B, alpha: 0.68, points: [
            CGPoint(x: 0, y: -33), CGPoint(x: 0, y: -23.5), CGPoint(x: 0, y: -14.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x7A736B, alpha: 0.68, points: [
            CGPoint(x: -8.8, y: -32), CGPoint(x: -8.0, y: -23.0), CGPoint(x: -6.2, y: -14.0), CGPoint(x: -11.5, y: -10.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.5, rgb: 0x7A736B, alpha: 0.68, points: [
            CGPoint(x: 8.8, y: -32), CGPoint(x: 8.0, y: -23.0), CGPoint(x: 6.2, y: -14.0), CGPoint(x: 11.5, y: -10.2)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.3, rgb: 0x7A736B, alpha: 0.62, points: [
            CGPoint(x: -18.2, y: -29), CGPoint(x: -16.8, y: -21.0), CGPoint(x: -14.8, y: -13.6)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.3, rgb: 0x7A736B, alpha: 0.62, points: [
            CGPoint(x: 18.2, y: -29), CGPoint(x: 16.8, y: -21.0), CGPoint(x: 14.8, y: -13.6)
        ]),
        // Soft frosted cheek tabby flicks (#857E75)
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.4, rgb: 0x857E75, alpha: 0.58, points: [
            CGPoint(x: -27.5, y: 0.5), CGPoint(x: -34.5, y: 2.8), CGPoint(x: -41.0, y: 4.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.1, rgb: 0x857E75, alpha: 0.52, points: [
            CGPoint(x: -26.0, y: 9.2), CGPoint(x: -33.0, y: 11.5), CGPoint(x: -39.5, y: 13.0)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.4, rgb: 0x857E75, alpha: 0.58, points: [
            CGPoint(x: 27.5, y: 0.5), CGPoint(x: 34.5, y: 2.8), CGPoint(x: 41.0, y: 4.5)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 2.1, rgb: 0x857E75, alpha: 0.52, points: [
            CGPoint(x: 26.0, y: 9.2), CGPoint(x: 33.0, y: 11.5), CGPoint(x: 39.5, y: 13.0)
        ]),
        // Bright snow-white muzzle pads & chin (#F9F8F5)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF9F8F5, alpha: 0.98, points: [
            CGPoint(x: 0, y: 7.2), CGPoint(x: -11.5, y: 9.2), CGPoint(x: -20.5, y: 15.2),
            CGPoint(x: -22.0, y: 23.0), CGPoint(x: -15.0, y: 31.0), CGPoint(x: 0, y: 34.5),
            CGPoint(x: 15.0, y: 31.0), CGPoint(x: 22.0, y: 23.0), CGPoint(x: 20.5, y: 15.2),
            CGPoint(x: 11.5, y: 9.2)
        ]),
    ]

    static let goldenDatou: [CoatMark] = [
        // Plush vanilla-cream chest & round belly (#F6EFE2 -> #FBF8F1) trimmed cleanly below jowls
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xF6EFE2, alpha: 0.96, points: [
            CGPoint(x: 0, y: -63), CGPoint(x: 20, y: -60), CGPoint(x: 36, y: -48), CGPoint(x: 46, y: -34),
            CGPoint(x: 46, y: -14), CGPoint(x: 40, y: 8), CGPoint(x: 28, y: 26), CGPoint(x: 13, y: 36),
            CGPoint(x: 0, y: 39), CGPoint(x: -13, y: 36), CGPoint(x: -28, y: 26), CGPoint(x: -40, y: 8),
            CGPoint(x: -46, y: -14), CGPoint(x: -46, y: -34), CGPoint(x: -36, y: -48), CGPoint(x: -20, y: -60)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xFBF8F1, alpha: 0.94, points: [
            CGPoint(x: 0, y: -60), CGPoint(x: 16, y: -56), CGPoint(x: 28, y: -42), CGPoint(x: 32, y: -18),
            CGPoint(x: 26, y: 8), CGPoint(x: 14, y: 26), CGPoint(x: 0, y: 31), CGPoint(x: -14, y: 26),
            CGPoint(x: -26, y: 8), CGPoint(x: -32, y: -18), CGPoint(x: -28, y: -42), CGPoint(x: -16, y: -56)
        ]),
        // Warm toasted apricot-honey chest collar halo (#E7BF8E)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xE7BF8E, alpha: 0.36, points: [
            CGPoint(x: 0, y: -61), CGPoint(x: 26, y: -57), CGPoint(x: 38, y: -46), CGPoint(x: 34, y: -36),
            CGPoint(x: 0, y: -32), CGPoint(x: -34, y: -36), CGPoint(x: -38, y: -46), CGPoint(x: -26, y: -57)
        ]),
        // Soft diffused golden-tipped outer flank shading (#8D7050, NO harsh tabby stripes!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 6.2, rgb: 0x8D7050, alpha: 0.24, points: [
            CGPoint(x: -57, y: -36), CGPoint(x: -49, y: -37), CGPoint(x: -42, y: -34)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 5.8, rgb: 0x8D7050, alpha: 0.20, points: [
            CGPoint(x: -58, y: -14), CGPoint(x: -50, y: -15), CGPoint(x: -43, y: -12)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 6.2, rgb: 0x8D7050, alpha: 0.24, points: [
            CGPoint(x: 57, y: -36), CGPoint(x: 49, y: -37), CGPoint(x: 42, y: -34)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 5.8, rgb: 0x8D7050, alpha: 0.20, points: [
            CGPoint(x: 58, y: -14), CGPoint(x: 50, y: -15), CGPoint(x: 43, y: -12)
        ]),
        // Warm toasted apricot-honey upper face, crown & chubby jowls (#DFB07A -> #E7BF8E)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xDFB07A, alpha: 0.58, points: [
            CGPoint(x: 0, y: -36), CGPoint(x: 24, y: -33), CGPoint(x: 42, y: -17), CGPoint(x: 46, y: 4),
            CGPoint(x: 34, y: 12), CGPoint(x: 16, y: 6), CGPoint(x: 0, y: 4), CGPoint(x: -16, y: 6),
            CGPoint(x: -34, y: 12), CGPoint(x: -46, y: 4), CGPoint(x: -42, y: -17), CGPoint(x: -24, y: -33)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xE7BF8E, alpha: 0.48, points: [
            CGPoint(x: 0, y: -26), CGPoint(x: 18, y: -23), CGPoint(x: 32, y: -10), CGPoint(x: 30, y: 6),
            CGPoint(x: 0, y: 8), CGPoint(x: -30, y: 6), CGPoint(x: -32, y: -10), CGPoint(x: -18, y: -23)
        ]),
        // Soft golden-tipped dark crown veil (#8D7050 / #6B553E — diffused British Golden tipping, no tabby stripes)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x8D7050, alpha: 0.26, points: [
            CGPoint(x: 0, y: -36), CGPoint(x: 20, y: -33), CGPoint(x: 31, y: -24), CGPoint(x: 22, y: -18),
            CGPoint(x: 0, y: -16), CGPoint(x: -22, y: -18), CGPoint(x: -31, y: -24), CGPoint(x: -20, y: -33)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 4.0, rgb: 0x6B553E, alpha: 0.22, points: [
            CGPoint(x: 0, y: -31), CGPoint(x: 0, y: -23), CGPoint(x: 0, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.2, rgb: 0x8D7050, alpha: 0.20, points: [
            CGPoint(x: -12, y: -29), CGPoint(x: -10, y: -21), CGPoint(x: -8, y: -15)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 3.2, rgb: 0x8D7050, alpha: 0.20, points: [
            CGPoint(x: 12, y: -29), CGPoint(x: 10, y: -21), CGPoint(x: 8, y: -15)
        ]),
        // Vanilla-cream lower cheeks, peanut whisker pads & plush double chin (#F6EFE2 -> #FBF8F1)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF6EFE2, alpha: 0.96, points: [
            CGPoint(x: 0, y: 2), CGPoint(x: -13, y: 4), CGPoint(x: -29, y: 9), CGPoint(x: -44, y: 15),
            CGPoint(x: -46, y: 23), CGPoint(x: -38, y: 32), CGPoint(x: -24, y: 38), CGPoint(x: -10, y: 40),
            CGPoint(x: 0, y: 41), CGPoint(x: 10, y: 40), CGPoint(x: 24, y: 38), CGPoint(x: 38, y: 32),
            CGPoint(x: 46, y: 23), CGPoint(x: 44, y: 15), CGPoint(x: 29, y: 9), CGPoint(x: 13, y: 4)
        ]),
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xFBF8F1, alpha: 0.94, points: [
            CGPoint(x: 0, y: 10), CGPoint(x: -15, y: 12), CGPoint(x: -26, y: 20), CGPoint(x: -20, y: 31),
            CGPoint(x: 0, y: 37), CGPoint(x: 20, y: 31), CGPoint(x: 26, y: 20), CGPoint(x: 15, y: 12)
        ]),
    ]

    static let ragdollTagore: [CoatMark] = [
        // Soft diffused warm walnut-seal lower-flank depth (#4A3528, alpha 0.30) — ZERO harsh shoulder horizontal step!
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0x4A3528, alpha: 0.30, points: [
            CGPoint(x: -56, y: -32), CGPoint(x: -36, y: -34), CGPoint(x: -28, y: -14),
            CGPoint(x: -32, y: 16), CGPoint(x: -46, y: 20), CGPoint(x: -56, y: 12)
        ]),
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0x4A3528, alpha: 0.30, points: [
            CGPoint(x: 56, y: -32), CGPoint(x: 36, y: -34), CGPoint(x: 28, y: -14),
            CGPoint(x: 32, y: 16), CGPoint(x: 46, y: 20), CGPoint(x: 56, y: 12)
        ]),
        // Warm milky-ivory Ragdoll chest & belly plume (#F5EFE6) tapering narrowly toward throat (|x| <= 27, well inside shoulders!)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xF5EFE6, alpha: 0.96, points: [
            CGPoint(x: 0, y: -60), CGPoint(x: 15, y: -57), CGPoint(x: 24, y: -44),
            CGPoint(x: 27, y: -26), CGPoint(x: 26, y: -6), CGPoint(x: 21, y: 14),
            CGPoint(x: 12, y: 28), CGPoint(x: 0, y: 34),
            CGPoint(x: -12, y: 28), CGPoint(x: -21, y: 14), CGPoint(x: -26, y: -6),
            CGPoint(x: -27, y: -26), CGPoint(x: -24, y: -44), CGPoint(x: -15, y: -57)
        ]),
    ]

    static let blueWhiteGougou: [CoatMark] = [
        // Torso viewer-left (x < 0): high left collar (y = -76..-26) stays snow-white;
        // rich British charcoal-slate hip/flank patch (#424750) sits strictly on lower left flank (x: -24..-47, y: -26..+11)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0x424750, alpha: 0.98, points: [
            CGPoint(x: -56, y: -25), CGPoint(x: -42, y: -26), CGPoint(x: -32, y: -23.5),
            CGPoint(x: -25.5, y: -17), CGPoint(x: -24, y: -8), CGPoint(x: -25.5, y: 2),
            CGPoint(x: -29, y: 10), CGPoint(x: -36, y: 15), CGPoint(x: -56, y: 15)
        ]),
        // Deeper British charcoal-slate outer rim accent along lower viewer-left flank (#323740, x: -36..-47, y: -16..+11)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0x323740, alpha: 0.78, points: [
            CGPoint(x: -56, y: -16), CGPoint(x: -44, y: -16), CGPoint(x: -38, y: -11),
            CGPoint(x: -36, y: -2), CGPoint(x: -37.5, y: 7), CGPoint(x: -42, y: 15),
            CGPoint(x: -56, y: 15)
        ]),
        // Torso viewer-right (x > 0): continuous British charcoal-slate dorsal/shoulder cape (#424750)
        // from high right shoulder (y = -66) down outer ribcage/hip with two soft inward lobes (x ≈ +18 at y = -32 & -10)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0x424750, alpha: 0.98, points: [
            CGPoint(x: 56, y: -68), CGPoint(x: 36, y: -66), CGPoint(x: 27, y: -60),
            CGPoint(x: 23.5, y: -50), CGPoint(x: 22.5, y: -42), CGPoint(x: 19.2, y: -36),
            CGPoint(x: 18.0, y: -32), CGPoint(x: 19.5, y: -27), CGPoint(x: 23.0, y: -21),
            CGPoint(x: 19.5, y: -15), CGPoint(x: 18.2, y: -10), CGPoint(x: 19.8, y: -4),
            CGPoint(x: 23.5, y: 3), CGPoint(x: 27.5, y: 11), CGPoint(x: 34, y: 15),
            CGPoint(x: 56, y: 15)
        ]),
        // Deeper British charcoal-slate outer lower flank depth on viewer-right (#323740, x: +35..+47, y: -20..+11)
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0x323740, alpha: 0.78, points: [
            CGPoint(x: 56, y: -20), CGPoint(x: 44, y: -20), CGPoint(x: 37.5, y: -14),
            CGPoint(x: 35.2, y: -5), CGPoint(x: 36.5, y: 5), CGPoint(x: 41, y: 15),
            CGPoint(x: 56, y: 15)
        ]),
        // Solid British charcoal-slate 3D head & cheek hood (#424750, extends to ±68 / -68 so silhouette clip never shows seams)
        // Continues diagonal `开脸八字` slope smoothly outward so downward gaze never shows a flat cheek cutoff
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x424750, alpha: 0.98, points: [
            CGPoint(x: -68, y: -68), CGPoint(x: 0, y: -68), CGPoint(x: 68, y: -68),
            CGPoint(x: 68, y: -20), CGPoint(x: 68, y: 29.0), CGPoint(x: 48.0, y: 23.6),
            CGPoint(x: 32.0, y: 18.8), CGPoint(x: 16.2, y: 22.0), CGPoint(x: 0, y: 26.0),
            CGPoint(x: -17.8, y: 22.0), CGPoint(x: -33.5, y: 17.6), CGPoint(x: -48.0, y: 22.4),
            CGPoint(x: -68, y: 28.0), CGPoint(x: -68, y: -20)
        ]),
        // Soft plush velvet upper brow sheen (#535964, subtle alpha 0.12 so zero horizontal forehead band on downward gaze)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x535964, alpha: 0.12, points: [
            CGPoint(x: 0, y: -29.0), CGPoint(x: 15.0, y: -27.5), CGPoint(x: 26.5, y: -22.5),
            CGPoint(x: 28.5, y: -16.8), CGPoint(x: 19.0, y: -14.2), CGPoint(x: 0, y: -13.5),
            CGPoint(x: -19.0, y: -14.2), CGPoint(x: -28.5, y: -16.8), CGPoint(x: -26.5, y: -22.5),
            CGPoint(x: -15.0, y: -27.5)
        ]),
        // Exact Asymmetrical Inverted-V White Blaze (开脸八字, #F8F8F6) drawn on top of slate-blue hood
        // Diagonal slope continues smoothly out to ±68 so downward gaze has zero flat outer-cheek seam
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0xF8F8F6, alpha: 0.99, points: [
            CGPoint(x: -0.4, y: -10.2),
            CGPoint(x: -3.5, y: -2.0), CGPoint(x: -6.2, y: 4.4), CGPoint(x: -17.8, y: 11.6),
            CGPoint(x: -33.5, y: 17.2), CGPoint(x: -48.0, y: 22.0), CGPoint(x: -68.0, y: 27.5),
            CGPoint(x: -54.0, y: 35.0), CGPoint(x: -24.0, y: 38.0), CGPoint(x: 0.0, y: 40.0),
            CGPoint(x: 24.0, y: 38.0), CGPoint(x: 54.0, y: 35.0), CGPoint(x: 68.0, y: 28.5),
            CGPoint(x: 48.0, y: 23.2), CGPoint(x: 32.0, y: 18.4), CGPoint(x: 16.2, y: 12.4),
            CGPoint(x: 5.2, y: 4.8), CGPoint(x: 2.9, y: -2.0)
        ]),
    ]

    static let devonRex: [CoatMark] = [
        // Subtle rosy-pink kitten skin throat glow (#EBCACA, x: -14..+14, y: -58..-40); ZERO dark torso patches
        CoatMark(head: false, skull: false, clipToBib: false, width: 0, rgb: 0xEBCACA, alpha: 0.32, points: [
            CGPoint(x: 0, y: -58), CGPoint(x: 7, y: -56.8), CGPoint(x: 12.1, y: -53.5),
            CGPoint(x: 14, y: -49), CGPoint(x: 12.1, y: -44.5), CGPoint(x: 7, y: -41.2),
            CGPoint(x: 0, y: -40), CGPoint(x: -7, y: -41.2), CGPoint(x: -12.1, y: -44.5),
            CGPoint(x: -14, y: -49), CGPoint(x: -12.1, y: -53.5), CGPoint(x: -7, y: -56.8)
        ]),
        // Unified single-piece viewer-left chocolate-espresso crown bean (#4E3624):
        // Extends up to y = -68 so silhouette clip forms a seamless crown dome at ALL headPitch/headYaw angles (ZERO skull/face split!)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x4E3624, alpha: 0.96, points: [
            CGPoint(x: -3.4, y: -68.0), CGPoint(x: -22.8, y: -68.0),
            CGPoint(x: -23.5, y: -22.2), CGPoint(x: -22.4, y: -17.4),
            CGPoint(x: -17.8, y: -15.0), CGPoint(x: -11.5, y: -14.5),
            CGPoint(x: -6.2, y: -15.8), CGPoint(x: -3.6, y: -19.8),
            CGPoint(x: -3.2, y: -28.0)
        ]),
        // Unified single-piece viewer-right "monocle" patch (#4E3624):
        // Extends up to y = -68 and out to x = +68 so crown parting (x = +2.6) and right cheek wrap stay 100% unbroken at ALL angles!
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x4E3624, alpha: 0.97, points: [
            CGPoint(x: 2.6, y: -68.0), CGPoint(x: 68.0, y: -68.0),
            CGPoint(x: 68.0, y: 2.5), CGPoint(x: 48.0, y: 7.2),
            CGPoint(x: 38.5, y: 9.6), CGPoint(x: 31.0, y: 11.4),
            CGPoint(x: 24.0, y: 11.4), CGPoint(x: 19.5, y: 8.2),
            CGPoint(x: 19.5, y: 4.0), CGPoint(x: 14.2, y: 2.2),
            CGPoint(x: 10.2, y: -2.0), CGPoint(x: 10.4, y: -7.8),
            CGPoint(x: 8.2, y: -13.5), CGPoint(x: 4.4, y: -19.2),
            CGPoint(x: 2.6, y: -26.4)
        ]),
        // Deeper periocular core around viewer-right eye (#3B2618, x: +13..+33, y: -9.5..+6.5)
        CoatMark(head: true, skull: false, clipToBib: false, width: 0, rgb: 0x3B2618, alpha: 0.85, points: [
            CGPoint(x: 13.0, y: -2.0), CGPoint(x: 15.5, y: -7.5), CGPoint(x: 22.5, y: -9.5),
            CGPoint(x: 29.8, y: -7.2), CGPoint(x: 33.0, y: -1.5), CGPoint(x: 31.8, y: 3.8),
            CGPoint(x: 26.8, y: 6.5), CGPoint(x: 20.2, y: 5.6), CGPoint(x: 16.5, y: 2.6)
        ]),
    ]

    static func marks(for coat: CatCoatTheme) -> [CoatMark] {
        switch coat {
        case .silverWuhua: return silverWuhua
        case .silverShaded: return silverShaded
        case .tabbyMittens: return tabbyMittens
        case .tabbyNaonao: return tabbyNaonao
        case .exoticMimi: return exoticMimi
        case .shorthair: return shorthair
        case .orangeWhite: return orangeWhite
        case .chinchillaYige: return chinchillaYige
        case .munchkinDobby: return munchkinDobby
        case .goldenDatou: return goldenDatou
        case .ragdollTagore: return ragdollTagore
        case .blueWhiteGougou: return blueWhiteGougou
        case .devonRex: return devonRex
        default: return []
        }
    }
}

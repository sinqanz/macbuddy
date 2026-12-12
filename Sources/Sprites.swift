import AppKit

/// What a buddy is doing in a single frame.
enum Pose: Hashable {
    case idle
    case blink
    case walk(Int)
    case sleep(Int)
}

/// One of the buddies: its name and its 16 × 16 pixel art.
struct BuddyKind: Identifiable, Hashable {
    let id: String
    let name: String
    let tagline: String
    fileprivate let art: Art

    static func == (a: BuddyKind, b: BuddyKind) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    /// Spinny rolls instead of walking, so it has more frames and doesn't hop.
    var rolls: Bool { if case .ball = art { return true } else { return false } }
    var walkFrames: Int { rolls ? 3 : 2 }
}

fileprivate enum Art {
    /// 14 rows of 16 characters for the body; the feet are added below.
    /// `eye` marks the eye pixels, `lid` is the colour the upper eye row turns into when the eyes close.
    case grid(body: [String], palette: [Character: UInt32], eye: Character, lid: Character, feet: UInt32)
    /// The rainbow beach ball, drawn from code so it can roll.
    case ball
}

// MARK: - The cast

extension BuddyKind {
    static let all: [BuddyKind] = [classic, floppy, command, spinny, clicky, pomme, notchy]

    static func named(_ id: String) -> BuddyKind? { all.first { $0.id == id } }

    static let classic = BuddyKind(
        id: "classic", name: "Classic", tagline: "A tiny retro computer with a big heart.",
        art: .grid(body: [
            "..KKKKKKKKKKKK..",
            ".KCCCCCCCCCCCCK.",
            ".KCKKKKKKKKKKCK.",
            ".KCKBBBBBBBBKCK.",
            ".KCKBeBBBBeBKCK.",
            ".KCKBeBBBBeBKCK.",
            ".KCKpBBBBBBpKCK.",
            ".KCKBBkBBkBBKCK.",
            ".KCKBBBkkBBBKCK.",
            ".KCKKKKKKKKKKCK.",
            ".KCCCCCCCCCCCCK.",
            ".KCCCCCCCkkkkCK.",
            ".KSSSSSSSSSSSSK.",
            "..KKKKKKKKKKKK..",
        ], palette: ["K": 0x2B2B30, "C": 0xEDE3CC, "S": 0xCFC2A3, "B": 0xA9D3E6, "e": 0x1E2A33,
                     "p": 0xF29C9C, "k": 0x4A4A50],
        eye: "e", lid: "B", feet: 0x2B2B30))

    static let floppy = BuddyKind(
        id: "floppy", name: "Floppy", tagline: "Holds 1.44 MB of good vibes.",
        art: .grid(body: [
            ".KKKKKKKKKKKKKK.",
            ".KDDMMMMMMMDDDK.",
            ".KDDMMKKMMMDDDK.",
            ".KDDMMKKMMMDDDK.",
            ".KDDMMMMMMMDDDK.",
            ".KDDDDDDDDDDDDK.",
            ".KDWWWWWWWWWWDK.",
            ".KDWWeWWWWeWWDK.",
            ".KDWWeWWWWeWWDK.",
            ".KDWpWWkkWWpWDK.",
            ".KDWWWWWWWWWWDK.",
            ".KDDDDDDDDDDDdK.",
            ".KdDDDDDDDDDDdK.",
            ".KKKKKKKKKKKKKK.",
        ], palette: ["K": 0x1F2A44, "D": 0x3D74E0, "d": 0x2C59B3, "M": 0xCBD0D8, "W": 0xF5F5F7,
                     "e": 0x1F2A44, "p": 0xF7A1B5, "k": 0x1F2A44],
        eye: "e", lid: "W", feet: 0x1F2A44))

    static let command = BuddyKind(
        id: "command", name: "Command", tagline: "Knows every shortcut by heart.",
        art: .grid(body: [
            "..KKK......KKK..",
            ".KGGGK....KGGGK.",
            ".KG.GK....KG.GK.",
            ".KGGGKKKKKKGGGK.",
            "..KKKGGGGGGKKK..",
            "....KGGGGGGK....",
            "....KGeGGeGK....",
            "....KGeGGeGK....",
            "....KGGkkGGK....",
            "..KKKGGGGGGKKK..",
            ".KGGGKKKKKKGGGK.",
            ".KG.GK....KG.GK.",
            ".KGGGK....KGGGK.",
            "..KKK......KKK..",
        ], palette: ["K": 0x3A3A40, "G": 0xE3E5EA, "e": 0x1C1C1E, "k": 0x6E6E73],
        eye: "e", lid: "G", feet: 0x3A3A40))

    static let spinny = BuddyKind(
        id: "spinny", name: "Spinny", tagline: "Please wait… it’s rolling your way.",
        art: .ball)

    static let clicky = BuddyKind(
        id: "clicky", name: "Clicky", tagline: "One button is all it ever needed.",
        art: .grid(body: [
            "................",
            "................",
            "................",
            "................",
            "................",
            "......KKKKKK....",
            "....KKWWWWWWKK..",
            "...KWWWWWWWWWWK.",
            "..KWWWWWWWWeWWWK",
            "..KWWWWWWWWeWWWK",
            "KKKWWWWWWWWWWpWK",
            "K.KSSSSSSSSSSSSK",
            "K..KSSSSSSSSSSK.",
            "KK..KKKKKKKKKK..",
        ], palette: ["K": 0x3A3A40, "W": 0xF7F7F9, "S": 0xD4D4DB, "e": 0x1C1C1E, "p": 0xF7A1B5],
        eye: "e", lid: "W", feet: 0x3A3A40))

    static let pomme = BuddyKind(
        id: "pomme", name: "Pomme", tagline: "An apple a day keeps the bugs away.",
        art: .grid(body: [
            ".........TLLL...",
            "........TLLL....",
            "...KKKKKTKKKK...",
            "..KRRhRRRRRRRK..",
            ".KRRhhRRRRRRRRK.",
            ".KRhRRRRRRRRRRK.",
            ".KRRRReRRRReRRK.",
            ".KRRRReRRRReRRK.",
            ".KRRRpRRkkRRpRK.",
            ".KRRRRRRRRRRRrK.",
            ".KrRRRRRRRRRRrK.",
            "..KrRRRRRRRRrK..",
            "...KrrrrrrrrK...",
            "....KKKKKKKK....",
        ], palette: ["K": 0x5A1A1E, "R": 0xE5484D, "r": 0xB8323A, "h": 0xFF9A9E, "L": 0x4CB050,
                     "T": 0x6B4A2E, "e": 0x2A0E10, "p": 0xFFB3B8, "k": 0x2A0E10],
        eye: "e", lid: "R", feet: 0x5A1A1E))

    static let notchy = BuddyKind(
        id: "notchy", name: "Notchy", tagline: "Escaped from the top of your screen.",
        art: .grid(body: [
            "................",
            "................",
            "................",
            "................",
            "................",
            "gggggggggggggggg",
            "gNNNNNNNNNNNNNNg",
            ".gNNNNNNNNNNNNg.",
            "..gNNNNNNNNNNg..",
            "..gNNwwNNwwNNg..",
            "..gNNwwNNwwNNg..",
            "..gNNNNNNNNNNg..",
            "...gNNNNNNNNg...",
            "....gggggggg....",
        ], palette: ["g": 0x48484E, "N": 0x0B0B0D, "w": 0xF5F5F7],
        eye: "w", lid: "N", feet: 0x48484E))
}

// MARK: - Drawing

/// 16 × 16 pixels, row by row from the top, as 0xAARRGGBB (0 = transparent).
typealias Pixels = [UInt32]

private let feet: [String: [String]] = [
    "idle": ["....FF....FF....", "....FFF...FFF..."],
    "walk0": ["...FF......FF...", "...FFF.....FFF.."],
    "walk1": [".....FF..FF.....", ".....FFF.FFF...."],
]

extension BuddyKind {
    func pixels(_ pose: Pose) -> Pixels {
        switch art {
        case let .grid(body, palette, eye, lid, feetColor):
            var rows = body
            let closed: Bool
            var shift = 0
            switch pose {
            case .idle, .walk: closed = false
            case .blink: closed = true
            case let .sleep(i): closed = true; shift = i % 2   // breathing: sink by one pixel
            }
            if closed { rows = Self.closeEyes(rows, eye: eye, lid: lid) }
            if shift > 0 { rows = [String(repeating: ".", count: 16)] + rows.dropLast() }

            let feetRows: [String]
            if case let .walk(i) = pose { feetRows = feet["walk\(i % 2)"]! } else { feetRows = feet["idle"]! }

            var out = Pixels(repeating: 0, count: 256)
            for (y, row) in (rows + feetRows).enumerated() where y < 16 {
                for (x, ch) in row.enumerated() where x < 16 {
                    let rgb: UInt32? = ch == "F" ? feetColor : palette[ch]
                    if let rgb { out[y * 16 + x] = 0xFF00_0000 | rgb }
                }
            }
            return out

        case .ball:
            return Self.ball(pose)
        }
    }

    /// Turns the upper row of each eye into the eyelid colour, leaving a closed-eye line.
    private static func closeEyes(_ rows: [String], eye: Character, lid: Character) -> [String] {
        var grid = rows.map { Array($0) }
        for y in 0..<(grid.count - 1) {
            for x in 0..<grid[y].count where grid[y][x] == eye && grid[y + 1][x] == eye {
                grid[y][x] = lid
            }
        }
        return grid.map { String($0) }
    }

    /// The rainbow beach ball, with a face that stays upright while the colours roll.
    private static func ball(_ pose: Pose) -> Pixels {
        let colors: [UInt32] = [0xFF5F57, 0xFF9F0A, 0xFFD60A, 0x30D158, 0x0A84FF, 0xBF5AF2]
        var rotation = 0.0
        if case let .walk(i) = pose { rotation = Double(i % 3) * (.pi / 9) }
        var out = Pixels(repeating: 0, count: 256)
        let cx = 8.0, cy = 8.5, radius = 7.4
        for y in 0..<16 {
            for x in 0..<16 {
                let dx = Double(x) + 0.5 - cx, dy = Double(y) + 0.5 - cy
                let d = (dx * dx + dy * dy).squareRoot()
                guard d <= radius else { continue }
                if d > radius - 1.1 {
                    out[y * 16 + x] = 0xFF2B_2B30
                } else {
                    var a = atan2(dy, dx) - rotation
                    a = a.truncatingRemainder(dividingBy: 2 * .pi)
                    if a < 0 { a += 2 * .pi }
                    out[y * 16 + x] = 0xFF00_0000 | colors[Int(a / (2 * .pi / 6)) % 6]
                }
            }
        }
        func set(_ x: Int, _ y: Int, _ c: UInt32) { out[y * 16 + x] = 0xFF00_0000 | c }
        let closed: Bool
        switch pose {
        case .blink, .sleep: closed = true
        default: closed = false
        }
        for ex in [5, 9] {
            if closed {
                set(ex, 7, 0x1C1C1E); set(ex + 1, 7, 0x1C1C1E)
            } else {
                set(ex, 6, 0xFFFFFF); set(ex, 7, 0xFFFFFF)
                set(ex + 1, 6, 0x1C1C1E); set(ex + 1, 7, 0x1C1C1E)
            }
        }
        set(7, 10, 0x1C1C1E); set(8, 10, 0x1C1C1E)
        return out
    }
}

// MARK: - Images

enum SpriteCache {
    private static var images: [String: CGImage] = [:]

    static func image(_ kind: BuddyKind, _ pose: Pose, facingRight: Bool) -> CGImage {
        let key = "\(kind.id)|\(pose)|\(facingRight)"
        if let cached = images[key] { return cached }
        var px = kind.pixels(pose)
        if !facingRight {
            for y in 0..<16 { px[(y * 16)..<(y * 16 + 16)].reverse() }
        }
        let image = makeImage(px, width: 16, height: 16)
        images[key] = image
        return image
    }

    static func makeImage(_ px: Pixels, width: Int, height: Int) -> CGImage {
        var rgba = [UInt8](repeating: 0, count: width * height * 4)
        for i in 0..<(width * height) {
            let v = px[i]
            rgba[i * 4] = UInt8((v >> 16) & 0xFF)
            rgba[i * 4 + 1] = UInt8((v >> 8) & 0xFF)
            rgba[i * 4 + 2] = UInt8(v & 0xFF)
            rgba[i * 4 + 3] = UInt8((v >> 24) & 0xFF)
        }
        let provider = CGDataProvider(data: Data(rgba) as CFData)!
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }

    /// A tiny pixel graphic from rows of "X" (filled) and "." (empty).
    static func glyph(_ rows: [String], color: UInt32) -> CGImage {
        let w = rows[0].count, h = rows.count
        var px = Pixels(repeating: 0, count: w * h)
        for (y, row) in rows.enumerated() {
            for (x, ch) in row.enumerated() where ch == "X" { px[y * w + x] = 0xFF00_0000 | color }
        }
        return makeImage(px, width: w, height: h)
    }

    static let heart = glyph([
        ".XX.XX.",
        "XXXXXXX",
        "XXXXXXX",
        ".XXXXX.",
        "..XXX..",
        "...X...",
    ], color: 0xFF375F)

    static let zee = glyph([
        "XXXXX",
        "...X.",
        "..X..",
        ".X...",
        "XXXXX",
    ], color: 0xFFFFFF)

    /// The sprite blown up with hard pixel edges, for previews and screenshots.
    private static var previews: [String: NSImage] = [:]

    static func nsImage(_ kind: BuddyKind, _ pose: Pose, scale: Int, facingRight: Bool = true) -> NSImage {
        let key = "\(kind.id)|\(pose)|\(facingRight)|\(scale)"
        if let cached = previews[key] { return cached }
        let source = image(kind, pose, facingRight: facingRight)
        let size = 16 * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                                   samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.interpolationQuality = .none
        ctx.draw(source, in: CGRect(x: 0, y: 0, width: size, height: size))
        NSGraphicsContext.restoreGraphicsState()
        let image = NSImage(size: NSSize(width: size, height: size))
        image.addRepresentation(rep)
        previews[key] = image
        return image
    }
}

// MARK: - Checks

extension BuddyKind {
    /// Problems in the pixel art, for `MacBuddy --check-sprites`.
    static func spriteProblems() -> [String] {
        var problems: [String] = []
        for kind in all {
            guard case let .grid(body, palette, eye, lid, _) = kind.art else { continue }
            if body.count != 14 { problems.append("\(kind.id): \(body.count) body rows instead of 14") }
            for (i, row) in body.enumerated() where row.count != 16 {
                problems.append("\(kind.id): row \(i) is \(row.count) pixels wide")
            }
            let known = Set(palette.keys).union(["."])
            for (i, row) in body.enumerated() {
                for ch in row where !known.contains(ch) { problems.append("\(kind.id): row \(i) uses unknown colour \(ch)") }
            }
            if palette[eye] == nil || palette[lid] == nil { problems.append("\(kind.id): eye or lid colour missing") }
        }
        return problems
    }
}

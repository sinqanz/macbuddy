import AppKit

/// What a buddy is doing in a single frame.
enum Pose: Hashable {
    case idle
    case blink
    case walk(Int)
    case sleep(Int)
    /// Just got a pat.
    case happy
    /// Picked up by the pointer: panicking, arms flailing, legs dangling.
    case lifted(Int)
    /// Floating back down.
    case parachute
    /// Flying back up.
    case jetpack(Int)
}

/// One of the buddies: its name, its 16 × 16 pixel body and its face.
struct BuddyKind: Identifiable, Hashable {
    let id: String
    let name: String
    let tagline: String
    fileprivate let art: Art
    fileprivate let face: Face
    /// The body row the arms come out of.
    fileprivate let armRow: Int

    static func == (a: BuddyKind, b: BuddyKind) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    /// Spinny rolls instead of walking, so it has more frames and doesn't hop.
    var rolls: Bool { if case .ball = art { return true } else { return false } }
    var walkFrames: Int { rolls ? 3 : 2 }
}

fileprivate enum Art {
    /// 14 rows of 16 characters for the body; feet, arms and the face are added by code.
    case grid(body: [String], palette: [Character: UInt32], outline: UInt32)
    /// The rainbow wait wheel, drawn from code so it can roll.
    case ball
}

/// Where the face sits on the body and which colours it uses.
fileprivate struct Face {
    var leftEye: Int
    var rightEye: Int
    var eyeY: Int
    /// Left of the two middle mouth pixels.
    var mouthX: Int
    var mouthY: Int
    var ink: UInt32 = 0x1C1C1E
    var shine: UInt32 = 0xFFFFFF
    var blush: UInt32? = 0xF7A8B8
    /// White behind the eyes, for faces on busy colours.
    var whites: UInt32?
}

// MARK: - The cast

extension BuddyKind {
    static let all: [BuddyKind] = [bondi, pod, buds, watch, homey, book, pocket, classic, spinny]

    static func named(_ id: String) -> BuddyKind? { all.first { $0.id == id } }

    static let bondi = BuddyKind(
        id: "bondi", name: "Bondi", tagline: "Translucent, blue and totally 1998.",
        art: .grid(body: [
            "...OOOOOOOOOO...",
            "..OBBBBBBBBBBO..",
            ".OBWWWWWWWWWWBO.",
            ".OBWSSSSSSSSWBO.",
            ".OBWSSSSSSSSWBO.",
            ".OBWSSSSSSSSWBO.",
            ".OBWSSSSSSSSWBO.",
            ".OBWSSSSSSSSWBO.",
            ".OBWWWWWWWWWWBO.",
            ".OBBBBBBBBBBBBO.",
            ".ObBBBBhhBBBBbO.",
            "..ObbBBBBBBbbO..",
            "...ObbbbbbbbO...",
            "....OOOOOOOO....",
        ], palette: ["O": 0x0B5A75, "B": 0x1BA6C9, "b": 0x13839F, "h": 0x7FD6EC, "W": 0xF2F6F7, "S": 0xCDEFFA],
        outline: 0x0B5A75),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 4, mouthX: 7, mouthY: 6), armRow: 8)

    static let pod = BuddyKind(
        id: "pod", name: "Pod", tagline: "Knows a thousand songs by heart.",
        art: .grid(body: [
            "..PPPPPPPPPPPP..",
            ".PWWWWWWWWWWWWP.",
            ".PWSSSSSSSSSSWP.",
            ".PWSSSSSSSSSSWP.",
            ".PWSSSSSSSSSSWP.",
            ".PWSSSSSSSSSSWP.",
            ".PWWWWWWWWWWWWP.",
            ".PWWWWGGGGWWWWP.",
            ".PWWWGGGGGGWWWP.",
            ".PWWWGGWWGGWWWP.",
            ".PWWWGGWWGGWWWP.",
            ".PWWWGGGGGGWWWP.",
            ".PWWWWGGGGWWWWP.",
            "..PPPPPPPPPPPP..",
        ], palette: ["P": 0x7C7C82, "W": 0xF7F7F9, "S": 0xD3E1EA, "G": 0xC9C9CF],
        outline: 0x7C7C82),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 2, mouthX: 7, mouthY: 4, blush: nil), armRow: 7)

    static let buds = BuddyKind(
        id: "buds", name: "Buds", tagline: "Small case, big ears.",
        art: .grid(body: [
            "................",
            "................",
            "................",
            "...LLLLLLLLLL...",
            "..LWWWWWWWWWWL..",
            ".LWWWWWWWWWWWWL.",
            ".LWWWWWWWWWWWWL.",
            ".LssssssssssssL.",
            ".LWWWWWWWWWWWWL.",
            ".LWWWWWWWWWWWWL.",
            ".LWWWWWWWWWWWWL.",
            ".LWWWWWWWWWWWWL.",
            "..LWWWWWWWWWWL..",
            "...LLLLLLLLLL...",
        ], palette: ["L": 0x9A9AA0, "W": 0xFAFAFB, "s": 0xDADADF],
        outline: 0x9A9AA0),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 8, mouthX: 7, mouthY: 10), armRow: 9)

    static let watch = BuddyKind(
        id: "watch", name: "Watch", tagline: "Counts every step you take.",
        art: .grid(body: [
            ".....rRRRRr.....",
            ".....rRRRRr.....",
            "...aaaaaaaaaa...",
            "..aAAAAAAAAAAa..",
            "..aADDDDDDDDAa..",
            "..aADDDDDDDDAac.",
            "..aADDDDDDDDAac.",
            "..aADDDDDDDDAa..",
            "..aADDDDDDDDAa..",
            "..aAAAAAAAAAAa..",
            "...aaaaaaaaaa...",
            ".....rRRRRr.....",
            ".....rRRRRr.....",
            ".....rrrrrr.....",
        ], palette: ["R": 0xFF6F61, "r": 0xD9534F, "a": 0x7C7C82, "A": 0xD1D1D6, "D": 0x111113, "c": 0x8E8E93],
        outline: 0x7C7C82),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 4, mouthX: 7, mouthY: 6, ink: 0xFFFFFF, shine: 0x111113, blush: 0xFF6F61),
        armRow: 6)

    static let homey = BuddyKind(
        id: "homey", name: "Homey", tagline: "Small speaker, big heart.",
        art: .grid(body: [
            "................",
            "................",
            "................",
            ".....HHHHHH.....",
            "...HHVVUUIIHH...",
            "..HMMMMMMMMMMH..",
            ".HMmMMmMMmMMmMH.",
            ".HMMMMMMMMMMMMH.",
            ".HMMMMMMMMMMMMH.",
            ".HMMMMMMMMMMMMH.",
            ".HMmMMmMMmMMmMH.",
            ".HMMMMMMMMMMMMH.",
            "..HMMMMMMMMMMH..",
            "...HHHHHHHHHH...",
        ], palette: ["H": 0x8E8E93, "M": 0xECECF0, "m": 0xD2D2D8, "V": 0xBF5AF2, "U": 0x64D2FF, "I": 0xFF6482],
        outline: 0x8E8E93),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 7, mouthX: 7, mouthY: 9), armRow: 8)

    static let book = BuddyKind(
        id: "book", name: "Book", tagline: "Thin, light and full of ideas.",
        art: .grid(body: [
            ".OOOOOOOOOOOOOO.",
            ".OKKKKKKKKKKKKO.",
            ".OKVVVKKKKVVVKO.",
            ".OKVVVVVVVVVVKO.",
            ".OKVVVVVVVVVVKO.",
            ".OKVVVVVVVVVVKO.",
            ".OKVVVVVVVVVVKO.",
            ".OKVVVVVVVVVVKO.",
            ".OKVVVVVVVVVVKO.",
            ".OKKKKKKKKKKKKO.",
            ".OOOOOOOOOOOOOO.",
            "OSSSSSSSSSSSSSSO",
            "OSSSSSSttSSSSSSO",
            ".OOOOOOOOOOOOOO.",
        ], palette: ["O": 0x8E8E93, "K": 0x1C1C1E, "V": 0xB4C6FF, "S": 0xE5E5EA, "t": 0xC7C7CC],
        outline: 0x8E8E93),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 4, mouthX: 7, mouthY: 6), armRow: 6)

    static let classic = BuddyKind(
        id: "classic", name: "Classic", tagline: "Saying hello since 1984.",
        art: .grid(body: [
            "..OOOOOOOOOOOO..",
            ".OEEEEEEEEEEEEO.",
            ".OEKKKKKKKKKKEO.",
            ".OEKSSSSSSSSKEO.",
            ".OEKSSSSSSSSKEO.",
            ".OEKSSSSSSSSKEO.",
            ".OEKSSSSSSSSKEO.",
            ".OEKSSSSSSSSKEO.",
            ".OEKKKKKKKKKKEO.",
            ".OEEEEEEEEEEEEO.",
            ".OEEEEEEEFFFFEO.",
            ".OEEEEEEEEEEEEO.",
            ".OddddddddddddO.",
            "..OOOOOOOOOOOO..",
        ], palette: ["O": 0x7A715C, "E": 0xECE4CF, "d": 0xCFC4A6, "K": 0x55534D, "S": 0xEEF1EE, "F": 0x4A463D],
        outline: 0x7A715C),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 4, mouthX: 7, mouthY: 6), armRow: 9)

    static let pocket = BuddyKind(
        id: "pocket", name: "Pocket", tagline: "Has an island at the top. Sound familiar?",
        art: .grid(body: [
            "...OOOOOOOOOO...",
            "..OKKKKKKKKKKO..",
            "..OKVVKKKKVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKVVVVVVVVKO..",
            "..OKKKKKKKKKKO..",
            "...OOOOOOOOOO...",
        ], palette: ["O": 0x8E8E93, "K": 0x1C1C1E, "V": 0x8EC5FF],
        outline: 0x8E8E93),
        face: Face(leftEye: 5, rightEye: 10, eyeY: 5, mouthX: 7, mouthY: 8), armRow: 7)

    static let spinny = BuddyKind(
        id: "spinny", name: "Spinny", tagline: "Please wait… it’s rolling your way.",
        art: .ball,
        face: Face(leftEye: 6, rightEye: 10, eyeY: 5, mouthX: 7, mouthY: 9, blush: nil, whites: 0xFFFFFF),
        armRow: 7)
}

// MARK: - Drawing

/// Pixels row by row from the top, as 0xAARRGGBB (0 = transparent).
typealias Pixels = [UInt32]

/// Every frame is drawn on this canvas: room for arms at the sides, a parachute above and a flame below.
enum Canvas {
    static let width = 24, height = 36
    /// Where the 16 × 16 body (feet included) sits on the canvas.
    static let bodyX = 4, bodyY = 20
}

private let feetRows: [String: [String]] = [
    "idle": ["....FF....FF....", "....FFF...FFF..."],
    "walk0": ["...FF......FF...", "...FFF.....FFF.."],
    "walk1": [".....FF..FF.....", ".....FFF.FFF...."],
    "dangle": [".....F....F.....", ".....F....F....."],
]

private enum Expression { case normal, closed, sleepy, happy, panic }

extension BuddyKind {
    /// The full 24 × 36 canvas for a pose.
    func pixels(_ pose: Pose) -> Pixels {
        var canvas = Pixels(repeating: 0, count: Canvas.width * Canvas.height)
        func put(_ x: Int, _ y: Int, _ rgb: UInt32) {
            guard x >= 0, y >= 0, x < Canvas.width, y < Canvas.height else { return }
            canvas[y * Canvas.width + x] = 0xFF00_0000 | rgb
        }

        var body = bodyPixels(pose)
        let expression: Expression
        var shift = 0
        switch pose {
        case .idle, .walk, .parachute: expression = .normal
        case .blink: expression = .closed
        case let .sleep(i): expression = .sleepy; shift = i % 2
        case .happy, .jetpack: expression = .happy
        case .lifted: expression = .panic
        }
        drawFace(expression, into: &body)

        // The body, sinking a pixel with every breath while it sleeps
        for y in 0..<14 {
            for x in 0..<16 where body[y * 16 + x] != 0 {
                put(Canvas.bodyX + x, Canvas.bodyY + y + shift, body[y * 16 + x] & 0xFFFFFF)
            }
        }

        // Feet
        let outline = outlineColor
        var feet: [String] = []
        if !rolls {
            switch pose {
            case let .walk(i): feet = feetRows["walk\(i % 2)"]!
            case .lifted, .parachute, .jetpack: feet = feetRows["dangle"]!
            default: feet = feetRows["idle"]!
            }
        }
        for (dy, row) in feet.enumerated() {
            for (x, ch) in row.enumerated() where ch == "F" { put(Canvas.bodyX + x, Canvas.bodyY + 14 + dy, outline) }
        }

        // Arms, out of the edges of the body
        let (left, right) = edges(of: body, row: armRow)
        let ay = Canvas.bodyY + armRow, lx = Canvas.bodyX + left, rx = Canvas.bodyX + right
        switch pose {
        case let .lifted(i):
            // Flailing: down and out, then a bit higher
            let path = i % 2 == 0 ? [(1, 0), (2, 1), (3, 2), (3, 3)] : [(1, 0), (2, 0), (3, 1), (4, 1)]
            for (dx, dy) in path { put(lx - dx, ay + dy, outline); put(rx + dx, ay + dy, outline) }
        case .parachute:
            // Holding on to the strings
            for dy in 0...3 { put(lx - 1, ay - dy, outline); put(rx + 1, ay - dy, outline) }
            drawParachute(hands: (lx - 1, rx + 1), handY: ay - 3, put: put)
        case let .jetpack(i):
            for (dx, dy) in [(1, 0), (2, -1)] { put(lx - dx, ay + dy, outline); put(rx + dx, ay + dy, outline) }
            drawJetpack(flicker: i % 2, besideX: lx, y: ay - 2, put: put)
        default:
            break
        }
        return canvas
    }

    private var outlineColor: UInt32 {
        if case let .grid(_, _, outline) = art { return outline }
        return 0x2B2B30
    }

    /// The 16 × 14 body without a face.
    private func bodyPixels(_ pose: Pose) -> Pixels {
        switch art {
        case let .grid(rows, palette, _):
            var px = Pixels(repeating: 0, count: 16 * 14)
            for (y, row) in rows.enumerated() where y < 14 {
                for (x, ch) in row.enumerated() where x < 16 {
                    if let rgb = palette[ch] { px[y * 16 + x] = 0xFF00_0000 | rgb }
                }
            }
            return px
        case .ball:
            return Self.ball(pose)
        }
    }

    private func edges(of body: Pixels, row: Int) -> (Int, Int) {
        let r = min(max(row, 0), 13)
        let xs = (0..<16).filter { body[r * 16 + $0] != 0 }
        return (xs.first ?? 2, xs.last ?? 13)
    }

    private func drawFace(_ expression: Expression, into body: inout Pixels) {
        let f = face
        func set(_ x: Int, _ y: Int, _ rgb: UInt32) {
            guard x >= 0, x < 16, y >= 0, y < 14 else { return }
            body[y * 16 + x] = 0xFF00_0000 | rgb
        }
        let l = f.leftEye, r = f.rightEye, ey = f.eyeY, mx = f.mouthX, my = f.mouthY

        switch expression {
        case .normal:
            for x in [l, r] {
                if let white = f.whites { set(x - 1, ey, white); set(x - 1, ey + 1, white) }
                set(x, ey, f.ink); set(x, ey + 1, f.ink)
            }
        case .closed, .sleepy:
            for x in [l, r] {
                if f.whites != nil { set(x - 1, ey + 1, f.ink) }
                set(x, ey + 1, f.ink)
            }
        case .happy:
            for x in [l, r] { set(x - 1, ey + 1, f.ink); set(x, ey, f.ink); set(x + 1, ey + 1, f.ink) }
        case .panic:
            for (x, inner) in [(l - 1, l), (r, r)] {
                for dx in 0...1 { for dy in 0...1 { set(x + dx, ey + dy, f.ink) } }
                set(inner, ey, f.shine)
            }
            // A bead of sweat
            set(r + 3, ey - 1, 0x7FD4FF); set(r + 3, ey, 0x7FD4FF)
        }

        switch expression {
        case .normal, .closed:
            set(mx - 1, my, f.ink); set(mx + 2, my, f.ink); set(mx, my + 1, f.ink); set(mx + 1, my + 1, f.ink)
        case .sleepy:
            set(mx, my + 1, f.ink); set(mx + 1, my + 1, f.ink)
        case .happy:
            for x in (mx - 1)...(mx + 2) { set(x, my, f.ink) }
            set(mx, my + 1, f.ink); set(mx + 1, my + 1, f.ink)
        case .panic:
            for dx in 0...1 { for dy in 0...1 { set(mx + dx, my + dy, f.ink) } }
        }

        if let blush = f.blush, expression != .panic {
            set(l - 1, my, blush); set(r + 1, my, blush)
        }
    }

    /// A rainbow canopy with strings down to the hands.
    private func drawParachute(hands: (Int, Int), handY: Int, put: (Int, Int, UInt32) -> Void) {
        let colors: [UInt32] = [0xFF5F57, 0xFF9F0A, 0xFFD60A, 0x30D158, 0x0A84FF, 0xBF5AF2]
        let rows = [
            "......XXXXXXXXXXXX......",
            "...XXXXXXXXXXXXXXXXXX...",
            ".XXXXXXXXXXXXXXXXXXXXXX.",
            "XXXXXXXXXXXXXXXXXXXXXXXX",
            "X..X...X...XX...X...X..X",
        ]
        let top = 1
        for (y, row) in rows.enumerated() {
            for (x, ch) in row.enumerated() where ch == "X" {
                let band = min(x * colors.count / Canvas.width, colors.count - 1)
                put(x, top + y, colors[band])
            }
        }
        // Strings from the canopy's edges to the hands
        let canopyY = top + rows.count
        for (fromX, toX) in [(0, hands.0), (Canvas.width - 1, hands.1)] {
            let steps = max(handY - canopyY, 1)
            for s in 0...steps { put(fromX + (toX - fromX) * s / steps, canopyY + s, 0x8E8E93) }
        }
    }

    /// A little silver jetpack on the back with a flickering flame underneath.
    private func drawJetpack(flicker: Int, besideX: Int, y: Int, put: (Int, Int, UInt32) -> Void) {
        let x = besideX - 3
        for dy in 0..<5 { put(x, y + dy, 0x8E8E93); put(x + 1, y + dy, 0xD1D1D6); put(x + 2, y + dy, 0x8E8E93) }
        put(x + 1, y - 1, 0x8E8E93)
        let flame: [(Int, Int, UInt32)] = flicker == 0
            ? [(0, 5, 0xFFD60A), (1, 5, 0xFFF3B0), (2, 5, 0xFFD60A), (0, 6, 0xFF9F0A), (1, 6, 0xFF9F0A), (2, 6, 0xFF9F0A), (1, 7, 0xFF5F57)]
            : [(0, 5, 0xFFD60A), (1, 5, 0xFFF3B0), (2, 5, 0xFFD60A), (1, 6, 0xFFD60A), (0, 7, 0xFF5F57), (1, 7, 0xFF9F0A), (1, 8, 0xFF5F57)]
        for (dx, dy, c) in flame { put(x + dx, y + dy, c) }
    }

    /// The rainbow wait wheel. Its face stays upright while the colours roll.
    private static func ball(_ pose: Pose) -> Pixels {
        let colors: [UInt32] = [0xFF5F57, 0xFF9F0A, 0xFFD60A, 0x30D158, 0x0A84FF, 0xBF5AF2]
        var rotation = 0.0
        if case let .walk(i) = pose { rotation = Double(i % 3) * (.pi / 9) }
        var out = Pixels(repeating: 0, count: 16 * 14)
        let cx = 8.0, cy = 7.0, radius = 7.0
        for y in 0..<14 {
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
        return out
    }
}

// MARK: - Images

enum SpriteCache {
    private static var images: [String: CGImage] = [:]
    private static var previews: [String: NSImage] = [:]

    /// The whole 24 × 36 canvas.
    static func image(_ kind: BuddyKind, _ pose: Pose, facingRight: Bool) -> CGImage {
        let key = "\(kind.id)|\(pose)|\(facingRight)"
        if let cached = images[key] { return cached }
        var px = kind.pixels(pose)
        let w = Canvas.width
        if !facingRight {
            for y in 0..<Canvas.height { px[(y * w)..<(y * w + w)].reverse() }
        }
        let image = makeImage(px, width: w, height: Canvas.height)
        images[key] = image
        return image
    }

    /// Just the 16 × 16 body with its feet, for previews and the README.
    static func bodyImage(_ kind: BuddyKind, _ pose: Pose, facingRight: Bool = true) -> CGImage {
        image(kind, pose, facingRight: facingRight)
            .cropping(to: CGRect(x: Canvas.bodyX, y: Canvas.bodyY, width: 16, height: 16))!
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

    /// The body blown up with hard pixel edges, for previews and screenshots.
    static func nsImage(_ kind: BuddyKind, _ pose: Pose, scale: Int, facingRight: Bool = true) -> NSImage {
        let key = "\(kind.id)|\(pose)|\(facingRight)|\(scale)"
        if let cached = previews[key] { return cached }
        let source = bodyImage(kind, pose, facingRight: facingRight)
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
            guard case let .grid(body, palette, _) = kind.art else { continue }
            if body.count != 14 { problems.append("\(kind.id): \(body.count) body rows instead of 14") }
            for (i, row) in body.enumerated() where row.count != 16 {
                problems.append("\(kind.id): row \(i) is \(row.count) pixels wide")
            }
            let known = Set(palette.keys).union(["."])
            for (i, row) in body.enumerated() {
                for ch in row where !known.contains(ch) { problems.append("\(kind.id): row \(i) uses unknown colour \(ch)") }
            }
            // The face has to land on the body.
            let f = kind.face
            let corners = [(f.leftEye - 1, f.eyeY), (f.rightEye + 1, f.eyeY + 1), (f.mouthX - 1, f.mouthY), (f.mouthX + 2, f.mouthY + 1)]
            for (x, y) in corners {
                let row = Array(body[min(max(y, 0), 13)])
                if x < 0 || x > 15 || row[x] == "." { problems.append("\(kind.id): face pixel (\(x), \(y)) is off the body") }
            }
        }
        return problems
    }
}

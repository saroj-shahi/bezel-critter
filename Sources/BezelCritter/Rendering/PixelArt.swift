import AppKit
import CoreGraphics

public enum PixelArt {
    public struct Palette: Sendable {
        public let colors: [Character: CGColor]
    }

    // MARK: - Spider Sprites (16x13)
    // Legend:
    // '.' transparent
    // 'O' dark outline (#0C0C12)
    // 'B' body charcoal (#1F1F29)
    // 'H' highlight sheen (#3E3E52)
    // 'L' legs (#16161E)
    // 'W' big eye white (#FFFFFF)
    // 'A' side eye amber (#FFB84D)
    // 'P' blush / happy cheek (#FF6B8A)

    public static let spiderPalette: [Character: NSColor] = [
        "O": NSColor(srgbRed: 0.05, green: 0.05, blue: 0.07, alpha: 1),
        "B": NSColor(srgbRed: 0.13, green: 0.13, blue: 0.18, alpha: 1),
        "H": NSColor(srgbRed: 0.28, green: 0.28, blue: 0.38, alpha: 1),
        "L": NSColor(srgbRed: 0.10, green: 0.10, blue: 0.14, alpha: 1),
        "W": NSColor(srgbRed: 0.98, green: 0.98, blue: 1.00, alpha: 1),
        "A": NSColor(srgbRed: 1.00, green: 0.72, blue: 0.30, alpha: 1),
        "P": NSColor(srgbRed: 1.00, green: 0.45, blue: 0.58, alpha: 1)
    ]

    public static let spiderFrames: [[String]] = [
        // Frame 0: Idle dangle
        [
            ".....OOOOOO.....",
            "...OOBHHHBBBO...",
            "..OBBBBBBBBBBO..",
            ".LOBBBBBBBBBBOL.",
            "L.OBBBBBBBBBBO.L",
            ".LOBBAWWBBWWAOL.",
            "L.OBBWWBBWWBBO.L",
            "..LOBBBBBBBBOL..",
            ".L..OBBBBBBO..L.",
            "L....OOOOOO....L",
            "....L......L....",
            "...L........L...",
            "................"
        ],
        // Frame 1: Scuttle A
        [
            "..L..OOOOOO..L..",
            ".L.OOBHHHBBBO.L.",
            "..OBBBBBBBBBBO..",
            "L.OBBBBBBBBBBO.L",
            ".LOBBBBBBBBBBOL.",
            "..OBBAWWBBWWAO..",
            "L.OBBWWBBWWBBO.L",
            ".L.OBBBBBBBBO.L.",
            "....OBBBBBBO....",
            "..L..OOOOOO..L..",
            ".L............L.",
            "................",
            "................"
        ],
        // Frame 2: Scuttle B
        [
            ".....OOOOOO.....",
            "L..OOBHHHBBBO..L",
            ".LOBBBBBBBBBBOL.",
            "..OBBBBBBBBBBO..",
            "L.OBBBBBBBBBBO.L",
            ".LOBBAWWBBWWAOL.",
            "..OBBWWBBWWBBO..",
            "L..OBBBBBBBBO..L",
            ".L..OBBBBBBO..L.",
            ".....OOOOOO.....",
            "...L........L...",
            "..L..........L..",
            "................"
        ]
    ]

    // MARK: - Gecko Sprites (16x19, crawling head-down from the notch!)
    // Legend:
    // '.' transparent
    // 'O' dark forest outline (#123518)
    // 'G' main gecko green (#4CC447)
    // 'D' darker green stripe/toes (#2F8F31)
    // 'L' light lime highlight (#8EE874)
    // 'W' eye white (#FFFDF5)
    // 'Y' eye iris gold (#FFD447)
    // 'T' cute pink tongue blep (#FF6E94)

    public static let geckoPalette: [Character: NSColor] = [
        "O": NSColor(srgbRed: 0.08, green: 0.22, blue: 0.10, alpha: 1),
        "G": NSColor(srgbRed: 0.30, green: 0.77, blue: 0.28, alpha: 1),
        "D": NSColor(srgbRed: 0.19, green: 0.56, blue: 0.20, alpha: 1),
        "L": NSColor(srgbRed: 0.58, green: 0.92, blue: 0.46, alpha: 1),
        "W": NSColor(srgbRed: 1.00, green: 0.99, blue: 0.95, alpha: 1),
        "Y": NSColor(srgbRed: 1.00, green: 0.82, blue: 0.25, alpha: 1),
        "T": NSColor(srgbRed: 1.00, green: 0.43, blue: 0.58, alpha: 1)
    ]

    public static let geckoFrames: [[String]] = [
        // Frame 0: Tail curled left, toes stride A
        [
            ".....OOO........",
            "....OGGO........",
            ".....OGGO.......",
            "......OGGO......",
            "......OGGO......",
            "...OO.OGGO......",
            "..ODGOGGGGO.OO..",
            "...OOGGLGGOGDO..",
            ".....OGGGGOO....",
            ".....OGLGGO.....",
            ".....OGGGGO.....",
            "..OO.OGLGGO.....",
            ".ODGOGGGGGGOOO..",
            "..OOGGGGGGGGDDO.",
            "....OGWGGWGO....",
            "....OGWGGWGO....",
            ".....OGGGGO.....",
            "......OOOO......",
            "................"
        ],
        // Frame 1: Tail curled right, toes stride B
        [
            "........OOO.....",
            ".......OGGO.....",
            "......OGGO......",
            "......OGGO......",
            "......OGGO......",
            "......OGGO.OO...",
            "..OO.OGGGGOGDO..",
            ".ODGOGGLGGOO....",
            "..OO.OGGGGO.....",
            ".....OGLGGO.....",
            ".....OGGGGO.....",
            ".....OGLGGO.OO..",
            "..OOOGGGGGGOGDO.",
            ".ODDGGGGGGGOO...",
            "....OGWGGWGO....",
            "....OGWGGWGO....",
            ".....OGGGGO.....",
            "......OOOO......",
            "................"
        ]
    ]

    // MARK: - Particle Sprites

    public static let heartSprite: [String] = [
        ".OO.OO.",
        "OHHOHOO",
        "OHHHHHH",
        ".OHHHH.",
        "..OHH..",
        "...O..."
    ]

    public static let heartPalette: [Character: NSColor] = [
        "O": NSColor(srgbRed: 0.78, green: 0.14, blue: 0.32, alpha: 1),
        "H": NSColor(srgbRed: 1.00, green: 0.34, blue: 0.52, alpha: 1)
    ]

    public static let sparkleSprite: [String] = [
        "..Y..",
        ".YWY.",
        "YWWWY",
        ".YWY.",
        "..Y.."
    ]

    public static let sparklePalette: [Character: NSColor] = [
        "Y": NSColor(srgbRed: 1.00, green: 0.84, blue: 0.25, alpha: 1),
        "W": NSColor(srgbRed: 1.00, green: 0.98, blue: 0.85, alpha: 1)
    ]

    public static let exclamationSprite: [String] = [
        ".OOO.",
        ".OAO.",
        ".OAO.",
        ".OAO.",
        ".OAO.",
        ".OOO.",
        ".....",
        ".OAO.",
        ".OOO."
    ]

    public static let exclamationPalette: [Character: NSColor] = [
        "O": NSColor(srgbRed: 0.12, green: 0.08, blue: 0.08, alpha: 1),
        "A": NSColor(srgbRed: 1.00, green: 0.38, blue: 0.24, alpha: 1)
    ]

    // MARK: - Drawing Helpers

    public static func drawGrid(
        _ rows: [String],
        palette: [Character: NSColor],
        in context: CGContext,
        centeredAt center: CGPoint,
        pixelSize: CGFloat,
        alpha: CGFloat = 1.0
    ) {
        guard let firstRow = rows.first else { return }
        let cols = firstRow.count
        let rowCount = rows.count
        let totalWidth = CGFloat(cols) * pixelSize
        let totalHeight = CGFloat(rowCount) * pixelSize
        let originX = floor(center.x - totalWidth / 2)
        let originY = floor(center.y - totalHeight / 2)

        context.saveGState()
        context.setShouldAntialias(false)
        context.setAlpha(alpha)

        for (rowIndex, row) in rows.enumerated() {
            // Row 0 is top of sprite; AppKit/CG y increases upward.
            let y = originY + CGFloat(rowCount - 1 - rowIndex) * pixelSize
            for (colIndex, ch) in row.enumerated() {
                guard ch != ".", let color = palette[ch] else { continue }
                let x = originX + CGFloat(colIndex) * pixelSize
                context.setFillColor(color.cgColor)
                context.fill(CGRect(x: x, y: y, width: pixelSize, height: pixelSize))
            }
        }

        context.restoreGState()
    }

    /// Draws the spider with live cursor-tracking pupils, blinking, and happy boop cheeks.
    public static func drawSpider(
        in context: CGContext,
        centeredAt center: CGPoint,
        pixelSize: CGFloat,
        frameIndex: Int,
        lookDirection: CGVector,
        isBlinking: Bool,
        isBooped: Bool
    ) {
        let rows = spiderFrames[frameIndex % spiderFrames.count]
        drawGrid(rows, palette: spiderPalette, in: context, centeredAt: center, pixelSize: pixelSize)

        let cols = rows[0].count
        let rowCount = rows.count
        let originX = floor(center.x - CGFloat(cols) * pixelSize / 2)
        let originY = floor(center.y - CGFloat(rowCount) * pixelSize / 2)

        func pixelRect(col: Int, row: Int) -> CGRect {
            let x = originX + CGFloat(col) * pixelSize
            let y = originY + CGFloat(rowCount - 1 - row) * pixelSize
            return CGRect(x: x, y: y, width: pixelSize, height: pixelSize)
        }

        context.saveGState()
        context.setShouldAntialias(false)

        if isBlinking || isBooped {
            // Cover eyes with body color for a blink or happy squint
            let bodyColor = spiderPalette["B"]!.cgColor
            context.setFillColor(bodyColor)
            for col in [5, 6, 9, 10] {
                context.fill(pixelRect(col: col, row: 5))
                if isBlinking {
                    context.fill(pixelRect(col: col, row: 6))
                }
            }
            if isBooped {
                // Cute pink blush pixels under the eyes!
                context.setFillColor(spiderPalette["P"]!.cgColor)
                context.fill(pixelRect(col: 4, row: 7))
                context.fill(pixelRect(col: 11, row: 7))
            }
        } else {
            // Dynamic pupils inside the 2x2 white eye blocks:
            // Left eye: cols 5..6, rows 5..6; Right eye: cols 9..10, rows 5..6
            let dxCol = lookDirection.dx > 0.25 ? 1 : 0
            let dyRow = lookDirection.dy < -0.2 ? 1 : 0

            context.setFillColor(NSColor(srgbRed: 0.04, green: 0.04, blue: 0.07, alpha: 1).cgColor)
            context.fill(pixelRect(col: 5 + dxCol, row: 5 + dyRow))
            context.fill(pixelRect(col: 9 + dxCol, row: 5 + dyRow))
        }

        context.restoreGState()
    }

    /// Draws the gecko crawling head-down with cursor-tracking pupils, blinking, and a cute tongue blep when booped!
    public static func drawGecko(
        in context: CGContext,
        centeredAt center: CGPoint,
        pixelSize: CGFloat,
        frameIndex: Int,
        lookDirection: CGVector,
        isBlinking: Bool,
        isBooped: Bool
    ) {
        let rows = geckoFrames[frameIndex % geckoFrames.count]
        drawGrid(rows, palette: geckoPalette, in: context, centeredAt: center, pixelSize: pixelSize)

        let cols = rows[0].count
        let rowCount = rows.count
        let originX = floor(center.x - CGFloat(cols) * pixelSize / 2)
        let originY = floor(center.y - CGFloat(rowCount) * pixelSize / 2)

        func pixelRect(col: Int, row: Int) -> CGRect {
            let x = originX + CGFloat(col) * pixelSize
            let y = originY + CGFloat(rowCount - 1 - row) * pixelSize
            return CGRect(x: x, y: y, width: pixelSize, height: pixelSize)
        }

        context.saveGState()
        context.setShouldAntialias(false)

        if isBlinking {
            context.setFillColor(geckoPalette["G"]!.cgColor)
            for col in [6, 9] {
                context.fill(pixelRect(col: col, row: 14))
                context.fill(pixelRect(col: col, row: 15))
            }
        } else {
            // Pupils in cols 6 and 9, rows 14..15
            let pupilRow = lookDirection.dy < -0.15 ? 15 : 14
            context.setFillColor(NSColor(srgbRed: 0.06, green: 0.08, blue: 0.06, alpha: 1).cgColor)
            context.fill(pixelRect(col: 6, row: pupilRow))
            context.fill(pixelRect(col: 9, row: pupilRow))
        }

        if isBooped {
            // Adorable tiny pink tongue blep at the tip of the snout!
            context.setFillColor(geckoPalette["T"]!.cgColor)
            context.fill(pixelRect(col: 7, row: 17))
            context.fill(pixelRect(col: 8, row: 17))
            context.fill(pixelRect(col: 7, row: 18))
        }

        context.restoreGState()
    }

    /// Renders a crisp template `NSImage` for the macOS menu bar status item.
    public static func makeMenuBarIcon(species: CritterSpecies) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)
        image.lockFocus()

        if let context = NSGraphicsContext.current?.cgContext {
            context.setShouldAntialias(false)
            let silhouette: [String]
            switch species {
            case .spider:
                silhouette = [
                    ".......XX.......",
                    ".......XX.......",
                    "...X..XXXX..X...",
                    "..X.XXXXXXXX.X..",
                    ".X..XXXXXXXX..X.",
                    "....XX.XX.XX....",
                    ".X..XXXXXXXX..X.",
                    "..X..XXXXXX..X..",
                    "....X.XXXX.X....",
                    "...X........X..."
                ]
            case .gecko:
                silhouette = [
                    "......XX........",
                    ".......XX.......",
                    "....X..XX..X....",
                    ".....XXXXXX.....",
                    "......XXXX......",
                    "....X.XXXX.X....",
                    ".....XXXXXX.....",
                    ".....XX..XX.....",
                    "......XXXX......",
                    ".......XX......."
                ]
            case .bat:
                silhouette = [
                    ".....XX..XX.....",
                    "..X..XXXXXX..X..",
                    ".XXXXXXXXXXXXXX.",
                    "XXXXXXXXXXXXXXXX",
                    "XX.XXX.XX.XXX.XX",
                    ".X..XXXXXXXX..X.",
                    ".....XXXXXX.....",
                    "....XX....XX....",
                    "................",
                    "................"
                ]
            case .moth:
                silhouette = [
                    "....X......X....",
                    ".XXXX.XXXX.XXXX.",
                    "XXXXXX.XX.XXXXXX",
                    "XXXXXXXXXXXXXXXX",
                    ".XXXXXXXXXXXXXX.",
                    "..XXXX.XX.XXXX..",
                    "...XX..XX..XX...",
                    "...X........X...",
                    "................",
                    "................"
                ]
            case .frog:
                silhouette = [
                    "..XX........XX..",
                    ".XXXX..XX..XXXX.",
                    "...XXXXXXXXXX...",
                    "....XXXXXXXX....",
                    "...XXXXXXXXXX...",
                    "..XX.XXXXXX.XX..",
                    "..X..XX..XX..X..",
                    ".....XXXXXX.....",
                    "....X......X....",
                    "................"
                ]
            case .robot:
                silhouette = [
                    ".......XX.......",
                    ".......XX.......",
                    "...XXXXXXXXXX...",
                    "..XXXXXXXXXXXX..",
                    "..XX..XXXX..XX..",
                    "..XXXXXXXXXXXX..",
                    "...XXXXXXXXXX...",
                    ".....XXXXXX.....",
                    "......XXXX......",
                    ".......XX......."
                ]
            case .deity:
                silhouette = [
                    ".....XXXXXX.....",
                    "...XX......XX...",
                    "....XXXXXXXX....",
                    "...XX.XXXX.XX...",
                    "...XXXXXXXXXX...",
                    "....XXXXXXXX....",
                    "...XXXXXXXXXX...",
                    "...XXXXXXXXXX...",
                    "....XX.XX.XX....",
                    "................"
                ]
            }

            let pixelSize: CGFloat = 1.0
            let cols = silhouette[0].count
            let rows = silhouette.count
            let originX = floor((size.width - CGFloat(cols) * pixelSize) / 2)
            let originY = floor((size.height - CGFloat(rows) * pixelSize) / 2)

            context.setFillColor(NSColor.black.cgColor)
            for (r, row) in silhouette.enumerated() {
                let y = originY + CGFloat(rows - 1 - r) * pixelSize
                for (c, ch) in row.enumerated() where ch == "X" {
                    let x = originX + CGFloat(c) * pixelSize
                    context.fill(CGRect(x: x, y: y, width: pixelSize, height: pixelSize))
                }
            }
        }

        image.unlockFocus()
        image.isTemplate = true
        return image
    }
}

// Pixel art of the GameOver invader. Shared by the app and Scripts/MakeAssets,
// so keep this file free of AppKit/SwiftUI.
//
//   X  body pixel
//   o  eye hole (transparent in the menu bar, red in the app icon)
//   .  empty
enum InvaderPixels {
    static let rows: [String] = [
        "...X.......X...",
        "....X.....X....",
        "...XXXXXXXXX...",
        "..XXXXXXXXXXX..",
        ".XXoXoXXXoXoXX.",
        ".XXXoXXXXXoXXX.",
        "XXXoXoXXXoXoXXX",
        "XXXXXXXXXXXXXXX",
        "X.XXXXXXXXXXX.X",
        "X.X.........X.X",
        "...XX.....XX...",
    ]

    static var width: Int { rows[0].count }
    static var height: Int { rows.count }

    /// Calls `body` with the column, row and character of every non-empty pixel.
    static func forEachPixel(_ body: (Int, Int, Character) -> Void) {
        for (y, row) in rows.enumerated() {
            for (x, char) in row.enumerated() where char != "." {
                body(x, y, char)
            }
        }
    }
}

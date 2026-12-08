import AppKit

enum InvaderIcon {
    /// Template image for the menu bar; macOS tints it for light and dark menu bars.
    static let menuBar = image(pixelSize: 1.5)

    static func image(pixelSize: CGFloat) -> NSImage {
        let size = NSSize(
            width: CGFloat(InvaderPixels.width) * pixelSize,
            height: CGFloat(InvaderPixels.height) * pixelSize
        )
        let image = NSImage(size: size, flipped: true) { _ in
            let path = NSBezierPath()
            InvaderPixels.forEachPixel { x, y, char in
                guard char == "X" else { return }
                path.appendRect(NSRect(
                    x: CGFloat(x) * pixelSize, y: CGFloat(y) * pixelSize,
                    width: pixelSize, height: pixelSize
                ))
            }
            NSColor.black.setFill()
            path.fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}

import AppKit

enum StatusIcon {
    /// Ebb's mark: a tank with a rippled waterline, the level a plan drains toward until it resets.
    static func ebb() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            let outline = NSBezierPath(roundedRect: NSRect(x: 4.5, y: 1.75, width: 9, height: 14.5),
                                       xRadius: 3.2, yRadius: 3.2)
            outline.lineWidth = 1.5
            NSColor.black.setStroke()
            outline.stroke()

            let inner = NSBezierPath(roundedRect: NSRect(x: 6, y: 3.25, width: 6, height: 11.5),
                                     xRadius: 2.2, yRadius: 2.2)
            NSGraphicsContext.saveGraphicsState()
            inner.addClip()
            let water = NSBezierPath()
            let level: CGFloat = 8.4
            water.move(to: NSPoint(x: 5, y: 0))
            water.line(to: NSPoint(x: 5, y: level))
            water.curve(to: NSPoint(x: 9, y: level), controlPoint1: NSPoint(x: 6.4, y: level + 1.5),
                        controlPoint2: NSPoint(x: 7.6, y: level + 1.5))
            water.curve(to: NSPoint(x: 13, y: level), controlPoint1: NSPoint(x: 10.4, y: level - 1.5),
                        controlPoint2: NSPoint(x: 11.6, y: level - 1.5))
            water.line(to: NSPoint(x: 13, y: 0))
            water.close()
            NSColor.black.setFill()
            water.fill()
            NSGraphicsContext.restoreGraphicsState()
            return true
        }
        image.isTemplate = true
        return image
    }
}

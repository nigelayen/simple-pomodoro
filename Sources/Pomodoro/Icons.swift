import AppKit

enum Icons {
    // Template image so it follows the menu bar's light/dark appearance.
    static let palmTree: NSImage = {
        let img = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.setStroke()
            func stroke(_ p: NSBezierPath, _ w: CGFloat) {
                p.lineWidth = w; p.lineCapStyle = .round; p.stroke()
            }
            let ground = NSBezierPath()
            ground.move(to: NSPoint(x: 3, y: 2)); ground.line(to: NSPoint(x: 15, y: 2))
            stroke(ground, 1.4)
            let trunk = NSBezierPath()
            trunk.move(to: NSPoint(x: 8, y: 2))
            trunk.curve(to: NSPoint(x: 10, y: 12), controlPoint1: NSPoint(x: 10, y: 5), controlPoint2: NSPoint(x: 8.5, y: 9))
            stroke(trunk, 1.6)
            let top = NSPoint(x: 10, y: 12)
            // Each frond: end point, then two control points (arch up, droop at the tip).
            let fronds: [(NSPoint, NSPoint, NSPoint)] = [
                (NSPoint(x: 1, y: 8), NSPoint(x: 5, y: 17.5), NSPoint(x: 1.5, y: 14)),
                (NSPoint(x: 4.5, y: 5.5), NSPoint(x: 6, y: 15), NSPoint(x: 4, y: 11)),
                (NSPoint(x: 17, y: 8), NSPoint(x: 15, y: 17.5), NSPoint(x: 18.5, y: 14)),
                (NSPoint(x: 15.5, y: 5.5), NSPoint(x: 14, y: 15), NSPoint(x: 16, y: 11)),
            ]
            for (end, c1, c2) in fronds {
                let f = NSBezierPath()
                f.move(to: top); f.curve(to: end, controlPoint1: c1, controlPoint2: c2)
                stroke(f, 1.3)
            }
            return true
        }
        img.isTemplate = true
        return img
    }()

    // Trinidad & Tobago flag: red field, black diagonal band edged in white.
    // `t` is time in seconds; each 1pt column is shifted vertically to look like it's waving.
    static func flag(at t: TimeInterval) -> NSImage {
        let w: CGFloat = 22, h: CGFloat = 16, fh: CGFloat = 11, amp: CGFloat = 1.6
        return NSImage(size: NSSize(width: w, height: h), flipped: false) { _ in
            for x in 0..<Int(w) {
                let dy = amp * CGFloat(sin(Double(x) * 0.45 - t * 6)) * CGFloat(x) / w * 1.4
                NSGraphicsContext.saveGraphicsState()
                NSBezierPath(rect: NSRect(x: CGFloat(x), y: 0, width: 1, height: h)).addClip()
                let flag = NSRect(x: 0, y: (h - fh) / 2 + dy, width: w, height: fh)
                NSColor(red: 0.80, green: 0.06, blue: 0.16, alpha: 1).setFill()
                flag.fill()
                NSBezierPath(rect: flag).addClip()
                let band = NSBezierPath()
                band.move(to: NSPoint(x: flag.minX, y: flag.maxY)); band.line(to: NSPoint(x: flag.maxX, y: flag.minY))
                band.lineCapStyle = .butt
                band.lineWidth = fh * 0.62; NSColor.white.setStroke(); band.stroke()
                band.lineWidth = fh * 0.40; NSColor.black.setStroke(); band.stroke()
                NSGraphicsContext.restoreGraphicsState()
            }
            return true
        }
    }
}

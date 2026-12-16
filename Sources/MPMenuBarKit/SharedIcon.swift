import AppKit

/// The shared menu bar icon: "MP" in a rounded box, drawn like the system's input-source
/// badge ("FR", "US"). Big letters in the system font stay readable at menu bar size, and
/// drawing in code keeps them sharp at every screen scale.
public enum SharedIcon {
    /// Outlined box: the usual state.
    public static var standard: NSImage { image(filled: false) }
    /// Filled box with cut-out letters: an app in the group has something waiting.
    public static var active: NSImage { image(filled: true) }

    static let size = NSSize(width: 22, height: 16)
    static let text = "MP"

    static func image(filled: Bool) -> NSImage {
        let image = NSImage(size: size, flipped: false) { bounds in
            let box = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.75, dy: 0.75), xRadius: 4, yRadius: 4)
            NSColor.black.set()
            if filled {
                box.fill()
            } else {
                box.lineWidth = 1.5
                box.stroke()
            }

            let font = NSFont.systemFont(ofSize: 10, weight: .bold)
            let letters = NSAttributedString(string: text, attributes: [
                .font: font, .foregroundColor: NSColor.black, .kern: 0.2,
            ])
            let width = letters.size().width
            // Centre on the capitals, not the line box (which leaves room for descenders).
            let origin = NSPoint(x: bounds.midX - width / 2, y: bounds.midY - font.capHeight / 2 + font.descender)
            NSGraphicsContext.current?.compositingOperation = filled ? .destinationOut : .sourceOver
            letters.draw(at: origin)
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "MP Consulting apps"
        return image
    }
}

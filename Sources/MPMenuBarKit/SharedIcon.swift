import AppKit

/// The shared menu bar icon: an "MP" badge in the style of the system's input-source icon
/// ("FR", "US"). 23×18 pt template images at 1x and 2x; sources in `Artwork/`.
///
/// The PNGs are embedded rather than shipped as a SwiftPM resource bundle, so an app
/// packaged by hand (without copying `*.bundle` into Contents/Resources) still has them.
public enum SharedIcon {
    /// Outlined badge: the usual state.
    public static var standard: NSImage { image(one: standard1x, two: standard2x) }
    /// A dark pill holding the badge and the count, like the system's in-use indicators
    /// (microphone, screen sharing): an app in the group has something waiting.
    /// Not a template, so it looks the same on light and dark menu bars.
    /// - Parameter barHeight: the menu bar's real height (the status item window's), when known.
    public static func active(count: Int, barHeight: CGFloat? = nil) -> NSImage {
        let badge = standard
        let font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        let number = NSAttributedString(string: "\(count)", attributes: [.font: font, .foregroundColor: NSColor.white])
        // As tall as the system's pills: the menu bar less 3 pt above and below.
        let height = max(19, ((barHeight ?? NSStatusBar.system.thickness) - 6).rounded())
        let padding: CGFloat = 9, gap: CGFloat = 5
        let width = (padding + size.width + gap + number.size().width + padding).rounded(.up)

        let result = NSImage(size: NSSize(width: width, height: height), flipped: false) { bounds in
            NSColor(white: 0.11, alpha: 0.92).set()
            NSBezierPath(roundedRect: bounds, xRadius: height / 2, yRadius: height / 2).fill()

            // The outlined badge in white: draw it, then paint white over its own pixels only.
            let badgeRect = NSRect(x: padding, y: (height - size.height) / 2, width: size.width, height: size.height)
            let white = NSImage(size: size, flipped: false) { rect in
                badge.draw(in: rect)
                NSColor.white.set()
                rect.fill(using: .sourceAtop)
                return true
            }
            white.draw(in: badgeRect)

            let numberSize = number.size()
            number.draw(at: NSPoint(x: badgeRect.maxX + gap, y: (height - numberSize.height) / 2))
            return true
        }
        result.accessibilityDescription = "MP Consulting apps, \(count) waiting"
        return result
    }

    /// The size of the input-source badge ("FR"), so the two read alike.
    static let size = NSSize(width: 23, height: 18)

    static func image(one: String, two: String) -> NSImage {
        let image = NSImage(size: size)
        for encoded in [one, two] {
            if let data = Data(base64Encoded: encoded), let rep = NSBitmapImageRep(data: data) {
                rep.size = size
                image.addRepresentation(rep)
            }
        }
        image.isTemplate = true
        image.accessibilityDescription = "MP Consulting apps"
        return image
    }

    static let standard1x = "iVBORw0KGgoAAAANSUhEUgAAABcAAAASCAYAAACw50UTAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAF6ADAAQAAAABAAAAEgAAAABNz3zjAAABtklEQVQ4EbWUP0scQRiH9474AYIKATFXSEI8gpUgNqa0u0IC5l8vWEXLFH4DwQ9gIeFACDGCnaXWYhAOQ6qgphBFEAwkRTQ+z2Znmdu740DOHzw37/vOzO9mdmY3Se5RpYJ3hfw9vICBQl+n9B8dF7ADK3AEqWLzGpV1aMBnOAUndpMej+AlPIfXsAW5Rol+w1JeuVvgfH30S8LK68SDMA1V6IMDiDVG8hcOYQQegvoD3+DaBG3DObwzUWfwJo2S5CvtDQxnuc0QOHnfBH0BH1ngB/FTUG9Bv6Sc4apPLGRyR69CQjsLjo21QeI4F3EJy6COQb+yE8KjiQ/vO/WwE8L0kKy100+KH2Ei6ww+peJqwuRPBE/gWdRa66RxOuKdp+MedBh9Rd3r6Oo9RONfEGuSZBM8D81noEmdzB20Bqug+RyEbROmcgHeEg95HvagSZrnz6ip5/8b52PzWu5C0bxB7QMUlZ+h5l4772V89Zzgny5mbViA9W56zAD99E1V59fLr6rg61yUNfuUL5G0kz765brX199/qUFPP1zh4YctVAgWYAr6odhPqUWeR9tPbsvIXhZuAYA+W4KzuPvPAAAAAElFTkSuQmCC"
    static let standard2x = "iVBORw0KGgoAAAANSUhEUgAAAC4AAAAkCAYAAAD2IghRAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAALqADAAQAAAABAAAAJAAAAAA76h6fAAAEG0lEQVRYCe2YS6hNURjHj/cjhBR3oG64XiFhpsRlYCIJeWSCEfPbLWVyy8DEBBOFWx6lmHjdW0oKE5RXMfCYIe88L9fz/9tnffnOsde+Zx/nHgb+9d/rW9/3rfX979prr73PLRT+o74r0KeCcoOU0ywuFZvE4WJfsZb4rsneiffETvG8+FmsCoM1qkV8Jf6oM6lJbTSkIrbiE5V9UpzuRnXJfiA+Fb85fy3MfppkrEjdIW7CO7KXiQ+dL2pOU+SFaKt8U/YqcajY26AGtahp9dGCpkyMUvS+aIPaZNd6P2cKCEFqUtt0oAltUexRxJJbo1n1C6DB9OyOlW1UoDskdsSS/oIfLYhHW6OYoL8ZateIA0Kfv9SwSMbU0Hmm9oQFIu0K+ceF2F21F4I9We3iYPvmqzpPxIviGx8INlo4itGGxp1iCS6px192u8RbKBwIfmKcrSPL4r7LGd8l2u3d74IbnN/ivv2k+A6RE6YcaCKXPy6Bf/BmBt/l0KY1A+VcmRYIPlY7evZmjCPEi26buI9OGUzTLPObcLbMiODktmVhfUZwXUbMvzOYg9pwmMgRyLEHNonNifXrYprQmNwRBgJ/e7hlWVioYENKwhj5lqT4zcWtNvgt8kFOnpvNFiyzcfvXf/JcmnA3Jmqyd3kVM2ZtStZq+Zj0pUhuXvCmZiyYV2zi1zzCWZkjYaq07WK+w8r5GC+ZGeHUAmyfTOQRzkQHw2ysSFOwacaL80O/PbR5m+EaMCEMetTT4LzCr2vCW2FS/yCydXj4boo3Qjxvs10DOFnAuWITvyYbPR5OjbTLu0tka7SJwLaJ3ZGiN35doBBHK+DDihfMcjrCW3FvYmVcqhHOHubtNUWcI7KfZ4tfxKNiJdiiJFgOTg9eVI/LA+X9vFuF8c/Fs2EiVtq2zJkQC6FczWtlHxPniqcqGVnNijNvu8itRbidsZVuEw0pbBSPYwh8q/T07kgS/aVa4ba6DWEyjjG7C37+mI3Q97Fgip8XVglsq/ifYpV8a7Cf7UxnQmxWrrfgNSV1TDgdnmZgq1jsxa/tLpRnm7hhFZumCY3JIptwZuDTEdiLpNiLXzmzRwfa2Hj2n0VM0y2bxu9xnmYSZoizREs6JPuqmPb9wWmQhhY5ub13XfCK7K2hf835ezLRgiZwutiUXhvV7RZ5EDrEfwVoQRPaGsVU7JGXJNiamlFfJxpMz+6s0qMUvO+S22T75yBrbC1j1KS2iUYT2jIxTdEXog3iIVwl8k3R26AGtahp9dGCphL4n1M+MFGdk+J05+yS/UB8Kvpz36VUbfILbKw4SfRn9h31l4kV/QtOeQmYgNOBXz3219erpaadTDJ/R2zFfSbfyM3iUrFJ5IO/1vv+u+Z8J94TO8Xzon0DyfyPv78CPwEShgpZUMJUUwAAAABJRU5ErkJggg=="
}

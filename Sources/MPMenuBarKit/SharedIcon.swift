import AppKit

/// The shared menu bar icon: an "MP" badge in the style of the system's input-source icon
/// ("FR", "US"). 23×18 pt template images at 1x and 2x; sources in `Artwork/`.
///
/// The PNGs are embedded rather than shipped as a SwiftPM resource bundle, so an app
/// packaged by hand (without copying `*.bundle` into Contents/Resources) still has them.
public enum SharedIcon {
    /// Outlined badge: the usual state.
    public static var standard: NSImage { image(one: standard1x, two: standard2x) }
    /// Black badge with white letters: an app in the group has something waiting.
    /// Not a template, so it stays black on light and dark menu bars alike.
    public static var active: NSImage {
        let filled = image(one: active1x, two: active2x)
        let result = NSImage(size: size, flipped: false) { bounds in
            // White under the badge shows through its cut-out letters; inset so no white edge shows.
            NSColor.white.set()
            NSBezierPath(roundedRect: bounds.insetBy(dx: 2.5, dy: 2.5), xRadius: 3, yRadius: 3).fill()
            filled.isTemplate = false
            filled.draw(in: bounds)
            return true
        }
        result.accessibilityDescription = "MP Consulting apps, something waiting"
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
    static let active1x = "iVBORw0KGgoAAAANSUhEUgAAABcAAAASCAYAAACw50UTAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAF6ADAAQAAAABAAAAEgAAAABNz3zjAAABe0lEQVQ4EbWUQStEURiGZyZ2lMKOxk7KAlmbf6BEtiz8APIfLGWl7Cey8R+sJBYkhWwkKbKUBRnPo3tuZ87MTWHeejrne79z3rlzzp0plTqocpJdpV6FGgwkvaKyQeMFDmEL7qBFsziv4OLf4n5zmjRG9Qa/DY33mWNerjqzsOCS+VlUB/8cz571LZxkXDB+QFjnaF6uJ2ahOcHcu7iPvAfmFZjMvDnGWCMU1xAyzPve4KZBi0gu2ovqfeafUe10HlznQ/TBOgSZVzE4fWNcMApx+G7m2Us1hLEEx0mjbHg7LWLewBV4vo56RfL8h9NmV2pkdS/jAvjE3dm8hzHWEYVn732cwgE0qSjcRcuwAq7ZgfRr+wC+clOwDdPQJDd6Ke1Uw/QS32EG0vBxvA0oUsNwA54hfWO86E1wbHfp2IUyL3+76hR+A/GH8hjVwdezZ+0lS+ilo3m5PLuO/fz9lH//40rPssqHrIEX2A9pH6tFHsmPf7ktu/5qfAEEsqaRQwjIxgAAAABJRU5ErkJggg=="
    static let active2x = "iVBORw0KGgoAAAANSUhEUgAAAC4AAAAkCAYAAAD2IghRAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAALqADAAQAAAABAAAAJAAAAAA76h6fAAADeklEQVRYCe2YO2hUQRSGN/H9iOITxCZEUqTwBWojggSEoGKjYKHCmsLGTkhjYSMIYhmxU4uACioqWlj4wkenjSKKCTYWEQkRXPGFr/+7zlmGy9x7d3Zld4sc+HfOnHNm5t+5556Z3VJpSpq7Ax01LDdLMf3CgNArdAmdwv+U35qsIowKt4V7wnehLpmtUUPCpPCnyWBN1oZDlPQo+qXQbMLp9eAAl5qkT1ETQnqSVvXhAqdcWSTvmNAqklnrwglumXJanqzBrbYPZ7HuluNHGxOHGxwTmW6K2r3CDK9v6n0pr11nudrd5shor8n+3vnIza1Of6P2rtP9Bg4rhC3CQt+R0uEGx5Mpe+mxDKF0OOgFzpT+MSOOsZ+EOYLJoBSbc8SMGS3nxVHhp2Bj0u0jG9tpitrVnp6l8riuZjllvy58zfHnuThwTgiHcoLWmM+I87gWmLGgvZDjz/P5w4jjtASfhSvCUgE5J3ByhgSO03AY8aQTigzYHsg2HrBTb+8E7CETVw3DPOm8N2e9QF/3zImavJdGPO0M9cndxQK7dCkQcFk28nOJ4Od5IDRo2uXG4nwajPCMMcTZmX1ubCglzLZfMXO9NWJUqhZC+uRKDHEmsgrDjnCTM3kn5YnrlM0Y2VYU/9aNWVk0Npb4ek1ob/ZFb3JSh9K1Vljn2WPU4wq2q+y2ooFJohcFpfxl9Y8IpMYxAbE0sSfyz5r9+VAuSivyReAOfoOOhMpxONFq+KD4p4u99Y0M5QrbB8FO2GfSXwkINnzE8IIig4LNM5JY8j/gcdMbY2P9lphqOUSvVZYpcLsLZqctZXZIx1ePcPPjOGcjdtYyQT2pwrxlgUcL8WQH1NqTkVoo5xWxx0XBIfqXTr3EbXfH3eKUMXsKzpTbQHR+bkSB06rKr4K4tJt8tpqOD73eTWB8jHDIVXOcDje7GCl7wTFp4g2LVuGYbLLtODO8iJyGmj3pUMvNMnL6YPhzs/qPlzK02Rxee0D6RiF0/6AahOSUjN+EPs+5SfoZ19/g2WPUW6Hgbhk5FPya2U463OAYlGFZ24mszwVumcKjHxP8Ae2gwykrLatfhrycaCPycPHflSrRkLJKRv7+avVuw6EnRDDPxuk2JFDymv0FWJO1M68CHXIWCXeRfmFA6BW6BL/+q9uw8HOwIowKDf/N3DCbqQkCO/AX4ic6o1r2g0wAAAAASUVORK5CYII="
}

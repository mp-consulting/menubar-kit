import AppKit

/// The shared menu bar icon: an "MP" badge in the style of the system's input-source icon
/// ("FR", "US"). 18 pt template images at 1x and 2x; sources in `Artwork/`.
///
/// The PNGs are embedded rather than shipped as a SwiftPM resource bundle, so an app
/// packaged by hand (without copying `*.bundle` into Contents/Resources) still has them.
public enum SharedIcon {
    /// Outlined badge: the usual state.
    public static var standard: NSImage { image(one: standard1x, two: standard2x) }
    /// Filled badge: an app in the group has something waiting.
    public static var active: NSImage { image(one: active1x, two: active2x) }

    static func image(one: String, two: String) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18))
        for encoded in [one, two] {
            if let data = Data(base64Encoded: encoded), let rep = NSBitmapImageRep(data: data) {
                rep.size = NSSize(width: 18, height: 18)
                image.addRepresentation(rep)
            }
        }
        image.isTemplate = true
        image.accessibilityDescription = "MP Consulting apps"
        return image
    }

    static let standard1x = "iVBORw0KGgoAAAANSUhEUgAAABIAAAASCAYAAABWzo5XAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAEqADAAQAAAABAAAAEgAAAAC5YZBvAAABJUlEQVQ4EeWTzyqFQRiHx9+jWLJQyuoodqIUKwvlCpTd3ICNK6GUlY1koVi4ASvFDShWSsqKhYXQiedhZppzNqdkxa+e877zzvzeb+bM94XwLzTFKU/gCZ678JjW6mmThTuI0IBuck0EPW3N3IkTEx0TfYznYBgmUz5LHAEVQW+RW/UpW2A+CGoFPmAJ9uAKzuAeZkCP60OvP2gAXr+yEIaIqylfJ76k3LADy7ALG6BHb2lknnVMYgOftgAX0CnNrbqYd5RrHuMcpmENTqE2bDK+hAjbUNRfsu+kh2CzI/D/WoR5yDokOYBbeIOi3OidikfJ2icZh+tcSPGBeFPV9Ogt8gojeP2jUKvJIF//WD1BHkFv0a+9kHa0md19L378ieD9a/oEjyND22DbWWEAAAAASUVORK5CYII="
    static let standard2x = "iVBORw0KGgoAAAANSUhEUgAAACQAAAAkCAYAAADhAJiYAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAJKADAAQAAAABAAAAJAAAAAAJxsHGAAAC6klEQVRYCe2WuYtUQRCHx4PFwMXII1jdwMwDFEE8csE/QFAXxEyMFANFBDFQAwM3WTDc0WjBQDNddTETRFTwCjwCbwVXRA3E+/uk+9G+6beOzAwavB/8qO6q6qp63dU902jUqHeg3oF/twNLST0M78IP8EeHNIaxjGnsLKZltH3ojsOdcHqwf0QasBP0s3h2CPAdeQLugZ+DLissZgK6G5NwL1wIuwVjGdPY5jCXOSsxgkXHW3Cg0qtzg7HNYS5zZuG5foNW38tiYnJzmMucRU/NiFbkAbgWHoLnoOe9Ha6CnvkrWEbq8xXjazgfDkHXRZrQfkxjvGcuNkD7aNxJCm+AWxh3ZzDM1V2EOWxDqV3uCw7rE120RXke25zgp7CntJm7Bd4iGTHIIAby6xdEQyLdyehTLugltt2BR5CxkU8zTlHOW9gM/KKYNRppQdp2JTaHc+EXWFXQHZ0SLGfsh3n8xo4wpzF+Ib4zcZ6TT1F+gltLxk3MZ8IHJX3V9DaG69C3b2WVUzsFvWHxWbgaLk4CbWHsgzmW6P409AOENyuLdgpy4WhYbRFiEbR57QeLagfrcHJnLOZa1YJYcZU96i8xeAY9tsNwM3Trm3ANzGEeSptZ2G9D0DV+XHr9meZhY+Wa+kZwP4rUZwW8CR9BE/hToL58y9SltJlPwlkwxW9N3e4OGaAJ90MLs6iD0IQWlYOXId5ML4U/Fc9zjqnubwq6z8IrcCO0kFNQOM7Bl/hMzjCVLm1qm7N/KmdszWC/jHwcxp0KcxYXI92hJxiWQJ9ztzsHr7iPm+9JN2Aufw/vxWBpQRdQWpBX+xichDug71CEz/xonAQ5jnwHr4b5Q6Tr3ob5VCI+I+ZuwTI0vhEWMtBi7b7CHOYyp/8GshhBa5N6I3pZlLHNYS5zVqIPywTU0ep9YzznbsFYxjS2OcxlzgK5N0SH/+ZPflEpA891GPrnyWb2izqhMYxlzMqewVaj3oF6B3q6Az8BXqTbx7z9WCAAAAAASUVORK5CYII="
    static let active1x = "iVBORw0KGgoAAAANSUhEUgAAABIAAAASCAYAAABWzo5XAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAEqADAAQAAAABAAAAEgAAAAC5YZBvAAABKElEQVQ4EeWTv2oCQRCHjyiChYVdsLKK4AsopMkLpNMmAYt0gpA8SZq8gJVCCvvY2IiFiJ0QUgUsAkkRUAtDhOT73d0uu0fCNVY68O382Zlxb2cNgqOQM75yACv4SUE5ylWNJwp8QlqD5L5qvGbqrqQlvMS2/B3MYAOvsT1Hr8E0Va0V8zl3RIrwBUocgmQMN1CFCyjBApSj2uBEC1KIVLhuWZ9iv4/Ox7ZUB0bQhgeQhLWmURSK1gaqBzrVFOqQlG8CGTf4V6NzEp7hES7BLbjHr0EXbsFK1lq+0cTVfU1Al23kCuMaypADK6aRpuDeUwv/DSo2MzJOUd648VVrxR3/B1EzWmk9BzP+98Se9r3x61f28iDpEx5Z3c2bck+VtP/9i6jRgckvBdltI819IFgAAAAASUVORK5CYII="
    static let active2x = "iVBORw0KGgoAAAANSUhEUgAAACQAAAAkCAYAAADhAJiYAAAAAXNSR0IArs4c6QAAADhlWElmTU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAJKADAAQAAAABAAAAJAAAAAAJxsHGAAACjElEQVRYCe2Xu2sUURSHo4ZgoSJqIfgqfBSKL0QEOyGQVgvBSjfgP2AlPiobtVIhhZaCqGBlJQrBRkUbFcFSWK18FYKCja/vW+8dj5PZ3QnZRIv5wS/ncc+958yZc2fJ0FCDpgNNB/5dB7aQ+gJ8CT/DnzOkZ3iWZ3p2bYwQOQG/w5kW0W2/Z5vDXD1hwCTsdtCg/ebqWZRVDzppv/PMWQnf62y+pm6FmbOYqeFQ2lH0+cH+gn492buRO8NaVmPMHpzb4Tt4OwckuRC5FVadYU5zH4N/wRsQn6IdVkdLaznuaog5l2IeBF9ZHcPxKcXlM5Tm7mA4K8i1QS+r93G8hStLCzdKdjSNPZ4cH5CX4V1oN27BiMrcsWL1dtyBfhHGmPfY8YHKHXIuYvwL7AVwHnxdWjOugzgz2VeWa3A4A+Vu+JTf4EZYBRNHOEO7oMmfxoWo1yloBRv2wyfwVdhsgYvgoeCLavHUwemNEnaqEnUKcuN42p279Ab7ITwILaoOHhFkZyzGW1uJOAOVAck5ilwN/QychjehHWjBx7AKztiptPAReQ26x4crXw5cU2FwZDuF+O3QfyLZz5A74Hr4A56HojzUv71//jpTR+BXGPNkvRNZt0MGt+BZeBI+h2dgeXBxFfAyXEqWl2IbXJXsrmI6BW3ilL3wDrSQw7AXlrB4oFdA1Vocan8G+qGVAvYh1/ULnsZ6kTt2yJuzuc8hXnH3+D0ZJMzdQSzoHp5Y0HLsK9DvUMZilPFsJDmGXAr9cRUboPuWadSEuafAT70frjz1cyXNae5KTOCdq0JyHnN2xQgrkzAHz7Y0lzl7wgCrns3X59nm6FsMMQV8r//Fv0FFRY3SdKDpwAA68AuPanbU/f08FwAAAABJRU5ErkJggg=="
}

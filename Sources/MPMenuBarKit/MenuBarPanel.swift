import AppKit
import SwiftUI

/// A menu bar style panel for SwiftUI content, opened under any rectangle.
///
/// `MenuBarExtra` cannot be opened from code, so a grouped app shows the same content here,
/// under the shared icon. It closes when it loses focus or on Escape, like a menu bar window.
@MainActor
public final class MenuBarPanel {
    private var panel: Panel?

    public init() {}

    public var isVisible: Bool { panel?.isVisible ?? false }

    /// Shows `content` with its top edge just under `anchor` (screen coordinates), centred on it.
    public func show(_ content: some View, below anchor: NSRect) {
        let host = NSHostingView(rootView: AnyView(content))
        let size = host.fittingSize

        let panel = self.panel ?? makePanel()
        let effect = panel.contentView as! NSVisualEffectView
        effect.subviews.forEach { $0.removeFromSuperview() }
        host.frame = NSRect(origin: .zero, size: size)
        host.autoresizingMask = [.width, .height]
        effect.addSubview(host)

        let screen = NSScreen.screens.first { $0.frame.intersects(anchor) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        var x = anchor.midX - size.width / 2
        x = min(max(x, visible.minX + 8), visible.maxX - size.width - 8)
        let top = anchor == .zero ? visible.maxY - 4 : min(anchor.minY, visible.maxY) - 4
        panel.setFrame(NSRect(x: x, y: top - size.height, width: size.width, height: size.height), display: true)

        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
    }

    public func close() {
        panel?.orderOut(nil)
    }

    private func makePanel() -> Panel {
        let panel = Panel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .popUpMenu
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]

        let effect = NSVisualEffectView()
        effect.material = .popover
        effect.state = .active
        effect.blendingMode = .behindWindow
        effect.wantsLayer = true
        effect.layer?.cornerRadius = 10
        effect.layer?.masksToBounds = true
        panel.contentView = effect

        self.panel = panel
        return panel
    }

    private final class Panel: NSPanel {
        override var canBecomeKey: Bool { true }
        override func resignKey() {
            super.resignKey()
            orderOut(nil)
        }
        override func cancelOperation(_ sender: Any?) {
            orderOut(nil)
        }
    }
}

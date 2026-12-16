import AppKit
import SwiftUI

/// A menu bar style panel for SwiftUI content, opened under any rectangle.
///
/// `MenuBarExtra` cannot be opened from code, so a grouped app shows the same content here,
/// under the shared icon. Like a menu, it closes on a click in another app or on Escape.
@MainActor
public final class MenuBarPanel {
    private var panel: Panel?
    private var clickMonitor: Any?

    public init() {}

    public var isVisible: Bool { panel?.isVisible ?? false }

    /// Shows `content` with its top edge just under `anchor` (screen coordinates), centred on it.
    public func show(_ content: some View, below anchor: NSRect) {
        let host = NSHostingView(rootView: AnyView(content))
        let size = host.fittingSize

        let panel = self.panel ?? makePanel()

        let screen = NSScreen.screens.first { $0.frame.intersects(anchor) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        var x = anchor.midX - size.width / 2
        x = min(max(x, visible.minX + 8), visible.maxX - size.width - 8)
        let top = anchor == .zero ? visible.maxY - 4 : min(anchor.minY, visible.maxY) - 4
        panel.setFrame(NSRect(x: x, y: top - size.height, width: size.width, height: size.height), display: true)

        // Size the panel first: the content then fills it exactly (autoresizing from zero would stretch it).
        let effect = panel.contentView as! NSVisualEffectView
        effect.subviews.forEach { $0.removeFromSuperview() }
        host.frame = effect.bounds
        host.autoresizingMask = [.width, .height]
        effect.addSubview(host)

        // Activation can be refused (macOS 14+); the panel still shows and takes clicks without it.
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
        panel.orderFrontRegardless()
        // Like a menu: a click in another app closes it.
        if clickMonitor == nil {
            clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                MainActor.assumeIsolated { self?.close() }
            }
        }
    }

    public func close() {
        panel?.orderOut(nil)
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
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

        panel.onClose = { [weak self] in self?.close() }
        self.panel = panel
        return panel
    }

    private final class Panel: NSPanel {
        override var canBecomeKey: Bool { true }
        var onClose: (() -> Void)?
        override func cancelOperation(_ sender: Any?) {
            onClose?()
        }
    }
}

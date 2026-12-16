import AppKit
import Observation

/// Puts several MP Consulting menu bar apps behind one shared icon.
///
/// Each app makes one `MenuBarGroup` at launch and calls ``start()``. While at least one other
/// member is running, ``hidesOwnIcon`` turns true: the app hides its own icon, and the first member
/// by `order` draws the shared one. Clicking it lists every member; choosing one calls that app's
/// `onOpen` with the shared icon's frame, so it can show its panel there (see ``MenuBarPanel``).
/// Right-clicking it lists the members' `actions` (Settings, Quit…), when any member has some.
///
/// Members talk through `DistributedNotificationCenter`: no helper process, nothing to install.
/// A member that crashes is dropped after ``GroupState/timeout`` and the next one takes over the icon.
@MainActor
@Observable
public final class MenuBarGroup {
    /// The app hides its own icon: grouping is on and another member is running.
    public private(set) var hidesOwnIcon = false

    /// Group this app with the others (stored per app; on by default).
    public var isEnabled: Bool {
        didSet {
            guard isEnabled != oldValue else { return }
            UserDefaults.standard.set(isEnabled, forKey: Self.enabledKey)
            if isEnabled {
                send(.query(from: state.me.id))
                send(.hello(state.me))
            } else {
                send(.bye(state.me.id))
                state = GroupState(me: state.me)
            }
            refresh()
        }
    }

    /// Everyone in the group, this app included (empty when not grouped).
    public var members: [MenuBarMember] { state.isGrouped ? state.members : [] }

    @ObservationIgnored private var state: GroupState
    @ObservationIgnored private let onOpen: (NSRect) -> Void
    @ObservationIgnored private let onAction: ((String) -> Void)?
    @ObservationIgnored private var statusItem: NSStatusItem?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let center = DistributedNotificationCenter.default()

    static let enabledKey = "MPMenuBarKit.grouped"
    static let heartbeat: TimeInterval = 4

    /// - Parameters:
    ///   - member: this app. Its `id` defaults to the bundle identifier in the usual case.
    ///   - onOpen: show this app's panel under the given rectangle (screen coordinates). The app is
    ///     not brought forward first: a panel that needs to be (`MenuBarPanel`) does it itself, and one
    ///     that acts on the frontmost app (a window grid) still sees the user's app there.
    ///   - onAction: run one of `member.actions`, chosen from the shared icon's right-click menu.
    public init(member: MenuBarMember, onOpen: @escaping (NSRect) -> Void, onAction: ((String) -> Void)? = nil) {
        state = GroupState(me: member)
        self.onOpen = onOpen
        self.onAction = onAction
        isEnabled = UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    /// Starts listening and announces this app. Call once, at launch.
    public func start() {
        guard observers.isEmpty else { return }
        observers.append(center.addObserver(forName: Message.name, object: nil, queue: .main) { [weak self] note in
            let message = Message(notification: note)
            MainActor.assumeIsolated { if let message { self?.receive(message) } }
        })
        observers.append(NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.stop() }
        })
        timer = Timer.scheduledTimer(withTimeInterval: Self.heartbeat, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        if isEnabled {
            send(.query(from: state.me.id))
            send(.hello(state.me))
        }
        refresh()
    }

    /// Leaves the group (sent automatically when the app quits).
    public func stop() {
        if isEnabled { send(.bye(state.me.id)) }
        timer?.invalidate()
        timer = nil
        observers.forEach { center.removeObserver($0); NotificationCenter.default.removeObserver($0) }
        observers = []
        removeStatusItem()
    }

    /// Updates this app's right-click commands (for example an "Update to…" that comes and goes).
    public func update(actions: [MenuBarAction]) {
        guard actions != (state.me.actions ?? []) else { return }
        state.updateMe { $0.actions = actions.isEmpty ? nil : actions }
        if isEnabled { send(.hello(state.me)) }
    }

    /// Updates this app's badge and problem in the shared menu.
    public func update(badge: Int, problem: String?) {
        guard badge != state.me.badge || problem != state.me.problem else { return }
        state.updateMe { $0.badge = badge; $0.problem = problem }
        if isEnabled { send(.hello(state.me)) }
        refresh()
    }

    // MARK: Messages

    private func receive(_ message: Message) {
        guard isEnabled else { return }
        switch message {
        case .hello(let member):
            state.heard(member, at: .now)
        case .query(let from):
            if from != state.me.id { send(.hello(state.me)) }
        case .bye(let id):
            state.left(id)
        case .open(let target, let anchor):
            guard target == state.me.id else { return }
            onOpen(NSRect(x: anchor.x, y: anchor.y, width: anchor.width, height: anchor.height))
        case .perform(let target, let action):
            guard target == state.me.id else { return }
            onAction?(action)
        }
        refresh()
    }

    private func tick() {
        guard isEnabled else { return }
        send(.hello(state.me))
        if state.prune(now: .now) { refresh() }
    }

    private func send(_ message: Message) {
        center.postNotificationName(
            Message.name, object: message.encoded,
            userInfo: Message.isSandboxed ? nil : message.userInfo, deliverImmediately: true)
    }

    // MARK: Shared icon

    private func refresh() {
        let hides = isEnabled && state.isGrouped
        if hides != hidesOwnIcon { hidesOwnIcon = hides }
        if isEnabled && state.isLeader { showStatusItem() } else { removeStatusItem() }
    }

    private func showStatusItem() {
        if statusItem == nil {
            let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
            item.button?.target = self
            item.button?.action = #selector(clicked)
            item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
            item.button?.imagePosition = .imageLeading
            item.button?.setAccessibilityLabel("MP Consulting apps")
            statusItem = item
        }
        let badge = state.totalBadge
        // The "MP" badge (SharedIcon, Artwork/); a dark pill with the count while an app has something waiting.
        statusItem?.button?.image = badge > 0 ? SharedIcon.active(count: badge, barHeight: statusItem?.button?.window?.frame.height) : SharedIcon.standard
        statusItem?.button?.title = ""
        statusItem?.button?.toolTip = state.hasProblem ? "An app needs attention" : nil
    }

    private func removeStatusItem() {
        if let statusItem { NSStatusBar.system.removeStatusItem(statusItem) }
        statusItem = nil
    }

    @objc private func clicked() {
        guard let statusItem else { return }
        let event = NSApp.currentEvent
        let secondary = event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true
        let menu = secondary && !state.membersWithActions.isEmpty ? actionsMenu() : membersMenu()
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    /// Left click: one row per app; choosing one opens its panel.
    private func membersMenu() -> NSMenu {
        let menu = NSMenu()
        for member in state.members {
            let item = NSMenuItem(title: member.name, action: #selector(choose(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = member.id
            item.image = NSImage(systemSymbolName: member.symbol, accessibilityDescription: nil)
            if member.badge > 0 { item.badge = NSMenuItemBadge(count: member.badge) }
            if let problem = member.problem, #available(macOS 14.4, *) { item.subtitle = problem }
            menu.addItem(item)
        }
        return menu
    }

    /// Right click: each app's own commands under its name, as its own icon's menu had them.
    private func actionsMenu() -> NSMenu {
        let menu = NSMenu()
        for (index, member) in state.membersWithActions.enumerated() {
            if index > 0 { menu.addItem(.separator()) }
            menu.addItem(.sectionHeader(title: member.name))
            for action in member.actions ?? [] {
                let item = NSMenuItem(title: action.title, action: #selector(perform(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = [member.id, action.id]
                menu.addItem(item)
            }
        }
        return menu
    }

    @objc private func perform(_ sender: NSMenuItem) {
        guard let pair = sender.representedObject as? [String], pair.count == 2 else { return }
        if pair[0] == state.me.id {
            onAction?(pair[1])
            return
        }
        if let app = NSRunningApplication.runningApplications(withBundleIdentifier: pair[0]).first {
            NSApp.yieldActivation(to: app)
        }
        send(.perform(target: pair[0], action: pair[1]))
    }

    @objc private func choose(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        let anchor = statusItem?.button?.window?.frame ?? .zero
        if id == state.me.id {
            onOpen(anchor)
            return
        }
        // macOS 14 only lets an app come forward when the active app hands over.
        if let app = NSRunningApplication.runningApplications(withBundleIdentifier: id).first {
            NSApp.yieldActivation(to: app)
        }
        send(.open(target: id, anchor: .init(
            x: anchor.origin.x, y: anchor.origin.y, width: anchor.width, height: anchor.height)))
    }
}

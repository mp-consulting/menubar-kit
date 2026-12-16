# menubar-kit

One menu bar icon for every MP Consulting menu bar app (Apple Mail MCP, Apple Calendar MCP,
WhatsApp MCP, Panes, Homeswift Wingman).

Each app stays its own process, with its own permissions and releases. While two or more are
running, they hide their own icons and the first one by `order` draws a shared icon. Clicking it
lists every app with its badge; choosing one opens that app's panel under the shared icon.

The apps talk through `DistributedNotificationCenter`: no helper app, nothing to install. If the
app drawing the icon quits or crashes, the next one takes over within a few seconds.

## Use

```swift
.package(url: "https://github.com/mp-consulting/menubar-kit.git", from: "0.3.2")
```

Link `MPMenuBarKit` (the group and a SwiftUI panel), or `MPMenuBarCore` (the group alone, AppKit only) in code
that must not load SwiftUI. Sandboxed apps (Mac App Store) can join: messages travel in a form the sandbox allows.

```swift
import MPMenuBarKit

let panel = MenuBarPanel()
let group = MenuBarGroup(
    member: MenuBarMember(id: Bundle.main.bundleIdentifier!, name: "Apple Mail MCP", symbol: "envelope", order: 10)
) { anchor in
    panel.show(MenuContent(model: model), below: anchor)
}
group.start()
group.update(badge: model.pending.count, problem: model.hasProblem ? "Needs attention" : nil)

// SwiftUI: hide the app's own icon while grouped.
MenuBarExtra(isInserted: Binding(get: { !group.hidesOwnIcon }, set: { _ in })) { … }
```

`group.isEnabled` (stored per app, on by default) lets the user keep an app's own icon.

An app whose own icon had a right-click menu (Settings, Quit…) passes `actions` in its `MenuBarMember` and an
`onAction` handler; right-clicking the shared icon lists every app's actions under its name. `onOpen` is called
without bringing the app forward first, so a panel that acts on the frontmost app (Panes' grid) still sees the
user's app there.

| App | `order` |
|---|---|
| Apple Mail MCP | 10 |
| Apple Calendar MCP | 20 |
| WhatsApp MCP | 30 |
| Panes | 40 |
| Homeswift Wingman | 50 |

## License

MIT

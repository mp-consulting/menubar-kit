# menubar-kit

One shared menu bar icon for the MP Consulting menu bar apps (Apple Mail MCP, Apple Calendar MCP, WhatsApp MCP,
Panes, Homeswift Wingman). A Swift package each app links; no helper process.

## Layout

Two products: `MPMenuBarCore` (everything below but `MenuBarPanel`; AppKit only) and `MPMenuBarKit` (re-exports the
core and adds the SwiftUI `MenuBarPanel`). Homeswift Wingman's AppKit bundle runs inside a Catalyst app and must not
load a second SwiftUI runtime, so it links the core alone.

| File | What it is |
|---|---|
| `GroupState` | Pure state: this app (`MenuBarMember`), the others it has heard from, the leader, badge totals, pruning |
| `Messages` | The wire format: `hello`, `query`, `bye`, `open`, `perform`, one JSON string under `payload` |
| `MenuBarGroup` | The app side: listens and posts on `DistributedNotificationCenter`, heartbeat, `hidesOwnIcon`, the shared `NSStatusItem`, its menu (left click) and the members' actions (right click) |
| `MenuBarPanel` | A menu-bar-style panel for SwiftUI content, opened under any rectangle (the shared icon's frame) |
| `SharedIcon` | The "MP" badge (template PNGs embedded as base64) and the dark pill with the count |
| `Artwork/` | The badge sources: SVG and PNG at 23×18 pt, 1x and 2x |

## Commands

```sh
swift build
swift test

# Try a change in an app before tagging: point the app at this checkout, then undo.
swift package --package-path ~/dev/apple-mail-mcp edit menubar-kit --path ~/dev/menubar-kit
swift package --package-path ~/dev/apple-mail-mcp unedit menubar-kit
```

## Rules

- **Every member computes the same answer from the same messages.** No election, no message that only one app may
  send: the leader is the first live member by `(order, id)`. Keep `GroupState` free of AppKit so it stays testable.
- **The wire format is shared by apps released apart.** An older app keeps running next to a newer one, so never
  change or remove a `Message` case or a `MenuBarMember` field: add new ones as optional, and bump the notification
  name (`…v1`) only for a change old members cannot ignore.
- **Sandboxed members (Wingman's App Store build).** macOS drops a distributed notification a sandboxed app posts with
  a `userInfo` ("thwarted by sandboxing"); one with only a string `object` goes through, and a sandboxed app receives
  both. So every message travels as the `object`, and also as `userInfo` (for members on 0.3.1 and older) when the
  sender is not sandboxed (`Message.isSandboxed`, from `APP_SANDBOX_CONTAINER_ID`).
- Members are taken to have quit after `GroupState.timeout` (12 s) without a `hello`; the heartbeat is 4 s.
- Alone, an app keeps its own icon: the group exists only with two or more members.
- The leader builds the shared menus, so a feature there only shows once the leader's kit has it: move every app to
  a new kit release together.
- **No resource bundles.** Apps are packaged by hand (`Scripts/build-app.sh`) without copying SwiftPM `*.bundle`
  folders, so `Bundle.module` would crash there. Embed small assets in code (see `SharedIcon`).
- Order of the apps (`MenuBarMember.order`): Apple Mail MCP 10, Apple Calendar MCP 20, WhatsApp MCP 30, Panes 40,
  Homeswift Wingman 50.
- **Conventional Commits.** Commit subjects and pull request titles are `type(scope): summary` in the imperative,
  lower case, no full stop, at most 72 characters. Types: `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `build`,
  `ci`, `chore`. The scope is optional and names the area (`group`, `panel`, `icon`, `wire`). A breaking change gets
  `!` after the type or scope and a `BREAKING CHANGE:` footer.
- **No Claude attribution in git.** Commit messages and pull request descriptions carry no `Co-Authored-By: Claude`
  trailer and no "Generated with Claude Code" line.

## Releases

Tag `X.Y.Z` on `main` and push the tag; apps depend on `from: "X.Y.Z"`. While below 1.0, a minor bump marks a
change to the public API (an app must change its code), a patch bump anything else.

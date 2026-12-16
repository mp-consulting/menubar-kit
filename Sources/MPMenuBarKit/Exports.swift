// The group, its messages and the shared icon live in MPMenuBarCore (AppKit only); this module adds the
// SwiftUI panel. Apps that must not load SwiftUI (a Catalyst app's AppKit bundle) link MPMenuBarCore alone.
@_exported import MPMenuBarCore

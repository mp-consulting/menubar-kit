import Foundation

/// One app taking part in the shared menu bar icon.
public struct MenuBarMember: Codable, Sendable, Equatable, Identifiable {
    /// The app's bundle identifier.
    public var id: String
    /// The name shown in the shared menu, e.g. "Apple Mail MCP".
    public var name: String
    /// SF Symbol shown next to the name.
    public var symbol: String
    /// Items waiting for the user (approvals and the like); shown as a badge.
    public var badge: Int
    /// Something is wrong and needs a look; shown as a subtitle.
    public var problem: String?
    /// Which app draws the shared icon: the lowest `order` running wins (ties go by `id`).
    public var order: Int
    /// Commands in the shared icon's right-click menu, such as Settings or Quit, for an app whose own
    /// icon had them. Optional, so members built before it still decode.
    public var actions: [MenuBarAction]?

    public init(
        id: String, name: String, symbol: String, badge: Int = 0, problem: String? = nil, order: Int = 100,
        actions: [MenuBarAction]? = nil
    ) {
        self.id = id
        self.name = name
        self.symbol = symbol
        self.badge = badge
        self.problem = problem
        self.order = order
        self.actions = actions
    }
}

/// A command a member offers in the shared icon's right-click menu.
public struct MenuBarAction: Codable, Sendable, Equatable, Identifiable {
    /// Passed back to the member's `onAction` when chosen.
    public var id: String
    public var title: String

    public init(id: String, title: String) {
        self.id = id
        self.title = title
    }
}

/// What one app knows about the group: the other members it has heard from, and when.
///
/// Every member computes the same answers from the same messages, so no election is needed:
/// the leader is simply the first live member by `(order, id)`.
public struct GroupState: Sendable {
    /// A member not heard from for this long is taken to have quit (or crashed).
    public static let timeout: TimeInterval = 12

    public private(set) var me: MenuBarMember
    private var others: [String: (member: MenuBarMember, seen: Date)] = [:]

    public init(me: MenuBarMember) {
        self.me = me
    }

    public mutating func updateMe(_ change: (inout MenuBarMember) -> Void) {
        change(&me)
    }

    /// A `hello` from another member.
    public mutating func heard(_ member: MenuBarMember, at date: Date) {
        guard member.id != me.id else { return }
        others[member.id] = (member, date)
    }

    /// A `bye` from another member.
    public mutating func left(_ id: String) {
        others[id] = nil
    }

    /// Drops members that stopped answering. Returns whether anything changed.
    @discardableResult
    public mutating func prune(now: Date) -> Bool {
        let before = others.count
        others = others.filter { now.timeIntervalSince($0.value.seen) < Self.timeout }
        return others.count != before
    }

    /// Everyone in the group, this app included, in menu order.
    public var members: [MenuBarMember] {
        ([me] + others.values.map(\.member)).sorted { ($0.order, $0.id) < ($1.order, $1.id) }
    }

    /// The group only exists with two or more apps: alone, an app keeps its own icon.
    public var isGrouped: Bool { !others.isEmpty }

    /// This app draws the shared icon.
    public var isLeader: Bool { isGrouped && members.first?.id == me.id }

    /// Total of every member's badge, for the shared icon.
    public var totalBadge: Int { members.reduce(0) { $0 + $1.badge } }

    public var hasProblem: Bool { members.contains { $0.problem != nil } }

    /// Members with right-click commands, in menu order.
    public var membersWithActions: [MenuBarMember] { members.filter { !($0.actions ?? []).isEmpty } }
}

import Foundation

/// The messages members send each other with `DistributedNotificationCenter`.
///
/// Each one is a single JSON string: distributed notifications only pass property-list values, and one
/// string keeps the format easy to version. It travels as the notification's `object`, which a sandboxed
/// app may send (it may not send a `userInfo`), and also under `payload` in `userInfo` from apps that
/// aren't sandboxed, which is where members on kit 0.3.1 and older read it.
enum Message: Codable, Equatable {
    /// "I'm here" (on start, on every change, and as a heartbeat).
    case hello(MenuBarMember)
    /// "Everyone say hello" (on start, to learn who is already running).
    case query(from: String)
    /// "I'm leaving the group" (on quit, or when grouping is turned off).
    case bye(String)
    /// From the leader: "open your panel under this rectangle" (screen coordinates).
    case open(target: String, anchor: Anchor)
    /// From the leader: "run this command from your `actions`". Members built before it ignore it.
    case perform(target: String, action: String)

    struct Anchor: Codable, Equatable {
        var x, y, width, height: Double
    }

    static let name = Notification.Name("consulting.mp.menubar-kit.v1")

    var encoded: String {
        let data = (try? JSONEncoder().encode(self)) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    var userInfo: [String: String] { ["payload": encoded] }

    init?(encoded: String) {
        guard let message = try? JSONDecoder().decode(Message.self, from: Data(encoded.utf8)) else { return nil }
        self = message
    }

    init?(userInfo: [AnyHashable: Any]?) {
        guard let string = userInfo?["payload"] as? String else { return nil }
        self.init(encoded: string)
    }

    /// Reads a received notification: `userInfo` first, else the `object` (a sandboxed sender, or a
    /// sandboxed receiver, which gets no `userInfo`).
    init?(notification: Notification) {
        if let message = Message(userInfo: notification.userInfo) {
            self = message
        } else if let string = notification.object as? String, let message = Message(encoded: string) {
            self = message
        } else {
            return nil
        }
    }

    /// A sandboxed app may post a distributed notification only without a `userInfo`.
    static let isSandboxed = ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil
}

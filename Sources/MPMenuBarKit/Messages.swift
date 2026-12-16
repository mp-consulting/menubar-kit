import Foundation

/// The messages members send each other with `DistributedNotificationCenter`.
///
/// Each one carries a single JSON string under `payload`: distributed notifications only
/// pass property-list values, and one string keeps the format easy to version.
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

    var userInfo: [String: String] {
        let data = (try? JSONEncoder().encode(self)) ?? Data()
        return ["payload": String(decoding: data, as: UTF8.self)]
    }

    init?(userInfo: [AnyHashable: Any]?) {
        guard let string = userInfo?["payload"] as? String,
              let message = try? JSONDecoder().decode(Message.self, from: Data(string.utf8))
        else { return nil }
        self = message
    }
}

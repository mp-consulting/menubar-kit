import AppKit
import Foundation
@testable import MPMenuBarCore
import Testing

struct GroupStateTests {
    let mail = MenuBarMember(id: "consulting.mp.mail", name: "Mail", symbol: "envelope", order: 10)
    let calendar = MenuBarMember(id: "consulting.mp.calendar", name: "Calendar", symbol: "calendar", order: 20)
    let start = Date(timeIntervalSince1970: 1_000)

    @Test func aloneKeepsOwnIcon() {
        let state = GroupState(me: mail)
        #expect(!state.isGrouped)
        #expect(!state.isLeader)
    }

    @Test func lowestOrderLeads() {
        var asCalendar = GroupState(me: calendar)
        asCalendar.heard(mail, at: start)
        #expect(asCalendar.isGrouped)
        #expect(!asCalendar.isLeader)
        #expect(asCalendar.members.map(\.id) == [mail.id, calendar.id])

        var asMail = GroupState(me: mail)
        asMail.heard(calendar, at: start)
        #expect(asMail.isLeader)
    }

    @Test func tiesGoById() {
        var other = calendar
        other.order = mail.order
        var state = GroupState(me: other)
        state.heard(mail, at: start)
        #expect(state.isLeader == (other.id < mail.id))
    }

    @Test func leaderLeavingHandsOver() {
        var state = GroupState(me: calendar)
        var whatsapp = calendar
        whatsapp.id = "consulting.mp.whatsapp"
        whatsapp.order = 30
        state.heard(mail, at: start)
        state.heard(whatsapp, at: start)
        #expect(!state.isLeader)
        state.left(mail.id)
        #expect(state.isLeader)
    }

    @Test func silentMembersArePruned() {
        var state = GroupState(me: calendar)
        state.heard(mail, at: start)
        let early = state.prune(now: start.addingTimeInterval(GroupState.timeout - 1))
        #expect(!early)
        let late = state.prune(now: start.addingTimeInterval(GroupState.timeout + 1))
        #expect(late)
        #expect(!state.isGrouped)
    }

    @Test func ignoresOwnEcho() {
        var state = GroupState(me: mail)
        state.heard(mail, at: start)
        #expect(!state.isGrouped)
    }

    @Test func sandboxedSendersAreReadFromTheObject() {
        let message = Message.perform(target: mail.id, action: "quit")
        let fromSandbox = Notification(name: Message.name, object: message.encoded, userInfo: nil)
        #expect(Message(notification: fromSandbox) == message)
        let fromOlderMember = Notification(name: Message.name, object: nil, userInfo: message.userInfo)
        #expect(Message(notification: fromOlderMember) == message)
        #expect(Message(notification: Notification(name: Message.name, object: "junk", userInfo: nil)) == nil)
    }

    @Test func olderMembersStillDecode() {
        // A hello from a member built before `actions` existed.
        let old = #"{"hello":{"_0":{"id":"a","name":"A","symbol":"star","badge":0,"order":5}}}"#
        #expect(Message(userInfo: ["payload": old]) == .hello(MenuBarMember(id: "a", name: "A", symbol: "star", order: 5)))
    }

    @Test func onlyMembersWithActionsAreListed() {
        var state = GroupState(me: mail)
        var panes = MenuBarMember(id: "consulting.mp.panes", name: "Panes", symbol: "square", order: 40)
        state.heard(panes, at: start)
        #expect(state.membersWithActions.isEmpty)
        panes.actions = [.init(id: "settings", title: "Settings…")]
        state.heard(panes, at: start)
        #expect(state.membersWithActions.map(\.id) == [panes.id])
    }

    @Test func badgesAddUp() {
        var state = GroupState(me: mail)
        state.updateMe { $0.badge = 2 }
        var busy = calendar
        busy.badge = 3
        busy.problem = "No Calendar access"
        state.heard(busy, at: start)
        #expect(state.totalBadge == 5)
        #expect(state.hasProblem)
    }

    @Test func messagesRoundTrip() {
        let messages: [Message] = [
            .hello(mail), .query(from: mail.id), .bye(mail.id),
            .open(target: mail.id, anchor: .init(x: 1, y: 2, width: 3, height: 4)),
            .perform(target: mail.id, action: "quit"),
            .hello(MenuBarMember(id: "p", name: "Panes", symbol: "square", actions: [.init(id: "quit", title: "Quit Panes")])),
        ]
        for message in messages {
            #expect(Message(userInfo: message.userInfo) == message)
        }
        #expect(Message(userInfo: ["payload": "nonsense"]) == nil)
    }
}

@MainActor
struct SharedIconTests {
    @Test func standardIsTemplate() {
        let image = SharedIcon.standard
        #expect(image.isTemplate)
        #expect(image.size == NSSize(width: 23, height: 18))
        #expect(image.representations.map(\.pixelsWide).sorted() == [23, 46])
    }

    @Test func activeIsDarkPillWithWhiteContent() throws {
        let image = SharedIcon.active(count: 3)
        #expect(!image.isTemplate)
        #expect(image.size.height >= 19)
        #expect(SharedIcon.active(count: 128).size.width > image.size.width)
        #expect(SharedIcon.active(count: 3, barHeight: 37).size.height == 31)
        let tiff = try #require(image.tiffRepresentation)
        let rep = try #require(NSBitmapImageRep(data: tiff))
        let colors = (0..<rep.pixelsHigh).flatMap { y in (0..<rep.pixelsWide).compactMap { rep.colorAt(x: $0, y: y) } }
            .filter { $0.alphaComponent > 0.85 }.map { $0.usingColorSpace(.deviceRGB)!.brightnessComponent }
        #expect(colors.contains { $0 < 0.15 })
        #expect(colors.contains { $0 > 0.9 })
    }
}

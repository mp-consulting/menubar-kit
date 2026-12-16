import AppKit
import Foundation
@testable import MPMenuBarKit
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

    @Test func activeIsBlackWithWhiteLetters() throws {
        let image = SharedIcon.active
        #expect(!image.isTemplate)
        #expect(image.size == NSSize(width: 23, height: 18))
        let tiff = try #require(image.tiffRepresentation)
        let rep = try #require(NSBitmapImageRep(data: tiff))
        // Corner: outside the badge. Edge of the box: black. Somewhere inside the letters: white.
        let corner = try #require(rep.colorAt(x: 0, y: 0))
        #expect(corner.alphaComponent < 0.1)
        let colors = (0..<rep.pixelsHigh).flatMap { y in (0..<rep.pixelsWide).compactMap { rep.colorAt(x: $0, y: y) } }
            .filter { $0.alphaComponent > 0.9 }.map { $0.usingColorSpace(.deviceRGB)!.brightnessComponent }
        #expect(colors.contains { $0 < 0.1 })
        #expect(colors.contains { $0 > 0.9 })
    }
}

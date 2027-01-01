import Byte
import Cardinal
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Limit Tests` {

    @Test(
        .tags(
            .`section 4.5.3.1`,
            .`section 4.5.3.1.1`,
            .`section 4.5.3.1.2`,
            .`section 4.5.3.1.3`,
            .`section 4.5.3.1.4`,
            .`section 4.5.3.1.5`,
            .`section 4.5.3.1.6`,
            .`section 4.5.3.1.7`,
            .`section 4.5.3.1.8`
        )
    )
    func `the limits are those of section 4.5.3`() {
        #expect(IETF.RFC.`5321`.Limit.localPart.rawValue == 64)
        #expect(IETF.RFC.`5321`.Limit.domain.rawValue == 255)
        #expect(IETF.RFC.`5321`.Limit.path.rawValue == 256)
        #expect(IETF.RFC.`5321`.Limit.commandLine.rawValue == 512)
        #expect(IETF.RFC.`5321`.Limit.replyLine.rawValue == 512)
        #expect(IETF.RFC.`5321`.Limit.textLine.rawValue == 1000)
        #expect(IETF.RFC.`5321`.Limit.content.rawValue == 65_536)
        #expect(IETF.RFC.`5321`.Limit.recipients.rawValue == 100)
    }

    @Test(.tags(.`section 6.3`))
    func `a message loops above 100 Received fields`() {
        #expect(IETF.RFC.`5321`.Limit.received.allows(100))
        #expect(!IETF.RFC.`5321`.Limit.received.allows(101))
    }

    @Test(.tags(.`section 4.5.3.1`))
    func `a limit allows a byte count up to its value, and none above a negative value`() {
        #expect(IETF.RFC.`5321`.Limit.path.allows(Cardinal(UInt(256))))
        #expect(!IETF.RFC.`5321`.Limit.path.allows(Cardinal(UInt(257))))
        #expect(!IETF.RFC.`5321`.Limit(rawValue: -1).allows(Cardinal(UInt(1))))
    }

    @Test(.tags(.`section 4.5.3.2.1`, .`section 4.5.3.2.3`, .`section 4.5.3.2.4`, .`section 4.5.3.2.5`, .`section 4.5.3.2.6`, .`section 4.5.3.2.7`))
    func `the timeouts are those of section 4.5.3`() {
        let seconds = IETF.RFC.`5321`.Timeout.allCases.map(\.duration.components.seconds)

        #expect(seconds == [300, 300, 300, 120, 180, 600, 300])
    }

    @Test(.tags(.`section 4.5.3.1.1`, .`section 4.5.3.1.3`))
    func `a path holds 256 octets and no more`() throws {
        let local = String(repeating: "a", count: 64)
        let label = String(repeating: "b", count: 63)
        let fits = "<\(local)@\(label).\(label).\(String(repeating: "c", count: 61))>"
        let over = "<\(local)@\(label).\(label).\(String(repeating: "c", count: 62))>"
        #expect(fits.utf8.count == 256)
        _ = try IETF.RFC.`5321`.Path.Reverse(ascii: fits.wire)
        #expect(throws: IETF.RFC.`5321`.Path.Error.tooLong(257)) {
            try IETF.RFC.`5321`.Path.Reverse(ascii: over.wire)
        }
        #expect(throws: IETF.RFC.`5321`.Mailbox.Error.tooLong(255)) {
            try IETF.RFC.`5321`.Mailbox(String(over.dropFirst().dropLast()))
        }
        #expect(throws: IETF.RFC.`5321`.Mailbox.Error.invalidLocalPart(.tooLong(65))) {
            try IETF.RFC.`5321`.Mailbox("a\(local)@b.com")
        }
    }

    @Test(.tags(.`section 2.2.3`, .`section 4.5.3.1`, .`section 4.5.3.1.4`))
    func `a command line holds 512 octets, or the limit an extension gives, and no more`() throws {
        let fits = "NOOP \(String(repeating: "a", count: 505))\r\n"
        let over = "NOOP \(String(repeating: "a", count: 506))\r\n"
        let wider = IETF.RFC.`5321`.Limit(rawValue: 513)
        #expect(try String(wire: [Byte](IETF.RFC.`5321`.Command(ascii: fits.wire))) == fits)
        #expect(throws: IETF.RFC.`5321`.Command.Error.tooLong(513)) {
            try IETF.RFC.`5321`.Command(ascii: over.wire)
        }

        let command = try IETF.RFC.`5321`.Command(ascii: over.wire, limit: wider)
        #expect(try [Byte](command, limit: wider) == over.wire)
        #expect(throws: IETF.RFC.`5321`.Command.Error.tooLong(513)) { try [Byte](command) }
    }

    @Test(.tags(.`section 4.5.3.1.5`))
    func `a reply line holds 512 octets and no more`() throws {
        let text = String(repeating: "a", count: 506)
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append("250 \(text)\r\n".wire)
        #expect(try stream.next() == .init(.completed, .init(text)))

        #expect(throws: IETF.RFC.`5321`.Reply.Text.Error.tooLong(507)) {
            try IETF.RFC.`5321`.Reply.Text("\(text)a")
        }
        stream.append("250 \(text)a\r".wire)
        #expect(throws: IETF.RFC.`5321`.Reply.Error.lineTooLong) { try stream.next() }
    }

    @Test(.tags(.`section 4.5.3.1.6`))
    func `a text line holds 1000 octets without its added dot and no more`() throws {
        let fits = ".\(String(repeating: "a", count: 997))\r\n"
        var writer = IETF.RFC.`5321`.Content.Writer()
        var written: [Byte] = []
        try writer.write(fits.wire, into: &written)
        try writer.finish(into: &written)
        #expect(String(wire: written) == ".\(fits).\r\n")

        var reader = IETF.RFC.`5321`.Content.Reader()
        var read: [Byte] = []
        #expect(try reader.read(written, into: &read)?.isEmpty == true)
        #expect(String(wire: read) == fits)

        #expect(throws: IETF.RFC.`5321`.Content.Error.lineTooLong) {
            try writer.write("a\(fits)".wire, into: &written)
        }
        #expect(throws: IETF.RFC.`5321`.Content.Error.lineTooLong) {
            _ = try reader.read("a\(fits)".wire, into: &read)
        }
    }

    @Test(arguments: [0, -1, Int.min])
    func `a limit of zero or below lets no line through`(_ rawValue: Int) {
        var commands = IETF.RFC.`5321`.Command.Stream(limit: .init(rawValue: rawValue))
        commands.append("DATA\r\n".wire)
        #expect(throws: IETF.RFC.`5321`.Command.Error.tooLong(1)) { try commands.next() }

        var replies = IETF.RFC.`5321`.Reply.Stream(limit: .init(rawValue: rawValue))
        replies.append("250 a\r\n".wire)
        #expect(throws: IETF.RFC.`5321`.Reply.Error.lineTooLong) { try replies.next() }
    }
}

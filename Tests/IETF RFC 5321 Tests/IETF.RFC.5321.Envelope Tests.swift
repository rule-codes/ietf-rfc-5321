import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Envelope Tests` {

    private func forward(_ text: String) throws -> IETF.RFC.`5321`.Envelope.Recipient {
        .init(try IETF.RFC.`5321`.Path.Forward(ascii: [Byte](utf8: text)))
    }

    private func mailbox(_ text: String) throws -> IETF.RFC.`5321`.Mailbox {
        try IETF.RFC.`5321`.Mailbox(ascii: [Byte](utf8: text))
    }

    private func envelope(_ from: String, _ to: [String]) throws -> IETF.RFC.`5321`.Envelope {
        try .init(from: .init(ascii: [Byte](utf8: from)), to: try to.map(forward))
    }

    @Test(.tags(.`section 2.3.1`))
    func `an envelope holds a reverse-path and at least one forward-path`() throws {
        let envelope = try envelope("<Smith@bar.com>", ["<Jones@foo.com>", "<Brown@foo.com>"])

        #expect(envelope.forwardPaths.map(\.description) == ["<Jones@foo.com>", "<Brown@foo.com>"])
        #expect(throws: IETF.RFC.`5321`.Envelope.Error.noRecipients) {
            try IETF.RFC.`5321`.Envelope(from: .null, to: [])
        }
    }

    @Test(.tags(.`section 3.9`, .`section 3.9.1`, .`section 3.9.2`))
    func `an alias changes the recipients only`() throws {
        let envelope = try envelope("<Smith@bar.com>", ["<staff@foo.com>", "<Brown@foo.com>"])
        let expanded = try envelope.expanding(
            alias: try forward("<staff@foo.com>").path,
            into: [try forward("<Jones@foo.com>"), try forward("<Green@foo.com>")]
        )

        #expect(expanded.reversePath == envelope.reversePath)
        #expect(expanded.forwardPaths.map(\.description) == ["<Jones@foo.com>", "<Green@foo.com>", "<Brown@foo.com>"])
    }

    @Test(.tags(.`section 3.9`, .`section 3.9.1`, .`section 3.9.2`))
    func `a list answers to its administrator`() throws {
        let envelope = try envelope("<Smith@bar.com>", ["<list@foo.com>"])
        let expanded = try envelope.expanding(
            listInto: [try forward("<Jones@foo.com>")],
            administrator: try mailbox("owner-list@foo.com")
        )

        #expect(expanded.reversePath.description == "<owner-list@foo.com>")
        #expect(expanded.forwardPaths.map(\.description) == ["<Jones@foo.com>"])
    }

    @Test(.tags(.`section 3.6.1`, .`section F.2`, .`section C`, .`section 3.6.3`, .`section 4.5.5`, .`section 6.1`))
    func `a notification goes to the reverse-path without its source route`() throws {
        let failed = try envelope("<@a,@b:user@d>", ["<Jones@foo.com>"])
        let notification = try #require(failed.notification)

        #expect(notification.reversePath == .null)
        #expect(notification.forwardPaths.map(\.description) == ["<user@d>"])
        #expect(notification.notification == nil)
    }

    @Test(.tags(.`section 4.5.3.1.8`))
    func `more than a hundred recipients are divided in order`() throws {
        let envelope = try envelope("<Smith@bar.com>", (0..<201).map { "<r\($0)@foo.com>" })
        let parts = try envelope.divided()

        #expect(parts.map(\.recipients.count) == [100, 100, 1])
        #expect(parts.flatMap(\.recipients) == envelope.recipients)
        #expect(parts.allSatisfy { $0.reversePath == envelope.reversePath })
    }

    @Test(.tags(.`section 4.5.3.1.8`), arguments: [0, -1])
    func `a limit that lets no recipient through is refused, and no recipient is lost`(_ limit: Int) throws {
        let envelope = try envelope("<Smith@bar.com>", ["<Jones@foo.com>"])

        #expect(throws: IETF.RFC.`5321`.Envelope.Error.noRecipients) { try envelope.divided(by: .init(rawValue: limit)) }
        #expect(try envelope.divided(by: .init(rawValue: 1)) == [envelope])
    }
}

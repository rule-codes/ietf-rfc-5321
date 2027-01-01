import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Session Tests` {

    private func command(_ line: String) throws -> IETF.RFC.`5321`.Command {
        try .init(ascii: [Byte](utf8: line + "\r\n"))
    }

    private func session(_ lines: [String]) throws -> IETF.RFC.`5321`.Session {
        var session = IETF.RFC.`5321`.Session()
        for line in lines { try session.accept(try command(line)) }
        return session
    }

    @Test(
        .tags(
            .`section 2.3.6`,
            .`section 3.3`,
            .`section 4.1.1.2`,
            .`rule mail`,
            .`section 4.1.1.3`,
            .`rule rcpt`,
            .`section 4.1.1.4`,
            .`rule data`,
            .`section 4.1.4`,
            .`section D`,
            .`section D.1`,
            .`section D.2`,
            .`section D.4`
        )
    )
    func `the transaction of appendix D.1 ends in an envelope`() throws {
        var session = try session([
            "EHLO bar.com", "MAIL FROM:<Smith@bar.com>", "RCPT TO:<Jones@foo.com>", "RCPT TO:<Brown@foo.com>", "DATA",
        ])
        #expect(session.isReceivingData)
        #expect(!session.allows(try command("NOOP")))

        let envelope = try session.endData()

        #expect(envelope.reversePath.description == "<Smith@bar.com>")
        #expect(envelope.forwardPaths.map(\.description) == ["<Jones@foo.com>", "<Brown@foo.com>"])
        #expect(session.reversePath == nil)
        #expect(session.recipients.isEmpty)
        #expect(session.allows(try command("MAIL FROM:<Smith@bar.com>")))
    }

    @Test(
        .tags(.`section 3.3`, .`section 4.1.4`),
        arguments: [
            ([String](), "MAIL FROM:<Smith@bar.com>"),
            (["EHLO bar.com"], "RCPT TO:<Jones@foo.com>"),
            (["EHLO bar.com"], "DATA"),
            (["EHLO bar.com", "MAIL FROM:<Smith@bar.com>"], "DATA"),
            (["EHLO bar.com", "MAIL FROM:<Smith@bar.com>"], "MAIL FROM:<Smith@bar.com>"),
            (["QUIT"], "NOOP"),
        ]
    )
    func `a command out of order is answered 503 and changes nothing`(before: [String], refused: String) throws {
        var session = try session(before)
        let held = session

        #expect(throws: IETF.RFC.`5321`.Session.Error.badSequence) {
            try session.accept(try command(refused))
        }
        #expect(session == held)
        #expect(IETF.RFC.`5321`.Session.Error.badSequence.code == .badSequence)
    }

    @Test(
        .tags(.`section 4.1.1.5`, .`rule rset`, .`section 4.1.1.7`, .`rule expn`, .`section 4.1.1.8`, .`rule help`, .`section 4.1.4`),
        arguments: ["NOOP", "HELP", "EXPN list", "VRFY Smith", "RSET"]
    )
    func `some commands are allowed at any time`(line: String) throws {
        #expect(try session([]).allows(try command(line)))
    }

    @Test(
        .tags(.`section 2.3.6`, .`section 3.8`, .`section 4.1.1.1`, .`section F.3`, .`section 4.1.1.5`, .`rule rset`, .`section 4.1.1.10`, .`rule quit`, .`section 4.1.4`),
        arguments: ["RSET", "EHLO bar.com", "QUIT"]
    )
    func `RSET, a new EHLO and QUIT end the transaction`(line: String) throws {
        let session = try session(["EHLO bar.com", "MAIL FROM:<Smith@bar.com>", "RCPT TO:<Jones@foo.com>", line])

        #expect(session.reversePath == nil)
        #expect(session.recipients.isEmpty)
        #expect(session.isClosed == (line == "QUIT"))
    }

    @Test(.tags(.`section 4.1.1.6`, .`rule vrfy`, .`section 4.1.1.9`, .`rule noop`))
    func `the end of data without data is out of order, and a question changes nothing`() throws {
        var session = IETF.RFC.`5321`.Session()
        #expect(throws: IETF.RFC.`5321`.Session.Error.badSequence) { try session.endData() }

        try session.accept(.ehlo(try .init("bar.com")))
        try session.accept(.mail(from: .null))
        let before = session
        try session.accept(.noop(nil))
        try session.accept(.vrfy(try .init("Smith")))
        #expect(session == before)
    }
}

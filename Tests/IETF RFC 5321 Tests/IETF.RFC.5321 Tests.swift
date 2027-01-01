import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321 Tests` {

    static let opening = [
        "S: 220 foo.com Simple Mail Transfer Service Ready",
        "C: EHLO bar.com",
        "S: 250-foo.com greets bar.com",
        "S: 250-8BITMIME",
        "S: 250-SIZE",
        "S: 250-DSN",
        "S: 250 HELP",
    ]

    static let letter = [
        "C: DATA",
        "S: 354 Start mail input; end with <CRLF>.<CRLF>",
        "L: Blah blah blah...",
        "L: ...etc. etc. etc.",
        "L: .",
        "S: 250 OK",
    ]

    static let closing = [
        "C: QUIT",
        "S: 221 foo.com Service closing transmission channel",
    ]

    static let scenarios: [[String]] = [
        opening + [
            "C: MAIL FROM:<Smith@bar.com>", "S: 250 OK",
            "C: RCPT TO:<Jones@foo.com>", "S: 250 OK",
            "C: RCPT TO:<Green@foo.com>", "S: 550 No such user here",
            "C: RCPT TO:<Brown@foo.com>", "S: 250 OK",
        ] + letter + closing,
        opening + [
            "C: MAIL FROM:<Smith@bar.com>", "S: 250 OK",
            "C: RCPT TO:<Jones@foo.com>", "S: 250 OK",
            "C: RCPT TO:<Green@foo.com>", "S: 550 No such user here",
            "C: RSET", "S: 250 OK",
        ] + closing,
        opening + [
            "C: MAIL FROM:<JQP@bar.com>", "S: 250 OK",
            "C: RCPT TO:<Jones@XYZ.COM>", "S: 250 OK",
        ] + letter + closing,
        opening + [
            "C: VRFY Crispin", "S: 250 Mark Crispin <Admin.MRC@foo.com>",
            "C: MAIL FROM:<EAK@bar.com>", "S: 250 OK",
            "C: RCPT TO:<Admin.MRC@foo.com>", "S: 250 OK",
        ] + letter + closing,
    ]

    @Test(.tags(.`section D`, .`section D.1`, .`section D.2`, .`section D.4`, .`section D.3`), arguments: scenarios)
    func `a scenario of appendix D is read and written as the same bytes`(scenario: [String]) throws {
        func lines(_ side: String) -> [String] {
            scenario.filter { $0.hasPrefix(side) }.map { "\($0.dropFirst(3))\r\n" }
        }

        for line in lines("C") {
            #expect(try String(wire: [Byte](IETF.RFC.`5321`.Command(ascii: line.wire))) == line)
        }

        let answers = lines("S").joined().wire
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append(answers)
        var written: [Byte] = []
        while let reply = try stream.next() { written += [Byte](reply) }
        #expect(written == answers)

        let sent = lines("L").joined().wire
        guard !sent.isEmpty else { return }
        var reader = IETF.RFC.`5321`.Content.Reader()
        var letter: [Byte] = []
        #expect(try reader.read(sent, into: &letter)?.isEmpty == true)
        #expect(String(wire: letter) == "Blah blah blah...\r\n..etc. etc. etc.\r\n")
        var writer = IETF.RFC.`5321`.Content.Writer()
        var output: [Byte] = []
        try writer.write(letter, into: &output)
        try writer.finish(into: &output)
        #expect(output == sent)
    }
}

extension `IETF.RFC.5321 Tests` {

    @Test
    func `general address literals that differ in the case of the tag are one in a set`() throws {
        let literals: Set<IETF.RFC.`5321`.Host.Literal.General> = [
            try .init(tag: "X-Tag", content: "a"),
            try .init(tag: "x-tag", content: "a"),
            try .init(tag: "x-tag", content: "b"),
        ]

        #expect(literals.count == 2)
    }
}

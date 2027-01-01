import Byte
import IETF_RFC_1123
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Command Tests` {

    @Test(
        .tags(
            .`section 2.2.1`,
            .`section 2.3.7`,
            .`section 3.3`,
            .`section 3.5.1`,
            .`section 3.5.2`,
            .`section 3.6.3`,
            .`section 4.5.5`,
            .`section 6.1`,
            .`section 4.1.1`,
            .`section 4.1.1.1`,
            .`section F.3`,
            .`section 4.1.1.2`,
            .`rule mail`,
            .`section 4.1.1.3`,
            .`rule rcpt`,
            .`section 4.1.1.4`,
            .`rule data`,
            .`section 4.1.1.5`,
            .`rule rset`,
            .`section 4.1.1.6`,
            .`rule vrfy`,
            .`section 4.1.1.7`,
            .`rule expn`,
            .`section 4.1.1.8`,
            .`rule help`,
            .`section 4.1.1.9`,
            .`rule noop`,
            .`section 4.1.1.10`,
            .`rule quit`,
            .`section 4.1.2`,
            .`section 4.5.1`,
            .`rule ehlo`,
            .`rule helo`,
            .`rule Mail-parameters`,
            .`rule Rcpt-parameters`,
            .`rule String`
        ),
        arguments: [
            "EHLO bar.com", "EHLO [192.0.2.1]", "EHLO [IPv6:2001:db8::1]", "HELO bar.com",
            "MAIL FROM:<>", "MAIL FROM:<Smith@bar.com>", "MAIL FROM:<Smith@bar.com> SIZE=1000 BODY=8BITMIME SMTPUTF8",
            "MAIL FROM:<\"a> b@c\"@bar.com>", "MAIL FROM:<smith@[192.0.2.1]>",
            "RCPT TO:<Jones@foo.com>", "RCPT TO:<Postmaster>", "RCPT TO:<Postmaster@foo.com> NOTIFY=NEVER",
            "DATA", "RSET", "NOOP", "NOOP hello", "QUIT", "VRFY Crispin", "VRFY \"Mark Crispin\"",
            "VRFY \"a \\\"quoted\\\" \\\\ name\"", "VRFY \"\"", "EXPN Example-People", "HELP", "HELP MAIL",
        ]
    )
    func `a command that is read is written as the same line`(line: String) throws {
        let command = try IETF.RFC.`5321`.Command(ascii: "\(line)\r\n".wire)

        #expect(try String(wire: [Byte](command)) == "\(line)\r\n")
    }

    @Test(.tags(.`section 2.3.5`, .`section 2.4`, .`section 4.1.1`, .`section 4.1.1.2`, .`rule mail`, .`section 4.1.1.3`, .`rule rcpt`, .`section 4.5.1`, .`rule esmtp-param`, .`rule esmtp-value`))
    func `a command is read by its verb and parameters`() throws {
        #expect(
            try IETF.RFC.`5321`.Command(ascii: "mail from:<smith@bar.com> size=9 \t\r\n".wire)
                == .mail(from: .mailbox(.init("smith@bar.com")), [.init(.init("SIZE"), value: "9")])
        )
        #expect(try IETF.RFC.`5321`.Command(ascii: "Mail From:<>\r\n".wire) == .mail(from: .null))
        #expect(try IETF.RFC.`5321`.Command(ascii: "rcpt to:<postMASTER>\r\n".wire) == .rcpt(to: .administrator))
        #expect(try IETF.RFC.`5321`.Command(ascii: "quit\r\n".wire) == .quit)
        #expect(try IETF.RFC.`5321`.Command(ascii: "helo bar.com\r\n".wire) == .helo(.init("bar.com")))
        #expect(try IETF.RFC.`5321`.Command(ascii: "VRFY \"\\a\\\\b\"\r\n".wire) == .vrfy(.init("a\\b")))
        #expect(try IETF.RFC.`5321`.Argument("Mark Crispin").description == "Mark Crispin")
    }

    @Test(
        .tags(
            .`section 2.4`,
            .`section 3.3`,
            .`section 4.1.1`,
            .`section 4.1.1.4`,
            .`rule data`,
            .`section 4.1.1.5`,
            .`rule rset`,
            .`section 4.1.1.6`,
            .`rule vrfy`,
            .`section 4.1.1.7`,
            .`rule expn`,
            .`section 4.1.1.10`,
            .`rule quit`,
            .`section A`,
            .`rule ehlo`,
            .`rule helo`,
            .`rule Mail-parameters`,
            .`rule Rcpt-parameters`,
            .`rule esmtp-param`,
            .`rule esmtp-value`,
            .`rule String`
        ),
        arguments: [
            ("QUIT", IETF.RFC.`5321`.Command.Error.unterminated),
            ("QUIT\n", .unterminated),
            ("QUIT\r", .unterminated),
            ("STARTTLS\r\n", .unrecognized("STARTTLS")),
            ("\r\n", .unrecognized("")),
            ("DATA now\r\n", .unexpectedArgument),
            ("RSET now\r\n", .unexpectedArgument),
            ("QUIT now\r\n", .unexpectedArgument),
            ("EHLO\r\n", .missingArgument),
            ("HELO\r\n", .missingArgument),
            ("VRFY\r\n", .missingArgument),
            ("EXPN\r\n", .missingArgument),
            ("MAIL\r\n", .missingArgument),
            ("RCPT FROM:<a@b.c>\r\n", .missingArgument),
            ("MAIL FROM: <a@b.c>\r\n", .invalidPath(.missingBrackets)),
            ("MAIL FROM:<a@b.c>SIZE=1\r\n", .invalidPath(.trailingText)),
            ("RCPT TO:<>\r\n", .invalidPath(.invalidMailbox(.missingAtSign))),
            ("MAIL FROM:<Postmaster>\r\n", .invalidPath(.invalidMailbox(.missingAtSign))),
            ("MAIL FROM:<>  SIZE=1\r\n", .invalidParameter(.invalidKeyword(.empty))),
            ("MAIL FROM:<> SIZE=\r\n", .invalidParameter(.emptyValue)),
            ("NOOP a b\r\n", .invalidArgument(.invalidByte(Byte(bitPattern: 0x20)))),
            ("VRFY \"a\r\n", .invalidArgument(.unterminated)),
            ("VRFY \"\r\n", .invalidArgument(.unterminated)),
            ("VRFY \"a\\\"\r\n", .invalidArgument(.unterminated)),
            ("VRFY \"a\"b\r\n", .invalidArgument(.trailingText)),
            ("NOOP a\rb\r\n", .invalidByte(Byte(bitPattern: 0x0D))),
            ("NOOP a\nRSET\r\n", .invalidByte(Byte(bitPattern: 0x0A))),
            ("NOOP a\r\nRSET\r\n", .invalidByte(Byte(bitPattern: 0x0D))),
            ("NOOP \u{E9}\r\n", .invalidByte(Byte(bitPattern: 0xC3))),
            ("NOOP a\u{0}\r\n", .invalidByte(Byte(bitPattern: 0x00))),
        ]
    )
    func `a line that is not a command is refused with its reason`(
        line: String,
        error: IETF.RFC.`5321`.Command.Error
    ) {
        #expect(throws: error) { try IETF.RFC.`5321`.Command(ascii: line.wire) }
    }

    @Test(.tags(.`section 4.1.1.1`, .`section F.3`, .`rule ehlo`, .`rule helo`, .`rule Domain`, .`rule sub-domain`, .`rule Let-dig`, .`rule Ldh-str`))
    func `EHLO and HELO refuse a host that is none`() {
        #expect(throws: IETF.RFC.`5321`.Command.Error.self) {
            try IETF.RFC.`5321`.Command(ascii: "EHLO -bad-\r\n".wire)
        }
        #expect(throws: IETF.RFC.`5321`.Command.Error.self) {
            try IETF.RFC.`5321`.Command(ascii: "HELO [192.0.2.1]\r\n".wire)
        }
    }

    @Test(arguments: ["\r", "\n", "\r\n", "\r\nRCPT TO:<evil@example.com>"])
    func `no parameter of a command holds a line break`(lineBreak: String) {
        let text = "a\(lineBreak)b"
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("\(text).com") }
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("a.com\(lineBreak)") }
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("[192.0.2.1\(lineBreak)]") }
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("[IPv6:::1\(lineBreak)]") }
        #expect(throws: IETF.RFC.`1123`.Domain.Error.self) { try IETF.RFC.`1123`.Domain("\(text).com") }
        #expect(throws: IETF.RFC.`5321`.Mailbox.Error.self) { try IETF.RFC.`5321`.Mailbox("\(text)@b.com") }
        #expect(throws: IETF.RFC.`5321`.Mailbox.Error.self) { try IETF.RFC.`5321`.Mailbox("\"\(text)\"@b.com") }
        #expect(throws: IETF.RFC.`5321`.Path.Error.self) {
            try IETF.RFC.`5321`.Path.Reverse(ascii: "<a@b.com\(lineBreak)>".wire)
        }
        #expect(throws: IETF.RFC.`5321`.Path.Error.self) {
            try IETF.RFC.`5321`.Path.Forward(ascii: "<a@b.com>\(lineBreak)".wire)
        }
        #expect(throws: IETF.RFC.`5321`.Keyword.Error.self) { try IETF.RFC.`5321`.Keyword(text) }
        #expect(throws: IETF.RFC.`5321`.Parameter.Error.self) {
            try IETF.RFC.`5321`.Parameter(.init("SIZE"), value: text)
        }
        #expect(throws: IETF.RFC.`5321`.Argument.Error.self) { try IETF.RFC.`5321`.Argument(text) }
        #expect(throws: IETF.RFC.`5321`.Reply.Text.Error.self) { try IETF.RFC.`5321`.Reply.Text(text) }
    }
}

extension `IETF.RFC.5321.Command Tests` {

    @Test(arguments: ["EHLO bar.com.", "HELO bar.com."])
    func `EHLO and HELO refuse a domain with a dot at its end`(line: String) {
        #expect(throws: IETF.RFC.`5321`.Command.Error.invalidHost(.invalidDomain(.invalidLabel(.empty)))) {
            try IETF.RFC.`5321`.Command(ascii: "\(line)\r\n".wire)
        }
    }

    @Test(.tags(.`rule String`), arguments: ["VRFY", "EXPN", "NOOP", "HELP"])
    func `an argument outside atext is read without quotes and written quoted`(verb: String) throws {
        let command = try IETF.RFC.`5321`.Command(ascii: "\(verb) smith@a.com\r\n".wire)

        #expect(try String(wire: [Byte](command)) == "\(verb) \"smith@a.com\"\r\n")
    }
}

extension `IETF.RFC.5321.Command Tests` {

    @Test(.tags(.`rule esmtp-param`, .`rule esmtp-value`))
    func `a parameter reads its keyword and value from ASCII bytes`() throws {
        let sized = try IETF.RFC.`5321`.Parameter(ascii: "SIZE=1000".wire)

        #expect(try sized == IETF.RFC.`5321`.Parameter(.init("SIZE"), value: "1000"))
        #expect(try IETF.RFC.`5321`.Parameter(ascii: "SMTPUTF8".wire).value == nil)
        #expect(throws: IETF.RFC.`5321`.Parameter.Error.emptyValue) {
            try IETF.RFC.`5321`.Parameter(ascii: "SIZE=".wire)
        }
    }

    @Test
    func `a quoted argument that ends in a backslash is unterminated`() {
        #expect(throws: IETF.RFC.`5321`.Command.Error.invalidArgument(.unterminated)) {
            try IETF.RFC.`5321`.Command(ascii: "VRFY \"a\\\r\n".wire)
        }
    }

    @Test
    func `a host beyond ASCII is refused, with its first byte that is not ASCII`() {
        #expect {
            try IETF.RFC.`5321`.Host("caf\u{E9}.com")
        } throws: { error in
            guard
                case .invalidDomain(.invalidLabel(.invalidCharacters("caf\u{E9}", Byte(bitPattern: 0xC3), _)))? =
                    error as? IETF.RFC.`5321`.Host.Error
            else { return false }
            return true
        }
    }
}

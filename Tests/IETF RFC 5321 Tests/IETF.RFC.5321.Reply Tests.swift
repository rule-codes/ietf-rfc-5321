import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Reply Tests` {

    static let greeting = "250-foo.com greets bar.com\r\n250-8BITMIME\r\n250-SIZE 1000\r\n250-\r\n250 HELP\r\n"

    @Test(.tags(.`section 4.2.1`, .`rule Reply-code`))
    func `a code gives its class and subject`() throws {
        #expect(IETF.RFC.`5321`.Reply.Code.completed.class == .positiveCompletion)
        #expect(IETF.RFC.`5321`.Reply.Code.startInput.class == .positiveIntermediate)
        #expect(IETF.RFC.`5321`.Reply.Code.unavailable.class == .transientNegative)
        #expect(IETF.RFC.`5321`.Reply.Code.transactionFailed.class == .permanentNegative)
        #expect(IETF.RFC.`5321`.Reply.Code.unrecognizedCommand.subject == .syntax)
        #expect(IETF.RFC.`5321`.Reply.Code.help.subject == .information)
        #expect(IETF.RFC.`5321`.Reply.Code.ready.subject == .connections)
        #expect(IETF.RFC.`5321`.Reply.Code(rawValue: 235)?.subject == .unspecified)
        #expect(IETF.RFC.`5321`.Reply.Code.completed.subject == .mailSystem)
    }

    @Test(.tags(.`section 4.2.1`, .`rule Reply-code`, .`section 4.2.2`, .`section 4.2.3`))
    func `a code runs from 200 to 559`() {
        #expect(IETF.RFC.`5321`.Reply.Code(rawValue: 200) != nil)
        #expect(IETF.RFC.`5321`.Reply.Code(rawValue: 559) != nil)
        for value: UInt16 in [0, 99, 199, 260, 299, 560, 600, 1250] {
            #expect(IETF.RFC.`5321`.Reply.Code(rawValue: value) == nil)
        }
    }

    @Test
    func `a reply is written with its code on each line`() throws {
        let reply = try IETF.RFC.`5321`.Reply(.completed, .init("foo.com"), following: [.init(""), .init("HELP")])

        #expect(String(wire: [Byte](reply)) == "250-foo.com\r\n250-\r\n250 HELP\r\n")
        #expect(try String(wire: [Byte](IETF.RFC.`5321`.Reply(.closing, .init("")))) == "221\r\n")
    }

    @Test(.tags(.`section 4.2`, .`rule Reply-line`, .`rule textstring`), arguments: ["220 foo.com ready\r\n", "221\r\n", greeting])
    func `a reply is read whole when it is cut at any byte`(text: String) throws {
        let bytes = text.wire
        for cut in bytes.indices {
            var stream = IETF.RFC.`5321`.Reply.Stream()
            stream.append(bytes[..<cut])
            #expect(try stream.next() == nil)
            #expect(stream.isEmpty == (cut == 0))
            stream.append(bytes[cut...])
            let reply = try #require(try stream.next())
            #expect([Byte](reply) == bytes)
            #expect(stream.isEmpty)
        }
    }

    @Test(.tags(.`section 2.3.7`, .`section 4.2`, .`rule Reply-line`, .`rule textstring`))
    func `replies that come together are read one by one`() throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        for byte in "250 a\r\n250-b\r\n250 c\r\n354 d\r\n".wire { stream.append([byte]) }

        #expect(try stream.next() == .init(.completed, .init("a")))
        #expect(!stream.isEmpty)
        #expect(try stream.next() == .init(.completed, .init("b"), following: [.init("c")]))
        #expect(try stream.next() == .init(.startInput, .init("d")))
        #expect(try stream.next() == nil)
        #expect(stream.isEmpty)
    }

    @Test(
        .tags(.`section 2.3.8`, .`section 4.2`, .`rule Reply-line`, .`rule textstring`, .`section 4.2.1`, .`rule Reply-code`),
        arguments: [
            ("250-a\r\n251 b\r\n", IETF.RFC.`5321`.Reply.Error.codeChanged(from: .completed, to: .forwarding)),
            ("250 a\n", .loneLineFeed),
            ("250 a\rb\r\n", .invalidText(.invalidByte(Byte(bitPattern: 0x0D)))),
            ("250 \u{E9}\r\n", .invalidText(.invalidByte(Byte(bitPattern: 0xC3)))),
            ("250_a\r\n", .invalidSeparator),
            ("2500\r\n", .invalidSeparator),
            ("25x a\r\n", .invalidCode),
            ("\u{E9}0 a\r\n", .invalidCode),
            ("25\r\n", .invalidCode),
            ("\r\n", .invalidCode),
            ("150 a\r\n", .invalidCode),
        ]
    )
    func `a malformed reply is refused, and the stream stays refused`(
        text: String,
        error: IETF.RFC.`5321`.Reply.Error
    ) {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append(text.wire)
        #expect(throws: error) { try stream.next() }
        stream.append("250 ok\r\n".wire)
        #expect(throws: error) { try stream.next() }
    }

    @Test(.tags(.`section 4.1.1.1`, .`section F.3`, .`rule ehlo-ok-rsp`, .`rule ehlo-line`, .`rule ehlo-param`))
    func `the answer to EHLO names its extensions`() throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append(Self.greeting.replacing("250-\r\n", with: "250-AUTH=PLAIN\r\n250-auth PLAIN  LOGIN\r\n").wire)
        let reply = try #require(try stream.next())
        let offer = try #require(IETF.RFC.`5321`.Extension.Offer(reply))

        #expect(offer.line.description == "foo.com greets bar.com")
        #expect(offer.extensions.map(\.keyword.description) == ["8BITMIME", "SIZE", "AUTH", "HELP"])
        #expect(try offer[.init("size")]?.parameters == ["1000"])
        #expect(try offer[.init("AUTH")]?.parameters == ["PLAIN", "LOGIN"])
        #expect(try offer[.init("8bitmime")]?.parameters == [])
        #expect(try offer[.init("PIPELINING")] == nil)
        #expect(offer.unrecognized.map(\.description) == ["AUTH=PLAIN"])
    }

    @Test(.tags(.`rule ehlo-ok-rsp`, .`rule ehlo-line`))
    func `another answer than 250 offers no extensions`() throws {
        #expect(IETF.RFC.`5321`.Extension.Offer(try .init(.commandNotImplemented, .init("no"))) == nil)
    }

    @Test(.tags(.`rule ehlo-keyword`, .`rule esmtp-keyword`))
    func `a keyword begins with a letter or digit and does not tell cases apart`() throws {
        #expect(try IETF.RFC.`5321`.Keyword("Enhanced-Codes") == .init("ENHANCED-CODES"))
        #expect(throws: IETF.RFC.`5321`.Keyword.Error.empty) { try IETF.RFC.`5321`.Keyword("") }
        #expect(throws: IETF.RFC.`5321`.Keyword.Error.invalidByte(Byte(bitPattern: 0x2D))) {
            try IETF.RFC.`5321`.Keyword("-A")
        }
        #expect(throws: IETF.RFC.`5321`.Keyword.Error.invalidByte(Byte(bitPattern: 0xC3))) {
            try IETF.RFC.`5321`.Keyword("A\u{E9}")
        }
    }
}

extension `IETF.RFC.5321.Reply Tests` {

    @Test(.tags(.`section 2.2.3`, .`section 4.5.3.1`))
    func `a stream reads a longer line only under a longer limit`() throws {
        let line = "334 " + String(repeating: "A", count: 1000) + "\r\n"

        var narrow = IETF.RFC.`5321`.Reply.Stream()
        narrow.append(line.utf8.map(Byte.init(bitPattern:)))
        #expect(throws: IETF.RFC.`5321`.Reply.Error.lineTooLong) { try narrow.next() }

        var wide = IETF.RFC.`5321`.Reply.Stream(limit: .init(rawValue: line.utf8.count))
        wide.append(line.utf8.map(Byte.init(bitPattern:)))
        #expect(try wide.next()?.lines.first?.description.utf8.count == 1000)

        var short = IETF.RFC.`5321`.Reply.Stream(limit: .init(rawValue: line.utf8.dropLast().count))
        short.append(line.utf8.map(Byte.init(bitPattern:)))
        #expect(throws: IETF.RFC.`5321`.Reply.Error.lineTooLong) { try short.next() }
    }
}

extension `IETF.RFC.5321.Reply Tests` {

    @Test(
        .tags(.`section 4.1.1.11`, .`section 4.2.2`, .`section 4.2.3`),
        arguments: [
            (IETF.RFC.`5321`.Reply.Code.systemStatus, UInt16(211)), (.help, 214), (.ready, 220), (.closing, 221),
            (.completed, 250), (.forwarding, 251), (.unverified, 252), (.startInput, 354), (.unavailable, 421),
            (.mailboxBusy, 450), (.localError, 451), (.insufficientStorage, 452), (.parametersNotAccommodated, 455),
            (.unrecognizedCommand, 500), (.invalidParameters, 501), (.commandNotImplemented, 502), (.badSequence, 503),
            (.parameterNotImplemented, 504), (.hostDoesNotAcceptMail, 521), (.mailboxUnavailable, 550), (.userNotLocal, 551), (.exceededStorage, 552),
            (.mailboxNameNotAllowed, 553), (.transactionFailed, 554), (.parametersNotRecognized, 555),
            (.domainDoesNotAcceptMail, 556),
        ]
    )
    func `a named code has its number and its recommended text`(code: IETF.RFC.`5321`.Reply.Code, number: UInt16) {
        #expect(code.rawValue == number)
        #expect(code.text != nil)
    }

    @Test(.tags(.`section 4.2.2`, .`section 4.2.3`))
    func `the recommended text is that of the RFC`() throws {
        #expect(IETF.RFC.`5321`.Reply.Code.completed.text?.description == "Requested mail action okay, completed")
        #expect(IETF.RFC.`5321`.Reply.Code.badSequence.text?.description == "Bad sequence of commands")
        #expect(IETF.RFC.`5321`.Reply.Code.hostDoesNotAcceptMail.text?.description == "Host does not accept mail")
        #expect(IETF.RFC.`5321`.Reply.Code.domainDoesNotAcceptMail.text?.description == "Domain does not accept mail")
        #expect(IETF.RFC.`5321`.Reply.Code(rawValue: 235)?.text == nil)
    }

    @Test(.tags(.`section 4.5.3.1.10`))
    func `552 in answer to RCPT is for now, and by its digit otherwise for good`() throws {
        #expect(IETF.RFC.`5321`.Reply.Code.exceededStorage.recipientClass == .transientNegative)
        #expect(IETF.RFC.`5321`.Reply.Code.exceededStorage.class == .permanentNegative)
        #expect(IETF.RFC.`5321`.Reply.Code.mailboxUnavailable.recipientClass == .permanentNegative)
        #expect(IETF.RFC.`5321`.Reply.Code.insufficientStorage.recipientClass == .transientNegative)
        #expect(IETF.RFC.`5321`.Reply.Code.completed.recipientClass == .positiveCompletion)
    }

    @Test(.tags(.`section 3.4`, .`section 4.2`, .`rule Reply-line`, .`rule textstring`))
    func `251 and 551 give the forward path, and are written with it`() throws {
        let path = try IETF.RFC.`5321`.Path.Forward(ascii: "<Jones@XYZ.COM>".wire)
        let forwarding = IETF.RFC.`5321`.Reply.forwarding(to: path)
        let moved = IETF.RFC.`5321`.Reply.userNotLocal(tryAt: path)

        #expect(String(wire: [Byte](forwarding)) == "251 User not local; will forward to <Jones@XYZ.COM>\r\n")
        #expect(String(wire: [Byte](moved)) == "551 User not local; please try <Jones@XYZ.COM>\r\n")
        #expect(forwarding.forwardPath == path)
        #expect(moved.forwardPath == path)
        #expect(try IETF.RFC.`5321`.Reply(.userNotLocal, .init("no such user")).forwardPath == nil)
        #expect(try IETF.RFC.`5321`.Reply(.userNotLocal, .init("try <nobody>")).forwardPath == nil)
        #expect(try IETF.RFC.`5321`.Reply(.completed, .init("<Jones@XYZ.COM>")).forwardPath == nil)
    }

    @Test(.tags(.`section 4.2`, .`rule Reply-line`, .`rule textstring`))
    func `a code may be followed by only a space`() throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append("250 \r\n".wire)
        #expect(try stream.next() == .init(.completed, .empty))
    }

    @Test(.tags(.`section 4.2.1`, .`rule Reply-code`))
    func `text in a reply may begin with numbers`() throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append("250-First line\r\n250-Second line\r\n250-234 Text beginning with numbers\r\n250 The last line\r\n".wire)
        let reply = try #require(try stream.next())
        #expect(reply.lines.map(\.description) == ["First line", "Second line", "234 Text beginning with numbers", "The last line"])
    }

    @Test(
        .tags(.`section 3.5.1`, .`section 3.5.2`),
        arguments: [
            ("250-Jon Postel <Postel@isi.edu>", "Jon Postel", "Postel@isi.edu"),
            ("250-Fred Fonebone <Fonebone@physics.foo-u.edu>", "Fred Fonebone", "Fonebone@physics.foo-u.edu"),
            ("250 Sam Q. Smith <SQSmith@specific.generic.com>", "Sam Q. Smith", "SQSmith@specific.generic.com"),
            ("553-Joe Smith <jsmith@foo.com>", "Joe Smith", "jsmith@foo.com"),
            ("553- <hsmith@foo.com>", nil, "hsmith@foo.com"),
            ("250 Mark Crispin <Admin.MRC@foo.com>", "Mark Crispin", "Admin.MRC@foo.com"),
        ]
    )
    func `a line of a VRFY or EXPN answer is read as a name with a mailbox`(
        line: String,
        name: String?,
        address: String
    ) throws {
        let text = try IETF.RFC.`5321`.Reply.Text(String(line.dropFirst(4)))
        let email = try IETF.RFC.`5321`.EmailAddress(text.description)
        #expect(email.displayName == name)
        #expect(email.address == address)
    }

    @Test(.tags(.`section 4.2.1`, .`rule Reply-code`))
    func `a code is read up to the largest of three digits`() throws {
        for number in 0...999 {
            let digits = String(repeating: "0", count: 3 - String(number).count) + String(number)
            var stream = IETF.RFC.`5321`.Reply.Stream()
            stream.append("\(digits)\r\n".wire)
            if let code = IETF.RFC.`5321`.Reply.Code(rawValue: UInt16(number)) {
                #expect(try stream.next()?.code == code)
            } else {
                #expect(throws: IETF.RFC.`5321`.Reply.Error.invalidCode) { try stream.next() }
            }
        }
    }
}

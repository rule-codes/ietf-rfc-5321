import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Reply Tests` {

    static let greeting = "250-foo.com greets bar.com\r\n250-8BITMIME\r\n250-SIZE 1000\r\n250-\r\n250 HELP\r\n"

    @Test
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

    @Test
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

    @Test(arguments: ["220 foo.com ready\r\n", "221\r\n", greeting])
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

    @Test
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

    @Test(arguments: [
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
    ])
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

    @Test
    func `the answer to EHLO names its extensions`() throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append(Self.greeting.replacing("250-\r\n", with: "250-AUTH=PLAIN\r\n250-auth PLAIN  LOGIN\r\n").wire)
        let reply = try #require(try stream.next())
        let offer = try #require(IETF.RFC.`5321`.Extension.Offer(reply))

        #expect(offer.greeting.description == "foo.com greets bar.com")
        #expect(offer.extensions.map(\.keyword.description) == ["8BITMIME", "SIZE", "AUTH", "HELP"])
        #expect(try offer[.init("size")]?.parameters == ["1000"])
        #expect(try offer[.init("AUTH")]?.parameters == ["PLAIN", "LOGIN"])
        #expect(try offer[.init("8bitmime")]?.parameters == [])
        #expect(try offer[.init("PIPELINING")] == nil)
        #expect(offer.unrecognized.map(\.description) == ["AUTH=PLAIN"])
    }

    @Test
    func `another answer than 250 offers no extensions`() throws {
        #expect(IETF.RFC.`5321`.Extension.Offer(try .init(.commandNotImplemented, .init("no"))) == nil)
    }

    @Test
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

    @Test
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

import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Extension Tests` {

    @Test(.tags(.`section 2.2.1`, .`section 2.2.2`, .`section 4.1.1.1`, .`section F.3`, .`rule ehlo-ok-rsp`, .`rule ehlo-line`))
    func `an EHLO answer is written and read back`() throws {
        let offer = IETF.RFC.`5321`.Extension.Offer(
            greeting: try .init(host: .init("foo.com"), text: .init("greets bar.com")),
            extensions: [
                try .init(try .init("8BITMIME")),
                try .init(try .init("SIZE"), parameters: ["1000"]),
                try .init(try .init("DSN")),
                try .init(.help),
            ]
        )
        let reply = IETF.RFC.`5321`.Reply(offer)

        #expect(
            String(wire: [Byte](reply))
                == "250-foo.com greets bar.com\r\n250-8BITMIME\r\n250-SIZE 1000\r\n250-DSN\r\n250 HELP\r\n"
        )
        #expect(IETF.RFC.`5321`.Extension.Offer(reply) == offer)
        #expect(offer.greeting?.host == (try .init("foo.com")))
        #expect(offer.greeting?.text.description == "greets bar.com")
    }

    @Test
    func `an extension is found by the text of its keyword, in any case`() throws {
        let offer = IETF.RFC.`5321`.Extension.Offer(
            greeting: try .init(host: .init("foo.com")),
            extensions: [try .init(try .init("SIZE"), parameters: ["1000"])]
        )

        #expect(offer["size"]?.parameters == ["1000"])
        #expect(offer["STARTTLS"] == nil)
        #expect(offer["not a keyword"] == nil)
    }

    @Test(
        .tags(.`rule ehlo-param`),
        arguments: [
            ([""], IETF.RFC.`5321`.Extension.Error.emptyParameter),
            (["a b"], .invalidByte(Byte(bitPattern: 0x20))),
            ([String(repeating: "a", count: 600)], .tooLong(605)),
        ]
    )
    func `a parameter that cannot be written is refused`(
        parameters: [String],
        error: IETF.RFC.`5321`.Extension.Error
    ) {
        #expect(throws: error) {
            try IETF.RFC.`5321`.Extension(try .init("SIZE"), parameters: parameters)
        }
    }

    @Test(.tags(.`section 3.5.1`, .`section 3.5.2`))
    func `the optional commands have their keywords`() throws {
        #expect(IETF.RFC.`5321`.Keyword.expn == (try .init("expn")))
        #expect(IETF.RFC.`5321`.Keyword.help == (try .init("help")))
        #expect(IETF.RFC.`5321`.Keyword.vrfy == (try .init("vrfy")))
    }

    @Test(.tags(.`section 2.2.2`, .`section 4.1.5`))
    func `a private keyword or verb begins with X in either case`() throws {
        #expect(try IETF.RFC.`5321`.Keyword("XFOO").isPrivate)
        #expect(try IETF.RFC.`5321`.Keyword("xfoo").isPrivate)
        #expect(try !IETF.RFC.`5321`.Keyword("FOOX").isPrivate)
        #expect(!IETF.RFC.`5321`.Keyword.expn.isPrivate)
    }

    @Test
    func `an empty line of an answer and a word beyond ASCII are no extension`() {
        #expect(throws: IETF.RFC.`5321`.Keyword.Error.empty) { try IETF.RFC.`5321`.Extension(.empty) }
        #expect(throws: IETF.RFC.`5321`.Keyword.Error.invalidByte(Byte(bitPattern: 0xC3))) { try IETF.RFC.`5321`.Keyword("SIZ\u{C9}") }
    }
}

import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Path Tests` {

    @Test
    func `an empty reverse path is null and an empty forward path is refused`() throws {
        #expect(try IETF.RFC.`5321`.Path.Reverse(ascii: "<>".wire) == .null)
        #expect(throws: IETF.RFC.`5321`.Path.Error.invalidMailbox(.missingAtSign)) {
            try IETF.RFC.`5321`.Path.Forward(ascii: "<>".wire)
        }
    }

    @Test
    func `a source route is read and dropped`() throws {
        let path = try IETF.RFC.`5321`.Path.Forward(ascii: "<@one.com,@two.com:joe@three.com>".wire)

        #expect(try path == .mailbox(.init("joe@three.com")))
        #expect(path.description == "<joe@three.com>")
    }

    @Test(arguments: ["<@one.com>", "<@one.com,two.com:joe@three.com>", "<@one.com,:joe@three.com>", "<@-:joe@three.com>"])
    func `a malformed source route is refused`(path: String) {
        #expect(throws: IETF.RFC.`5321`.Path.Error.invalidRoute) {
            try IETF.RFC.`5321`.Path.Forward(ascii: path.wire)
        }
    }

    @Test
    func `a path stands between its brackets`() {
        #expect(throws: IETF.RFC.`5321`.Path.Error.missingBrackets) {
            try IETF.RFC.`5321`.Path.Reverse(ascii: "a@b.com".wire)
        }
        #expect(throws: IETF.RFC.`5321`.Path.Error.missingBrackets) {
            try IETF.RFC.`5321`.Path.Reverse(ascii: "<a@b.com".wire)
        }
        #expect(throws: IETF.RFC.`5321`.Path.Error.trailingText) {
            try IETF.RFC.`5321`.Path.Reverse(ascii: "<a@b.com>>".wire)
        }
    }

    @Test
    func `a mailbox takes an address without its display name`() throws {
        let address = try IETF.RFC.`5321`.EmailAddress("John <john@example.com>")

        #expect(IETF.RFC.`5321`.Mailbox(address).description == "john@example.com")
    }

    @Test
    func `a mailbox reads a quoted local part that holds an at sign`() throws {
        let mailbox = try IETF.RFC.`5321`.Mailbox("\"a@b \\\" c\"@example.com")

        #expect(mailbox.localPart.description == "\"a@b \\\" c\"")
        #expect(mailbox.host.description == "example.com")
    }

    @Test(arguments: ["<\u{E9}@b.com>", "<a@\u{E9}.com>", "<a@[IPv\u{E9}:::1]>", "<\u{E9}ostmaster>", "\u{E9}"])
    func `a path with a byte outside ASCII is refused`(path: String) {
        #expect(throws: IETF.RFC.`5321`.Path.Error.self) { try IETF.RFC.`5321`.Path.Forward(ascii: path.wire) }
        #expect(throws: IETF.RFC.`5321`.Path.Error.self) { try IETF.RFC.`5321`.Path.Reverse(ascii: path.wire) }
    }

    @Test
    func `an address literal names what is wrong with it`() {
        #expect(throws: IETF.RFC.`5321`.Host.Error.invalidLiteral(.missingBrackets)) {
            try IETF.RFC.`5321`.Host("[")
        }
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("[300.0.2.1]") }
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("[IPv6:zz]") }
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("[X25:1]") }
    }
}

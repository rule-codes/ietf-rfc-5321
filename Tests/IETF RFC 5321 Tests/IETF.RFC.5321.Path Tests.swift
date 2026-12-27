import IETF_RFC_1123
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
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("[X25 :1]") }
    }
}

extension `IETF.RFC.5321.Path Tests` {

    @Test
    func `all quoted forms of a mailbox are equal and the case of its domain does not count`() throws {
        let quoted = try IETF.RFC.`5321`.Mailbox(#""smith"@a.com"#)
        let plain = try IETF.RFC.`5321`.Mailbox("smith@A.COM")

        #expect(quoted == plain)
        #expect(Set([quoted, plain]).count == 1)
        #expect(try IETF.RFC.`5321`.Mailbox("Smith@a.com") != plain)
    }

    @Test(arguments: ["a@b.com.", "a@.", "a@b.com.."])
    func `a domain has no dot at its end`(address: String) {
        #expect(throws: IETF.RFC.`5321`.Mailbox.Error.self) { try IETF.RFC.`5321`.Mailbox(address) }
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.self) { try IETF.RFC.`5321`.EmailAddress(address) }
    }

    @Test
    func `a hop of a source route has no dot at its end`() {
        #expect(throws: IETF.RFC.`5321`.Path.Error.invalidRoute) {
            try IETF.RFC.`5321`.Path.Forward(ascii: "<@a.com.:joe@three.com>".wire)
        }
    }

    @Test
    func `the source route of section 4.1.1.3 is read in RCPT TO and in MAIL FROM`() throws {
        let route = "<@hosta.int,@jkl.org:userc@d.bar.org>"
        let mailbox = try IETF.RFC.`5321`.Mailbox("userc@d.bar.org")

        #expect(try IETF.RFC.`5321`.Path.Forward(ascii: route.wire) == .mailbox(mailbox))
        #expect(try IETF.RFC.`5321`.Path.Reverse(ascii: route.wire) == .mailbox(mailbox))
        #expect(
            try IETF.RFC.`5321`.Command(ascii: "MAIL FROM:\(route)\r\n".wire) == .mail(from: .mailbox(mailbox))
        )
    }

    @Test
    func `a domain of 255 octets passes and one of 256 does not`() throws {
        let label = String(repeating: "a", count: 63)
        let longest = [label, label, label, label].joined(separator: ".")
        #expect(longest.utf8.count == 255)
        #expect(try IETF.RFC.`5321`.Host(longest).description == longest)

        let tooLong = [label, label, label, String(label.dropLast()), "b"].joined(separator: ".")
        #expect(tooLong.utf8.count == 256)
        #expect(throws: IETF.RFC.`5321`.Host.Error.invalidDomain(.tooLong(256))) {
            try IETF.RFC.`5321`.Host(tooLong)
        }
    }

    @Test
    func `an underscore in a domain is refused`() {
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host("a_b.com") }
    }

    @Test(arguments: [("[001.002.003.004]", "[1.2.3.4]"), ("[010.000.0.255]", "[10.0.0.255]")])
    func `an Snum of one to three digits is decimal`(literal: String, decimal: String) throws {
        #expect(try IETF.RFC.`5321`.Host(literal).description == decimal)
    }

    @Test(arguments: ["[0001.2.3.4]", "[1.2.3.256]", "[1.2.3]", "[1.2.3.4.]", "[1..3.4]"])
    func `a malformed IPv4 literal is refused`(literal: String) {
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host(literal) }
    }

    @Test(arguments: [
        "[IPv6:2001:db8:0:0:0:0:0:1]", "[IPv6:2001:db8::1]", "[IPv6:0:0:0:0:0:ffff:192.0.2.1]",
        "[IPv6:::ffff:192.0.2.1]", "[ipv6:2001:db8::1]", "[IPV6:2001:DB8::1]",
    ])
    func `an IPv6 literal is read in each form with its tag in any case`(literal: String) throws {
        let host = try IETF.RFC.`5321`.Host(literal)

        guard case .literal(.ipv6) = host else {
            Issue.record("\(literal) is not read as IPv6")
            return
        }
    }

    @Test
    func `a general address literal holds its tag and content`() throws {
        let host = try IETF.RFC.`5321`.Host("[Tag:abc:def]")

        #expect(try host == .literal(.general(.init(tag: "tag", content: "abc:def"))))
        #expect(try host != .literal(.general(.init(tag: "Tag", content: "ABC:def"))))
        #expect(host.description == "[Tag:abc:def]")
        #expect(try IETF.RFC.`5321`.Mailbox("a@[Tag:abc]").description == "a@[Tag:abc]")
    }

    @Test(arguments: ["[:abc]", "[Tag-:abc]", "[T g:abc]", "[Tag:]", "[Tag:a b]", "[Tag:a[b]", "[Tag:a\\b]", "[Tag:a]b]"])
    func `a malformed general address literal is refused`(literal: String) {
        #expect(throws: IETF.RFC.`5321`.Host.Error.self) { try IETF.RFC.`5321`.Host(literal) }
    }

    @Test
    func `a general address literal does not take the IPv6 tag`() {
        #expect(throws: IETF.RFC.`5321`.Host.Literal.Error.invalidTag("IPv6")) {
            try IETF.RFC.`5321`.Host.Literal.General(tag: "IPv6", content: "1")
        }
    }
}

extension `IETF.RFC.5321.Path Tests` {

    @Test(arguments: ["<postmaster@foo.com>", "<POSTMASTER@foo.com>", "<\"PostMaster\"@foo.com>"])
    func `the administrator of a domain is one mailbox in any case, and is written as it was read`(path: String) throws {
        let read = try IETF.RFC.`5321`.Path.Forward(ascii: path.wire)
        let named = try IETF.RFC.`5321`.Path.Forward(ascii: "<Postmaster@foo.com>".wire)

        #expect(read == named)
        #expect(Set([read, named]).count == 1)
        #expect(read.description == path)
        #expect(try read != IETF.RFC.`5321`.Path.Forward(ascii: "<Postmaster@bar.com>".wire))
        #expect(try read != IETF.RFC.`5321`.Path.Forward(ascii: "<Postmasters@foo.com>".wire))
    }
}

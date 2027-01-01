import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.EmailAddress.LocalPart Tests` {

    @Test(.tags(.`rule Local-part`, .`rule Dot-string`, .`rule Atom`))
    func `a local part reads a dot-atom`() throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart("first.last")

        #expect(localPart.description == "first.last")
    }

    @Test(.tags(.`rule Local-part`, .`rule Dot-string`, .`rule Atom`))
    func `a local part reads a quoted string`() throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart("\"user name\"")

        #expect(localPart.description == "\"user name\"")
    }

    @Test(.tags(.`rule Local-part`, .`rule Dot-string`, .`rule Atom`))
    func `a local part reads the atext punctuation`() throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart("a!#$%&'*+-/=?^_`{|}~")

        #expect(localPart.description == "a!#$%&'*+-/=?^_`{|}~")
    }

    @Test
    func `a local part reads bytes`() throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart(
            ascii: "user".utf8.map(Byte.init(bitPattern:))
        )

        #expect(localPart.description == "user")
    }

    @Test
    func `an empty local part is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.empty) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart("")
        }
    }

    @Test(.tags(.`section 4.5.3.1.1`))
    func `a local part longer than sixty-four bytes is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.tooLong(65)) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart(String(repeating: "a", count: 65))
        }
    }

    @Test
    func `a non-ASCII local part is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.nonASCII) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart("renée")
        }
    }

    @Test(.tags(.`rule Local-part`, .`rule Dot-string`, .`rule Atom`))
    func `a local part with a leading dot is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.invalidDotAtom(".user")) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart(".user")
        }
    }

    @Test(.tags(.`rule Local-part`, .`rule Dot-string`, .`rule Atom`))
    func `a local part with consecutive dots is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.invalidDotAtom("first..last")) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart("first..last")
        }
    }

    @Test
    func `a local part with an unbalanced quote is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.invalidQuotedString("\"user")) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart("\"user")
        }
    }
}

extension `IETF.RFC.5321.EmailAddress.LocalPart Tests` {

    @Test
    func `a quoted string escapes a backslash`() throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart(#""a\\b""#)

        #expect(localPart.description == #""a\\b""#)
    }
}

extension `IETF.RFC.5321.EmailAddress.LocalPart Tests` {

    @Test(.tags(.`rule Quoted-string`, .`rule QcontentSMTP`, .`rule quoted-pairSMTP`, .`rule qtextSMTP`))
    func `a quoted string escapes any printable character, as the RFC shows`() throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart(#""Joe\,Smith""#)

        #expect(localPart.description == #""Joe\,Smith""#)
        #expect(try localPart == .init(#""Joe,Smith""#))
        #expect(try IETF.RFC.`5321`.EmailAddress.LocalPart(#""a\ b""#) == .init(#""a b""#))
    }

    @Test(
        .tags(.`section 4.1.2`),
        arguments: [
            (#""smith""#, "smith"),
            (#""sm\ith""#, "smith"),
            (#""first.last""#, "first.last"),
            (#""Joe\,Smith""#, #""Joe,Smith""#),
            (#""a\"b\\c""#, #""a\"b\\c""#),
            (#"".dot""#, #"".dot""#),
            (#""""#, #""""#),
        ]
    )
    func `the canonical form has the least quoting and is equal`(written: String, least: String) throws {
        let localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart(written)

        #expect(localPart.canonical.description == least)
        #expect(localPart.canonical == localPart)
        #expect(localPart.canonical.hashValue == localPart.hashValue)
    }

    @Test(.tags(.`section 2.4`))
    func `the case of a local part counts`() throws {
        #expect(try IETF.RFC.`5321`.EmailAddress.LocalPart("Smith") != .init("smith"))
        #expect(try IETF.RFC.`5321`.EmailAddress.LocalPart(#""Smith""#) != .init("smith"))
    }

    @Test(.tags(.`rule Quoted-string`, .`rule QcontentSMTP`, .`rule quoted-pairSMTP`, .`rule qtextSMTP`))
    func `an empty quoted string is a local part`() throws {
        let mailbox = try IETF.RFC.`5321`.Mailbox(#"""@a.com"#)

        #expect(mailbox.localPart.description == #""""#)
        #expect(mailbox.description == #"""@a.com"#)
    }

    @Test(.tags(.`rule Quoted-string`, .`rule QcontentSMTP`, .`rule quoted-pairSMTP`, .`rule qtextSMTP`), arguments: [#""a"b""#, #""a\""#, "\"a\\\u{1}\"", #"""#])
    func `a quoted string that ends early, late or in a control character is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.invalidQuotedString(text)) {
            try IETF.RFC.`5321`.EmailAddress.LocalPart(text)
        }
    }

    @Test(.tags(.`section 4.1.2`, .`rule Quoted-string`, .`rule QcontentSMTP`, .`rule quoted-pairSMTP`, .`rule qtextSMTP`))
    func `a control character is refused, quoted or not`() {
        for text in ["\"a\u{1}\"", "a\u{1}"] {
            #expect(throws: IETF.RFC.`5321`.EmailAddress.LocalPart.Error.invalidCharacter(text, byte: Byte(bitPattern: 0x01))) {
                try IETF.RFC.`5321`.EmailAddress.LocalPart(text)
            }
        }
    }
}

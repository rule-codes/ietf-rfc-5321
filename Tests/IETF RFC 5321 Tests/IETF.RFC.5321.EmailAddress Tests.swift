import Byte
import IETF_RFC_1123
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.EmailAddress Tests` {

    @Test
    func `an email address reads a bare address`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("user@example.com")

        #expect(email.localPart.description == "user")
        #expect(email.domain.name == "example.com")
        #expect(email.displayName == nil)
        #expect(email.address == "user@example.com")
    }

    @Test
    func `an email address reads a display name with an angle-addr`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("John Doe <john@example.com>")

        #expect(email.displayName == "John Doe")
        #expect(email.address == "john@example.com")
        #expect(email.description == "John Doe <john@example.com>")
    }

    @Test
    func `an email address reads a quoted display name`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("\"Doe, John\" <john@example.com>")

        #expect(email.displayName == "Doe, John")
        #expect(email.address == "john@example.com")
        #expect(email.description == "\"Doe, John\" <john@example.com>")
    }

    @Test
    func `an email address builds from its local part and domain`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(
            localPart: .init("support"),
            domain: .init("example.com")
        )

        #expect(email.description == "support@example.com")
    }

    @Test
    func `an email address builds with a display name`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(
            displayName: "Support Team",
            localPart: .init("support"),
            domain: .init("example.com")
        )

        #expect(email.description == "Support Team <support@example.com>")
        #expect(email.rawValue == "Support Team <support@example.com>")
    }

    @Test
    func `an email address trims the whitespace around a display name`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(
            displayName: "  Jane Smith  ",
            localPart: .init("jane"),
            domain: .init("example.com")
        )

        #expect(email.displayName == "Jane Smith")
    }

    @Test
    func `a blank display name becomes nil`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(
            displayName: "   ",
            localPart: .init("jane"),
            domain: .init("example.com")
        )

        #expect(email.displayName == nil)
        #expect(email.description == "jane@example.com")
        #expect(try IETF.RFC.`5321`.EmailAddress(email.description).displayName == nil)
    }

    @Test
    func `an email address rejects a non-ASCII display name`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.self) {
            try IETF.RFC.`5321`.EmailAddress(
                displayName: "Renée",
                localPart: .init("renee"),
                domain: .init("example.com")
            )
        }
    }

    @Test
    func `an email address without an at sign is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.missingAtSign) {
            try IETF.RFC.`5321`.EmailAddress("no-at-sign")
        }
    }

    @Test
    func `an email address with an unterminated angle bracket is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.unterminatedAngleBracket) {
            try IETF.RFC.`5321`.EmailAddress("John Doe <john@example.com")
        }
    }

    @Test
    func `a close angle before the open angle is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.unterminatedAngleBracket) {
            try IETF.RFC.`5321`.EmailAddress("john@example.com> <")
        }
    }

    @Test
    func `a quoted local part containing an at sign is read`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("\"a@b\"@example.com")

        #expect(email.localPart.description == "\"a@b\"")
        #expect(email.domain.name == "example.com")
    }

    @Test
    func `a quoted local part containing an at sign is read inside angle brackets`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("John <\"a@b\"@example.com>")

        #expect(email.displayName == "John")
        #expect(email.localPart.description == "\"a@b\"")
        #expect(email.domain.name == "example.com")
    }

    @Test
    func `text after the closing angle bracket is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.trailingText) {
            try IETF.RFC.`5321`.EmailAddress("John <john@example.com> trailing")
        }
    }

    @Test
    func `whitespace after the closing angle bracket is accepted`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("John <john@example.com>  ")

        #expect(email.address == "john@example.com")
    }

    @Test
    func `an address literal domain is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.self) {
            try IETF.RFC.`5321`.EmailAddress("user@[192.0.2.1]")
        }
    }

    @Test
    func `an email address longer than the SMTP limit is refused`() throws {
        let local = String(repeating: "a", count: 64)
        let domain = String(repeating: "b", count: 60)

        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.self) {
            try IETF.RFC.`5321`.EmailAddress(
                "\(local)@\(domain).\(domain).\(domain).\(domain).com"
            )
        }
    }

    @Test
    func `an email address answers to a raw string`() throws {
        #expect(IETF.RFC.`5321`.EmailAddress(rawValue: "user@example.com")?.address == "user@example.com")
        #expect(IETF.RFC.`5321`.EmailAddress(rawValue: "not an address") == nil)
    }

    @Test
    func `reading an address yields the same parts as building it`() throws {
        let first = try IETF.RFC.`5321`.EmailAddress("user@example.com")
        let second = try IETF.RFC.`5321`.EmailAddress(
            localPart: .init("user"),
            domain: .init("example.com")
        )

        #expect(first.localPart.description == second.localPart.description)
        #expect(first.domain.name == second.domain.name)
        #expect(first.displayName == nil && second.displayName == nil)
    }
}

extension `IETF.RFC.5321.EmailAddress Tests` {

    @Test
    func `an angle bracket inside a quoted local part is not an angle-addr`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(#""a<b"@x.com"#)

        #expect(email.localPart.description == #""a<b""#)
        #expect(email.displayName == nil)
        #expect(try IETF.RFC.`5321`.EmailAddress(#""J <D>" <"a<b"@x.com>"#).displayName == "J <D>")
    }
}

extension `IETF.RFC.5321.EmailAddress Tests` {

    @Test
    func `an email address reads ASCII bytes as it reads text`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(ascii: "John Doe <john@example.com>".wire)

        #expect(email.description == "John Doe <john@example.com>")
    }

    @Test
    func `an address without a name before its angle brackets has no display name`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress("<john@example.com>")

        #expect(email.displayName == nil)
        #expect(email.description == "john@example.com")
    }

    @Test
    func `a quote and a backslash in a display name are escaped when written and read back`() throws {
        let email = try IETF.RFC.`5321`.EmailAddress(
            displayName: #"a "b" \c"#,
            localPart: .init("john"),
            domain: .init("example.com")
        )

        #expect(email.description == #""a \"b\" \\c" <john@example.com>"#)
        #expect(try IETF.RFC.`5321`.EmailAddress(email.description) == email)
    }

    @Test(arguments: ["", "<>", "John <example.com>"])
    func `an address without an at sign is refused, also inside angle brackets`(_ text: String) {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.missingAtSign) { try IETF.RFC.`5321`.EmailAddress(text) }
    }

    @Test
    func `the last at sign and the last close angle divide an address`() {
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.invalidLocalPart(.invalidCharacter("a@b", byte: Byte(bitPattern: 0x40)))) {
            try IETF.RFC.`5321`.EmailAddress("a@b@example.com")
        }
        #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.self) {
            try IETF.RFC.`5321`.EmailAddress("John <john@example.com> <jane@example.com>")
        }
    }

    @Test
    func `an error of the local part is named in the text of the error`() {
        #expect(
            IETF.RFC.`5321`.EmailAddress.Error.invalidLocalPart(.empty).description
                == "Invalid local-part: Local-part cannot be empty"
        )
    }
}

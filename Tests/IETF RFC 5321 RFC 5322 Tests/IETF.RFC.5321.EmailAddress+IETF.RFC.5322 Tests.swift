#if RFC_5322
    import IETF_RFC_5321
    import IETF_RFC_5321_RFC_5322
    import IETF_RFC_5322
    import Testing

    @Suite
    struct `IETF.RFC.5321.EmailAddress+IETF.RFC.5322 Tests` {

        @Test
        func `an RFC 5322 mailbox becomes an RFC 5321 address and back`() throws {
            let mailbox = try IETF.RFC.`5322`.Mailbox("Jane <jane@example.com>")
            let address = try IETF.RFC.`5321`.EmailAddress(mailbox)

            #expect(address.displayName == "Jane")
            #expect(try IETF.RFC.`5322`.Mailbox(address) == mailbox)
        }

        @Test
        func `a mailbox whose domain is not a host name has no RFC 5321 address`() throws {
            let mailbox = try IETF.RFC.`5322`.Mailbox("jane@my_host.example")
            #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.self) { try IETF.RFC.`5321`.EmailAddress(mailbox) }
        }

        @Test
        func `a mailbox with a local part above 64 octets has no RFC 5321 address`() throws {
            let mailbox = try IETF.RFC.`5322`.Mailbox("\(String(repeating: "a", count: 65))@example.com")
            #expect(throws: IETF.RFC.`5321`.EmailAddress.Error.invalidLocalPart(.tooLong(65))) {
                try IETF.RFC.`5321`.EmailAddress(mailbox)
            }
        }
    }
#endif

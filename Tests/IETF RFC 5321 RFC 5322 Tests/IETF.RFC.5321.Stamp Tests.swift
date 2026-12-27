#if RFC_5322
    import Byte
    import IETF_RFC_5321
    import IETF_RFC_5321_RFC_5322
    import IETF_RFC_5322
    import Testing

    private func bytes(_ text: String) -> [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    private func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
    }

    private func read(_ line: String) throws(IETF.RFC.`5321`.Stamp.Error) -> IETF.RFC.`5321`.Stamp {
        try IETF.RFC.`5321`.Stamp(ascii: bytes(line))
    }

    @Suite
    struct `IETF.RFC.5321.Stamp Tests` {

        @Test
        func `the time stamp line of appendix D.3 is read and written`() throws {
            let stamp = try read("Received: from bar.com by foo.com ; Thu, 21 May 1998\r\n    05:33:29 -0700\r\n")

            #expect(stamp.from.host == (try .init("bar.com")))
            #expect(stamp.by.host == (try .init("foo.com")))
            #expect(stamp.date == (try .init("Thu, 21 May 1998 05:33:29 -0700")))
            #expect(
                text(try [Byte](stamp))
                    == "Received: from bar.com\r\n\tby foo.com;\r\n\tThu, 21 May 1998 05:33:29 -0700\r\n"
            )
        }

        @Test
        func `every clause is made, written and read back`() throws {
            let connection = IETF.RFC.`5321`.Stamp.TCPInfo(
                domain: try .init("mail.bar.com"),
                address: try .init(ascii: bytes("[192.0.2.1]"))
            )
            let stamp = try IETF.RFC.`5321`.Stamp(
                from: try .init(try .init("bar.com"), connection: connection),
                by: try .init(try .init("foo.com")),
                via: .tcp,
                with: .esmtp,
                id: .message(try .init("<abc123@foo.com>")),
                recipient: .path(.mailbox(try .init("jones@foo.com"))),
                clauses: [
                    try .init(try .init("tls"), value: .atom(try .init("TLSv1"))),
                    try .init(try .init("note"), value: .quotedString(try .init("two words"))),
                ],
                date: try .init("Thu, 21 May 1998 05:33:29 -0700")
            )
            let line = try [Byte](stamp)

            #expect(
                text(line)
                    == "Received: from bar.com (mail.bar.com [192.0.2.1])\r\n\tby foo.com\r\n\tvia TCP\r\n\t"
                    + "with ESMTP\r\n\tid <abc123@foo.com>\r\n\tfor <jones@foo.com>\r\n\ttls TLSv1\r\n\t"
                    + "note \"two words\";\r\n\tThu, 21 May 1998 05:33:29 -0700\r\n"
            )
            #expect(try IETF.RFC.`5321`.Stamp(ascii: line) == stamp)
        }

        @Test
        func `keywords in capitals, comments and a mailbox after for are read`() throws {
            let stamp = try read(
                "RECEIVED: FROM [192.0.2.7] ([IPv6:2001:db8::1]) BY foo.com (Postfix)\r\n"
                    + " WITH smtp ID AA123 FOR jones@foo.com; Thu, 21 May 1998 05:33:29 -0700 (PDT)"
            )

            #expect(stamp.from.connection?.address == (try .init(ascii: bytes("[IPv6:2001:db8::1]"))))
            #expect(stamp.by.connection == nil)
            #expect(stamp.with == .smtp)
            #expect(stamp.id == .atom(try .init("AA123")))
            #expect(stamp.recipient == .mailbox(try .init("jones@foo.com")))
        }

        @Test
        func `an address literal without TCP information is refused`() throws {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.missingConnection) {
                try IETF.RFC.`5321`.Stamp.ExtendedDomain(.literal(try .init(ascii: bytes("[192.0.2.1]"))))
            }
        }

        @Test
        func `a registered clause may not take the name of a clause of the grammar`() {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.reservedName("FOR")) {
                try IETF.RFC.`5321`.Stamp.Clause(try .init("FOR"), value: .atom(try .init("x")))
            }
        }

        @Test
        func `link and protocol names that differ in case are one in a set`() throws {
            let links: Set<IETF.RFC.`5321`.Stamp.Link> = [
                .init(try .init("tor")),
                .init(try .init("TOR")),
                .tcp,
            ]
            let protocols: Set<IETF.RFC.`5321`.Stamp.`Protocol`> = [
                .init(try .init("lmtp")),
                .init(try .init("LMTP")),
                .smtp,
            ]

            #expect(links.count == 2)
            #expect(protocols.count == 2)
        }

        @Test
        func `for holds exactly one path`() {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.self) {
                try read("Received: from a.com by b.com for <x@b.com> <y@b.com>; Thu, 21 May 1998 05:33:29 -0700")
            }
        }

        @Test(arguments: [
            "Date: Thu, 21 May 1998 05:33:29 -0700",
            "Received: by foo.com; Thu, 21 May 1998 05:33:29 -0700",
            "Received: from bar.com; Thu, 21 May 1998 05:33:29 -0700",
            "Received: from bar.com by foo.com",
            "Received: from bar.com by foo.com with; Thu, 21 May 1998 05:33:29 -0700",
            "Received: from bar.com by foo.com with SMTP with SMTP; Thu, 21 May 1998 05:33:29 -0700",
            "Received: from bar.com by foo.com; yesterday",
            "Received: from bar.com (unclosed by foo.com; Thu, 21 May 1998 05:33:29 -0700",
        ])
        func `a line that does not fit the form gives an error`(line: String) {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.self) { try read(line) }
        }
    }
#endif

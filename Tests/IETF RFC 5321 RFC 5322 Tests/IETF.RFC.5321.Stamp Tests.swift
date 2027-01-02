#if RFC_5322
    import Byte
    import IETF_RFC_5321
    import IETF_RFC_5321_RFC_5322
    import IETF_RFC_5322
    import Testing

    private func bytes(_ text: String) -> [Byte] {
        [Byte](utf8: text)
    }

    private func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes, as: UTF8.self)
    }

    private func read(_ line: String) throws(IETF.RFC.`5321`.Stamp.Error) -> IETF.RFC.`5321`.Stamp {
        try IETF.RFC.`5321`.Stamp(ascii: bytes(line))
    }

    @Suite
    struct `IETF.RFC.5321.Stamp Tests` {

        @Test(.tags(.`section 4.4`, .`section D.3`, .`section F.5`))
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

        @Test(
            .tags(
                .`section 4.4`,
                .`rule Time-stamp-line`,
                .`rule Stamp`,
                .`rule From-domain`,
                .`rule By-domain`,
                .`rule Opt-info`,
                .`rule Additional-Registered-Clauses`,
                .`rule Extended-Domain`,
                .`rule TCP-info`,
                .`rule ID`,
                .`rule For`
            )
        )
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

        @Test(
            .tags(
                .`rule Time-stamp-line`,
                .`rule From-domain`,
                .`rule By-domain`,
                .`rule Opt-info`,
                .`rule Extended-Domain`,
                .`rule TCP-info`,
                .`rule Via`,
                .`rule Link`,
                .`rule Addtl-Link`,
                .`rule With`,
                .`rule Protocol`,
                .`rule Attdl-Protocol`,
                .`rule ID`,
                .`rule For`
            )
        )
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

        @Test(.tags(.`section 4.4`, .`rule Extended-Domain`, .`rule TCP-info`))
        func `an address literal without TCP information is refused`() throws {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.missingConnection) {
                try IETF.RFC.`5321`.Stamp.ExtendedDomain(.literal(try .init(ascii: bytes("[192.0.2.1]"))))
            }
        }

        @Test(.tags(.`rule Additional-Registered-Clauses`))
        func `a registered clause may not take the name of a clause of the grammar`() {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.reservedName("FOR")) {
                try IETF.RFC.`5321`.Stamp.Clause(try .init("FOR"), value: .atom(try .init("x")))
            }
        }

        @Test(.tags(.`rule Via`, .`rule Link`, .`rule Addtl-Link`, .`rule With`, .`rule Protocol`, .`rule Attdl-Protocol`))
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

        @Test(.tags(.`section 4.4`, .`rule For`))
        func `for holds exactly one path`() {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.self) {
                try read("Received: from a.com by b.com for <x@b.com> <y@b.com>; Thu, 21 May 1998 05:33:29 -0700")
            }
        }

        @Test(
            .tags(.`rule Time-stamp-line`, .`rule Stamp`, .`rule From-domain`, .`rule By-domain`, .`rule Opt-info`),
            arguments: [
                "Date: Thu, 21 May 1998 05:33:29 -0700",
                "Received: by foo.com; Thu, 21 May 1998 05:33:29 -0700",
                "Received: from bar.com; Thu, 21 May 1998 05:33:29 -0700",
                "Received: from bar.com by foo.com",
                "Received: from bar.com by foo.com with; Thu, 21 May 1998 05:33:29 -0700",
                "Received: from bar.com by foo.com with SMTP with SMTP; Thu, 21 May 1998 05:33:29 -0700",
                "Received: from bar.com by foo.com; yesterday",
                "Received: from bar.com (unclosed by foo.com; Thu, 21 May 1998 05:33:29 -0700",
            ]
        )
        func `a line that does not fit the form gives an error`(line: String) {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.self) { try read(line) }
        }

        @Test(arguments: [
            ("via TCP via TCP", IETF.RFC.`5321`.Stamp.Error.repeatedClause("via")),
            ("id a id b", .repeatedClause("id")),
            ("for a@b.com for a@b.com", .repeatedClause("for")),
            ("via \"open", .missingValue("via")),
            ("\"open", .unexpectedByte(Byte(bitPattern: 0x22))),
            ("note \"a\"b", .unterminated),
            ("for a", .invalidMailbox(.missingAtSign)),
            ("for <a>", .invalidPath(.invalidMailbox(.missingAtSign))),
        ])
        func `a clause that is repeated or does not fit names what is wrong`(
            clause: String,
            error: IETF.RFC.`5321`.Stamp.Error
        ) {
            #expect(throws: error) { try read("Received: from a.com by b.com \(clause); 21 May 1998 05:33:29 -0700") }
        }

        @Test
        func `a host, a token, an identifier and a word that do not fit are refused`() {
            let date = "21 May 1998 05:33:29 -0700"
            for line in ["from -a by b.com", "from a.com by b.com with a@b", "from a.com by b.com note \"\u{0}\""] {
                #expect(throws: IETF.RFC.`5321`.Stamp.Error.self) { try read("Received: \(line); \(date)") }
            }
            #expect {
                try read("Received: from a.com by b.com id <a>; \(date)")
            } throws: { error in
                if case .invalidID = error as? IETF.RFC.`5321`.Stamp.Error { true } else { false }
            }
        }

        @Test(.tags(.`rule Via`, .`rule Link`, .`rule Addtl-Link`))
        func `a comment between a clause and its value is passed over`() throws {
            let stamp = try read("Received: from a.com by b.com via (by wire) TCP; 21 May 1998 05:33:29 -0700")

            #expect(stamp.via == .tcp)
        }

        @Test(.tags(.`rule Extended-Domain`, .`rule TCP-info`), arguments: ["(a b c)", "([192.0.2.1] [192.0.2.1])", "(- [192.0.2.1])", "(a.com b.com)", "()"])
        func `a comment that is no TCP information gives no connection`(comment: String) throws {
            let stamp = try read("Received: from a.com \(comment) by b.com; 21 May 1998 05:33:29 -0700")

            #expect(stamp.from.connection == nil)
        }

        @Test
        func `an address alone, an atom and a mailbox are written as they are read`() throws {
            let line =
                "Received: from [192.0.2.7] ([192.0.2.7])\r\n\tby b.com\r\n\tid AA1\r\n\tfor a@b.com;\r\n\t"
                + "Thu, 21 May 1998 05:33:29 -0700\r\n"

            #expect(text(try [Byte](try read(line))) == line)
        }

        @Test
        func `a line of a stamp fits the limit to the octet or is refused`() throws {
            let stamp = try read("Received: from bar.com by b.com; Thu, 21 May 1998 05:33:29 -0700")

            #expect(try !([Byte](stamp, limit: .init(rawValue: 34)).isEmpty))
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.tooLong(34)) {
                try [Byte](stamp, limit: .init(rawValue: 33))
            }
        }

        @Test(.tags(.`section F.5`))
        func `a year has four digits`() {
            #expect(throws: IETF.RFC.`5321`.Stamp.Error.invalidYear(10000)) {
                try read("Received: from a.com by b.com; 21 May 10000 05:33:29 -0700")
            }
        }
    }
#endif

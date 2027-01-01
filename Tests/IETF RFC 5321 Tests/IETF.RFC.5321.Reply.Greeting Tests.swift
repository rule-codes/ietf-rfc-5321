import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Reply.Greeting Tests` {

    @Test(
        .tags(.`section 3.1`, .`section 4.3.1`, .`rule Greeting`),
        arguments: [
            ("220 ISIF.USC.EDU Service ready", "ISIF.USC.EDU", "Service ready"),
            ("220 mail.example.com SuperSMTP v 6.1.2 Service ready", "mail.example.com", "SuperSMTP v 6.1.2 Service ready"),
            ("220 [10.0.0.1] Clueless host service ready", "[10.0.0.1]", "Clueless host service ready"),
            ("221 foo.com", "foo.com", ""),
            (
                "421 foo.com Service not available, closing transmission channel", "foo.com",
                "Service not available, closing transmission channel"
            ),
        ]
    )
    func `a greeting opens with the host and may go on`(line: String, host: String, text: String) throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append("\(line)\r\n".wire)
        let reply = try #require(try stream.next())
        let greeting = try #require(IETF.RFC.`5321`.Reply.Greeting(reply))

        #expect(greeting.host == (try .init(host)))
        #expect(greeting.text == (try .init(text)))
        #expect(String(wire: [Byte](IETF.RFC.`5321`.Reply(reply.code, greeting.line))) == "\(line)\r\n")
        #expect(try IETF.RFC.`5321`.Reply.Greeting(host: greeting.host, text: greeting.text) == greeting)
    }

    @Test(.tags(.`section 4.3.1`, .`rule Greeting`))
    func `another reply or a first word that is no host is no greeting`() throws {
        #expect(IETF.RFC.`5321`.Reply.Greeting(try IETF.RFC.`5321`.Reply(.completed, .init("foo.com"))) == nil)
        #expect(IETF.RFC.`5321`.Reply.Greeting(try IETF.RFC.`5321`.Reply(.ready, .init("not_a_host ready"))) == nil)
        #expect(IETF.RFC.`5321`.Reply.Greeting(try IETF.RFC.`5321`.Reply(.ready, .init(""))) == nil)
    }

    @Test
    func `a greeting too long for a reply line is refused`() throws {
        #expect(throws: IETF.RFC.`5321`.Reply.Text.Error.self) {
            try IETF.RFC.`5321`.Reply.Greeting(
                host: try .init("foo.com"),
                text: .init(String(repeating: "a", count: 500))
            )
        }
    }
}

extension `IETF.RFC.5321.Reply.Greeting Tests` {

    @Test(.tags(.`section 3.1`, .`section 4.3.1`, .`rule Greeting`))
    func `a greeting of more than one line has its host on the first and may end in a bare code`() throws {
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append("220-[IPv6:2001:db8::1] ready\r\n220-\r\n220-No spam\r\n220\r\n".wire)
        let reply = try #require(try stream.next())
        let greeting = try #require(IETF.RFC.`5321`.Reply.Greeting(reply))

        #expect(greeting.host.description == "[IPv6:2001:db8::1]")
        #expect(greeting.text.description == "ready")
        #expect(reply.lines.map(\.description) == ["[IPv6:2001:db8::1] ready", "", "No spam", ""])
    }

    @Test(.tags(.`section 4.1.1.1`, .`section F.3`, .`section 4.2`, .`rule Reply-line`, .`rule textstring`, .`rule ehlo-greet`))
    func `the greeting in an EHLO answer holds any ASCII character but CR and LF, and other text does not`() throws {
        let greet = (UInt8(0)..<128).filter { $0 != 10 && $0 != 13 }.map(Byte.init(bitPattern:))
        var stream = IETF.RFC.`5321`.Reply.Stream()
        stream.append("250-foo.com ".wire + greet + "\r\n250 HELP\r\n".wire)
        let reply = try #require(try stream.next())
        let offer = try #require(IETF.RFC.`5321`.Extension.Offer(reply))

        #expect(offer.greeting?.host.description == "foo.com")
        #expect(offer.greeting?.text.description.wire == greet)
        #expect(offer.extensions.map(\.keyword) == [.help])

        for line in ["250-foo.com\r\n250 \u{1}\r\n", "220 foo.com \u{1}\r\n", "250 foo.com \u{E9}\r\n"] {
            var stream = IETF.RFC.`5321`.Reply.Stream()
            stream.append(line.wire)
            #expect(throws: IETF.RFC.`5321`.Reply.Error.self) { try stream.next() }
        }
    }
}

import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Reply.Greeting Tests` {

    @Test(arguments: [
        ("220 ISIF.USC.EDU Service ready", "ISIF.USC.EDU", "Service ready"),
        ("220 mail.example.com SuperSMTP v 6.1.2 Service ready", "mail.example.com", "SuperSMTP v 6.1.2 Service ready"),
        ("220 [10.0.0.1] Clueless host service ready", "[10.0.0.1]", "Clueless host service ready"),
        ("221 foo.com", "foo.com", ""),
        (
            "421 foo.com Service not available, closing transmission channel", "foo.com",
            "Service not available, closing transmission channel"
        ),
    ])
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

    @Test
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

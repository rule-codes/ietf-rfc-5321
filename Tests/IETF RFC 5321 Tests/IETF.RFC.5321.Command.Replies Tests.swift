import Byte
import IETF_RFC_1123
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Command.Replies Tests` {

    @Test(.tags(.`section 3.1`, .`section 3.8`, .`section 4.1.1.11`, .`section 4.2.4`, .`section 4.3.2`, .`section 4.5.3.1.9`))
    func `each command and the connection list their usual replies`() throws {
        typealias Command = IETF.RFC.`5321`.Command

        #expect(Command.Replies.connection.success == [.ready])
        #expect(Command.Replies.connection.error == [.hostDoesNotAcceptMail, .transactionFailed])
        #expect(Command.data.replies.intermediate == [.startInput])
        #expect(Command.data.replies.error == [.badSequence, .transactionFailed])
        #expect(Command.Replies.content.success == [.completed])
        #expect(Command.Replies.content.error.map(\.rawValue) == [552, 554, 451, 452, 450, 550])
        #expect(Command.Replies.unusual.error.map(\.rawValue) == [500, 501, 421])

        let expected: [(Command, success: [UInt16], error: [UInt16])] = [
            (.helo(try .init("foo.com")), [250], [504, 550, 502]),
            (.mail(from: .null), [250], [552, 451, 452, 550, 553, 503, 455, 555]),
            (.rcpt(to: .administrator), [250, 251], [550, 551, 552, 553, 450, 451, 452, 503, 455, 555, 556]),
            (.rset, [250], []),
            (.vrfy(try .init("Smith")), [250, 251, 252], [550, 551, 553, 502, 504]),
            (.expn(try .init("Example-People")), [250, 252], [550, 500, 502, 504]),
            (.help(), [211, 214], [502, 504]),
            (.noop(), [250], []),
            (.quit, [221], []),
        ]
        for (command, success, error) in expected {
            #expect(command.replies.intermediate.isEmpty)
            #expect(command.replies.success.map(\.rawValue) == success)
            #expect(command.replies.error.map(\.rawValue) == error)
        }
    }

    @Test(
        .tags(.`section 2.4`, .`section 4.1.2`, .`section 4.1.5`, .`section 4.2.4`, .`section 4.3.2`, .`section 4.5.3.1.9`),
        arguments: [
            ("NOPE\r\n", 500),
            ("NOOP\n", 500),
            ("NOOP \u{1}\r\n", 501),
            ("NOOP \u{E9}\r\n", 500),
            ("DATA now\r\n", 501),
            ("EHLO\r\n", 501),
            ("EHLO a_b\r\n", 501),
            ("MAIL FROM:foo\r\n", 501),
            ("RCPT TO:<a@b.com> =x\r\n", 501),
        ]
    )
    func `a command that cannot be read is answered with 500 or 501`(line: String, code: UInt16) {
        #expect(throws: IETF.RFC.`5321`.Command.Error.self) {
            try IETF.RFC.`5321`.Command(ascii: line.wire)
        }
        do throws(IETF.RFC.`5321`.Command.Error) {
            _ = try IETF.RFC.`5321`.Command(ascii: line.wire)
        } catch {
            #expect(error.code.rawValue == code)
        }
    }

    @Test(.tags(.`section 4.3.2`, .`section 4.5.3.1.9`))
    func `a line too long is answered with 500`() {
        #expect(IETF.RFC.`5321`.Command.Error.tooLong(600).code == .unrecognizedCommand)
    }

    @Test(.tags(.`section 4.5.3.1.9`))
    func `a path too long is answered with 501`() {
        let line = "RCPT TO:<\(String(repeating: "a", count: 250))@b.com>\r\n".wire

        #expect(throws: IETF.RFC.`5321`.Command.Error.invalidPath(.tooLong(258))) {
            try IETF.RFC.`5321`.Command(ascii: line)
        }
        #expect(IETF.RFC.`5321`.Command.Error.invalidPath(.tooLong(258)).code == .invalidParameters)
    }
}

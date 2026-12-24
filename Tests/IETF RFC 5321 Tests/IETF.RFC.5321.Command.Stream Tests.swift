import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Command.Stream Tests` {

    @Test
    func `lines are cut at CRLF however the bytes arrive`() throws {
        var stream = IETF.RFC.`5321`.Command.Stream()
        var lines: [String] = []
        for piece in ["EHLO bar", ".com\r", "\nNOOP\nstill\r\nQUIT\r\nRS"] {
            stream.append([Byte](utf8: piece))
            while let line = try stream.next() { lines.append(String(decoding: line.map(\.bitPattern), as: UTF8.self)) }
        }

        #expect(lines == ["EHLO bar.com\r\n", "NOOP\nstill\r\n", "QUIT\r\n"])
        #expect(!stream.isEmpty)
    }

    @Test
    func `a line past the limit is refused`() throws {
        var stream = IETF.RFC.`5321`.Command.Stream()
        stream.append([Byte](utf8: String(repeating: "a", count: 512)))

        #expect(throws: IETF.RFC.`5321`.Command.Error.tooLong(513)) {
            try stream.next()
        }
    }
}

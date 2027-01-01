import Byte
import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Content Tests` {

    static let letters = [
        ("", ".\r\n"),
        ("\r\n", "\r\n.\r\n"),
        ("a\r\n", "a\r\n.\r\n"),
        (".\r\n", "..\r\n.\r\n"),
        ("..\r\n", "...\r\n.\r\n"),
        (".a\r\nb.c\r\n.\r\n\r\n.d\r\n", "..a\r\nb.c\r\n..\r\n\r\n..d\r\n.\r\n"),
    ]

    @Test(.tags(.`section 2.3.1`, .`section 2.3.9`, .`section 4.5.2`), arguments: letters)
    func `a letter cut at any byte is written with its dots doubled and an end mark`(
        letter: String,
        wire: String
    ) throws {
        let bytes = letter.wire
        for cut in 0...bytes.count {
            var writer = IETF.RFC.`5321`.Content.Writer()
            var output: [Byte] = []
            try writer.write(bytes[..<cut], into: &output)
            try writer.write(bytes[cut...], into: &output)
            try writer.finish(into: &output)
            #expect(String(wire: output) == wire)
        }
    }

    @Test(.tags(.`section 2.3.9`, .`section 4.1.1.4`, .`rule data`, .`section 4.5.2`), arguments: letters)
    func `a letter cut at any byte is read back up to its end mark`(letter: String, wire: String) throws {
        let bytes = wire.wire
        for cut in bytes.indices {
            var reader = IETF.RFC.`5321`.Content.Reader()
            var output: [Byte] = []
            #expect(try reader.read(bytes[..<cut], into: &output) == nil)
            let rest = try #require(try reader.read(bytes[cut...] + "QUIT\r\n".wire, into: &output))
            #expect(String(wire: rest) == "QUIT\r\n")
            #expect(String(wire: output) == letter)
        }
    }

    @Test(.tags(.`section 4.1.1.4`, .`rule data`))
    func `a last line without its end gets one`() throws {
        var writer = IETF.RFC.`5321`.Content.Writer()
        var output: [Byte] = []
        try writer.write("a".wire, into: &output)
        try writer.finish(into: &output)
        try writer.write(".b".wire, into: &output)
        try writer.finish(into: &output)

        #expect(String(wire: output) == "a\r\n.\r\n..b\r\n.\r\n")
    }

    @Test(.tags(.`section 4.5.2`))
    func `a dot before other text at the start of a line is dropped`() throws {
        var reader = IETF.RFC.`5321`.Content.Reader()
        var output: [Byte] = []
        #expect(try reader.read(".a\r\n.\r\n".wire, into: &output)?.isEmpty == true)
        #expect(String(wire: output) == "a\r\n")
    }

    @Test(
        .tags(.`section 2.3.8`, .`section 4.1.1.4`, .`rule data`),
        arguments: [
            ("a\nb\r\n", IETF.RFC.`5321`.Content.Error.loneLineFeed),
            ("a\n.\nMAIL FROM:<evil@example.com>\r\n", .loneLineFeed),
            ("a\r\n.\nMAIL FROM:<evil@example.com>\r\n", .loneLineFeed),
            ("\n", .loneLineFeed),
            ("a\rb\r\n", .loneCarriageReturn),
            ("a\r.\r\nMAIL FROM:<evil@example.com>\r\n", .loneCarriageReturn),
            ("a\r\n.\rMAIL FROM:<evil@example.com>\r\n", .loneCarriageReturn),
            ("a\r\r\n", .loneCarriageReturn),
        ]
    )
    func `a letter with a lone CR or LF passes in neither direction, cut at any byte`(
        letter: String,
        error: IETF.RFC.`5321`.Content.Error
    ) {
        let bytes = letter.wire
        for cut in bytes.indices {
            var writer = IETF.RFC.`5321`.Content.Writer()
            var written: [Byte] = []
            #expect(throws: error) {
                try writer.write(bytes[..<cut], into: &written)
                try writer.write(bytes[cut...], into: &written)
            }
            #expect(throws: error) { try writer.write("a".wire, into: &written) }
            #expect(throws: error) { try writer.finish(into: &written) }
            let isPaired = String(wire: written).replacing("\r\n", with: "").wire.allSatisfy {
                $0.bitPattern != 0x0D && $0.bitPattern != 0x0A
            }
            #expect(isPaired)

            var reader = IETF.RFC.`5321`.Content.Reader()
            var read: [Byte] = []
            #expect(throws: error) {
                _ = try reader.read(bytes[..<cut], into: &read)
                _ = try reader.read(bytes[cut...], into: &read)
            }
            #expect(throws: error) { _ = try reader.read(".\r\n".wire, into: &read) }
        }
    }

    @Test
    func `a letter that ends in a lone CR is refused at its end`() throws {
        var writer = IETF.RFC.`5321`.Content.Writer()
        var output: [Byte] = []
        try writer.write("a\r".wire, into: &output)
        #expect(throws: IETF.RFC.`5321`.Content.Error.loneCarriageReturn) { try writer.finish(into: &output) }
        #expect(String(wire: output) == "a")
    }
}

extension `IETF.RFC.5321.Content Tests` {

    @Test(.tags(.`section 2.2.3`, .`section 2.3.1`, .`section 2.4`, .`section A`))
    func `a byte with the high bit set is refused unless the writer is told it is allowed`() throws {
        var output: [Byte] = []
        var strict = IETF.RFC.`5321`.Content.Writer()
        #expect(throws: IETF.RFC.`5321`.Content.Error.eightBitByte) {
            try strict.write([Byte](utf8: "é"), into: &output)
        }
        #expect(output.isEmpty)

        var writer = IETF.RFC.`5321`.Content.Writer(allowsEightBit: true)
        try writer.write([Byte](utf8: "é"), into: &output)
        #expect(output == [Byte](utf8: "é"))
    }

    @Test(.tags(.`section 4.5.2`))
    func `control characters below 128 pass unchanged`() throws {
        let controls = (UInt8(0)..<32).filter { $0 != 10 && $0 != 13 }.map(Byte.init(bitPattern:))
        var output: [Byte] = []
        var writer = IETF.RFC.`5321`.Content.Writer()
        try writer.write(controls + [Byte(bitPattern: 127)], into: &output)

        #expect(output == controls + [Byte(bitPattern: 127)])
    }
}

#if RFC_5322
    import Byte
    import IETF_RFC_5321
    import IETF_RFC_5321_RFC_5322
    import Testing

    private func bytes(_ text: String) -> [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    private func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
    }

    @Suite
    struct `IETF.RFC.5321.ReturnPath Tests` {

        @Test(arguments: ["<>", "<JQP@bar.com>"])
        func `a return path line is written from a reverse path and read back`(path: String) throws {
            let returnPath = IETF.RFC.`5321`.ReturnPath(try .init(ascii: bytes(path)))
            let line = [Byte](returnPath)

            #expect(text(line) == "Return-Path: \(path)\r\n")
            #expect(try IETF.RFC.`5321`.ReturnPath(ascii: line) == returnPath)
        }

        @Test
        func `a folded line is read`() throws {
            let returnPath = try IETF.RFC.`5321`.ReturnPath(ascii: bytes("return-path:\r\n <JQP@bar.com> (note)\r\n"))

            #expect(returnPath.path == .mailbox(try .init("JQP@bar.com")))
        }

        @Test
        func `text after the path is refused`() {
            #expect(throws: IETF.RFC.`5321`.ReturnPath.Error.trailingText) {
                try IETF.RFC.`5321`.ReturnPath(ascii: bytes("Return-Path: <a@b.com> <c@d.com>"))
            }
        }
    }
#endif

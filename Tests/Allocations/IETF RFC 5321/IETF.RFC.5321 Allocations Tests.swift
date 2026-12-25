#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_5321
    import Testing

    extension Allocations {
        @Test
        func `an argument holds its bytes`() {
            Self.record("IETF.RFC.`5321`.Argument.init(_:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Argument("a") })
            }
        }

        @Test
        func `a command line holds its bytes`() {
            Self.record("[Byte].init(_:limit:)", expected: 1) {
                Benchmark.consume(Result { try [Byte](IETF.RFC.`5321`.Command.data) })
            }
        }

        @Test
        func `a command without an argument holds nothing`() {
            let bytes: [Byte] = "DATA\r\n".utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`5321`.Command.init(ascii:limit:)", expected: 0) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Command(ascii: bytes) })
            }
        }

        @Test
        func `a local-part holds its bytes`() {
            Self.record("IETF.RFC.`5321`.EmailAddress.LocalPart.init(_:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.EmailAddress.LocalPart("a") })
            }
        }

        @Test
        func `an address holds its local-part and its domain's labels`() {
            Self.record("IETF.RFC.`5321`.EmailAddress.init(_:)", expected: 2) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.EmailAddress("a@b.com") })
            }
        }

        @Test
        func `an address read from bytes holds its local-part and labels`() {
            let bytes: [Byte] = "a@b.com".utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`5321`.EmailAddress.init(ascii:)", expected: 2) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.EmailAddress(ascii: bytes) })
            }
        }

        @Test
        func `a host holds its domain's labels`() {
            Self.record("IETF.RFC.`5321`.Host.init(_:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Host("b.com") })
            }
        }

        @Test
        func `a host read from bytes holds its domain's labels`() {
            let bytes: [Byte] = "b.com".utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`5321`.Host.init(ascii:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Host(ascii: bytes) })
            }
        }

        @Test
        func `a keyword holds its bytes`() {
            Self.record("IETF.RFC.`5321`.Keyword.init(_:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Keyword("size") })
            }
        }

        @Test
        func `a keyword read from bytes holds its bytes`() {
            let bytes: [Byte] = "size".utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`5321`.Keyword.init(ascii:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Keyword(ascii: bytes) })
            }
        }

        @Test
        func `a mailbox holds its local-part and its host's labels`() {
            Self.record("IETF.RFC.`5321`.Mailbox.init(_: some StringProtocol)", expected: 2) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Mailbox("a@b.com") })
            }
        }

        @Test
        func `a mailbox read from bytes holds its local-part and labels`() {
            let bytes: [Byte] = "a@b.com".utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`5321`.Mailbox.init(ascii:)", expected: 2) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Mailbox(ascii: bytes) })
            }
        }

        @Test
        func `a parameter holds its keyword's bytes`() {
            let bytes: [Byte] = "SIZE=1".utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`5321`.Parameter.init(ascii:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Parameter(ascii: bytes) })
            }
        }

        @Test
        func `a reply text holds its bytes`() {
            Self.record("IETF.RFC.`5321`.Reply.Text.init(_:)", expected: 1) {
                Benchmark.consume(Result { try IETF.RFC.`5321`.Reply.Text("a") })
            }
        }

        @Test
        func `a reader fills reserved output without allocating`() {
            var reader = IETF.RFC.`5321`.Content.Reader()
            let line: [Byte] = "a\r\n".utf8.map(Byte.init(bitPattern:))
            var output: [Byte] = []
            output.reserveCapacity(64)
            Self.record("IETF.RFC.`5321`.Content.Reader.read(_:into:)", expected: 0) {
                Benchmark.consume(Result { try reader.read(line, into: &output) })
            }
        }

        @Test
        func `a writer fills reserved output without allocating`() {
            var writer = IETF.RFC.`5321`.Content.Writer()
            let line: [Byte] = "a\r\n".utf8.map(Byte.init(bitPattern:))
            var output: [Byte] = []
            output.reserveCapacity(64)
            Self.record("IETF.RFC.`5321`.Content.Writer.write(_:into:)", expected: 0) {
                Benchmark.consume(Result { try writer.write(line, into: &output) })
            }
        }
    }
#endif

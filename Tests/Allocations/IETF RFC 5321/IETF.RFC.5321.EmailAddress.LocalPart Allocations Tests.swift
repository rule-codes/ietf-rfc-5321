#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_5321
    import Testing

    extension Allocations {
        @Test
        func `a local-part with a control byte fails with its text in the error`() {
            Self.record("IETF.RFC.`5321`.EmailAddress.LocalPart.init(ascii:)", expected: 1) {
                let bytes: [Byte] = [Byte(bitPattern: 1)]
                do throws(IETF.RFC.`5321`.EmailAddress.LocalPart.Error) {
                    Benchmark.consume(try IETF.RFC.`5321`.EmailAddress.LocalPart(ascii: bytes))
                } catch {
                }
            }
        }
    }
#endif

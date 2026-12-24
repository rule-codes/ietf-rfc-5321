#if RFC_5322
    import ASCII
    import Byte
    import Cursor
    import IETF_RFC_5321
    import IETF_RFC_5322

    extension IETF.RFC.`5321` {

        enum Trace {}
    }

    extension IETF.RFC.`5321`.Trace {

        static func body<Bytes: Swift::Collection>(of line: Bytes, named name: String) -> ArraySlice<Byte>?
        where Bytes.Element == Byte {
            var bytes = ArraySlice([Byte](line))
            if bytes.suffix(2).map(\.bitPattern) == [0x0D, 0x0A] { bytes = bytes.dropLast(2) }
            let prefix = "\(name):".lowercased()
            let written = String(decoding: bytes.prefix(prefix.utf8.count).map(\.bitPattern), as: UTF8.self)
            guard written.lowercased() == prefix else { return nil }
            return bytes.dropFirst(prefix.utf8.count)
        }

        static func word(_ input: inout ArraySlice<Byte>) -> ArraySlice<Byte>? {
            var isQuoted = false
            var isEscaped = false
            var depth = 0
            var end = input.startIndex
            while end < input.endIndex {
                let code = input[end].bitPattern
                if code == 0x0D || code == 0x0A { break }
                if isEscaped {
                    isEscaped = false
                } else if isQuoted {
                    if code == 0x5C { isEscaped = true }
                    if code == 0x22 { isQuoted = false }
                } else if code == 0x22 {
                    isQuoted = true
                } else if code == 0x3C || code == 0x5B {
                    depth += 1
                } else if code == 0x3E || code == 0x5D {
                    depth -= 1
                } else if depth <= 0, code == 0x20 || code == 0x09 || code == 0x28 || code == 0x3B {
                    break
                }
                end += 1
            }
            guard end > input.startIndex, !isQuoted else { return nil }
            defer { input = input[end...] }
            return input[..<end]
        }

        static func comment(
            _ input: inout ArraySlice<Byte>
        ) throws(IETF.RFC.`5322`.Token.Error) -> ArraySlice<Byte>? {
            _ = IETF.RFC.`5322`.Whitespace.Folding.read(&input)
            let start = input
            guard try IETF.RFC.`5322`.Comment.read(&input) != nil else { return nil }
            return start[(start.startIndex + 1)..<(input.startIndex - 1)]
        }
    }
#endif

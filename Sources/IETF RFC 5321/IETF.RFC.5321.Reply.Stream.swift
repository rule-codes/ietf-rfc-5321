import ASCII
public import Byte

extension IETF.RFC.`5321`.Reply {

    public struct Stream: Sendable, Hashable {

        var buffer: [Byte] = []

        var start = 0

        var code: Code?

        var lines: [Text] = []

        var failure: IETF.RFC.`5321`.Reply.Error?

        let limit: IETF.RFC.`5321`.Limit

        public init(limit: IETF.RFC.`5321`.Limit = .replyLine) {
            self.limit = limit
        }
    }
}

extension IETF.RFC.`5321`.Reply.Stream {

    public var isEmpty: Bool {
        start == buffer.endIndex && code == nil
    }

    public mutating func append(_ bytes: some Swift::Collection<Byte>) {
        buffer.removeFirst(start)
        start = 0
        buffer.append(contentsOf: bytes)
    }

    public mutating func next() throws(IETF.RFC.`5321`.Reply.Error) -> IETF.RFC.`5321`.Reply? {
        if let failure { throw failure }
        do throws(IETF.RFC.`5321`.Reply.Error) {
            while let line = try self.line() {
                if let reply = try read(line) { return reply }
            }
            return nil
        } catch {
            failure = error
            throw error
        }
    }

    private mutating func line() throws(IETF.RFC.`5321`.Reply.Error) -> ArraySlice<Byte>? {
        let window = limit.window(of: buffer.dropFirst(start))
        guard let feed = window.firstIndex(of: ASCII.Code.lf.byte) else {
            guard limit.allows(window.count + 1) else { throw .lineTooLong }
            return nil
        }
        let line = window[..<feed]
        guard line.last == ASCII.Code.cr.byte else { throw .loneLineFeed }
        start = feed + 1
        return line.dropLast()
    }

    private mutating func read(
        _ line: ArraySlice<Byte>
    ) throws(IETF.RFC.`5321`.Reply.Error) -> IETF.RFC.`5321`.Reply? {
        let code = try Self.code(line.prefix(3))
        if let first = self.code, first != code { throw .codeChanged(from: first, to: code) }

        let tail = line.dropFirst(3)
        let isLast = tail.first != ASCII.Code.hyphen.byte
        guard !isLast || tail.isEmpty || tail.first == ASCII.Code.space.byte else { throw .invalidSeparator }

        let isAllowed = code == .completed && lines.isEmpty ? IETF.RFC.`5321`.Reply.Text.isGreet : IETF.RFC.`5321`.Reply.Text.isText
        do throws(IETF.RFC.`5321`.Reply.Text.Error) {
            lines.append(try IETF.RFC.`5321`.Reply.Text(ascii: tail.dropFirst(), limit: limit, allowing: isAllowed))
        } catch {
            throw .invalidText(error)
        }

        guard isLast else {
            self.code = code
            return nil
        }
        defer {
            self.code = nil
            lines = []
        }
        return IETF.RFC.`5321`.Reply(code: code, lines: lines)
    }

    private static func code(
        _ digits: ArraySlice<Byte>
    ) throws(IETF.RFC.`5321`.Reply.Error) -> IETF.RFC.`5321`.Reply.Code {
        var value: UInt16 = 0
        for digit in digits.lazy {
            guard ASCII.Classification.isDigit(digit.bitPattern) else { throw .invalidCode }
            value = value &* 10 &+ UInt16(digit.bitPattern &- ASCII.Code.`0`.underlying)
        }
        guard let code = IETF.RFC.`5321`.Reply.Code(rawValue: value) else { throw .invalidCode }
        return code
    }
}

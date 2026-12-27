import ASCII
public import Byte

extension IETF.RFC.`5321`.Command {

    public struct Stream: Sendable, Hashable {

        var buffer: [Byte] = []

        var start = 0

        let limit: IETF.RFC.`5321`.Limit

        public init(limit: IETF.RFC.`5321`.Limit = .commandLine) {
            self.limit = limit
        }
    }
}

extension IETF.RFC.`5321`.Command.Stream {

    public var isEmpty: Bool {
        start == buffer.endIndex
    }

    public mutating func append(_ bytes: some Swift::Collection<Byte>) {
        buffer.removeFirst(start)
        start = 0
        buffer.append(contentsOf: bytes)
    }

    public mutating func next() throws(IETF.RFC.`5321`.Command.Error) -> [Byte]? {
        let window = limit.window(of: buffer.dropFirst(start))
        var isAfterReturn = false
        let end = window.firstIndex { byte in
            if isAfterReturn, byte == ASCII.Code.lf.byte { return true }
            isAfterReturn = byte == ASCII.Code.cr.byte
            return false
        }
        if let feed = end {
            start = feed + 1
            return [Byte](window[...feed])
        }
        guard limit.allows(window.count + 1) else { throw .tooLong(window.count + 1) }
        return nil
    }
}

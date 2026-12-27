public import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Reply: Hashable {

        public let code: Code

        public let lines: [Text]

        init(code: Code, lines: [Text]) {
            self.code = code
            self.lines = lines
        }

        public init(_ code: Code, _ first: Text, following: [Text] = []) {
            self.init(code: code, lines: [first] + following)
        }
    }
}

extension [Byte] {

    public init(_ reply: IETF.RFC.`5321`.Reply) {
        var text = ""
        for line in reply.lines.lazy.dropLast() { text += "\(reply.code)-\(line)\r\n" }
        if let last = reply.lines.last {
            text += last.bytes.isEmpty ? "\(reply.code)\r\n" : "\(reply.code) \(last)\r\n"
        }
        self = text.utf8.map(Byte.init(bitPattern:))
    }
}

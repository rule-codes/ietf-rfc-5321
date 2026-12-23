import ASCII
import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Extension: Hashable {

        public let keyword: Keyword

        public let parameters: [String]
    }
}

extension IETF.RFC.`5321`.Extension {

    public init(_ line: IETF.RFC.`5321`.Reply.Text) throws(IETF.RFC.`5321`.Keyword.Error) {
        let words = line.bytes.split { ASCII.Classification.isWhitespace($0.bitPattern) }
        self.keyword = try IETF.RFC.`5321`.Keyword(ascii: words.first ?? [])
        self.parameters = words.dropFirst().map { String(decoding: $0, as: UTF8.self) }
    }
}

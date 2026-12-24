import ASCII
import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Extension: Hashable {

        public let keyword: Keyword

        public let parameters: [String]
    }
}

extension IETF.RFC.`5321`.Extension {

    public init(_ keyword: IETF.RFC.`5321`.Keyword, parameters: [String] = []) throws(Error) {
        for parameter in parameters {
            guard !parameter.isEmpty else { throw Error.emptyParameter }
            if let unit = parameter.utf8.first(where: { !ASCII.Classification.isVisible($0) }) {
                throw Error.invalidByte(Byte(bitPattern: unit))
            }
        }
        self.keyword = keyword
        self.parameters = parameters

        let length = line.bytes.count
        guard IETF.RFC.`5321`.Limit.replyLine.allows(length + "250 \r\n".utf8.count) else {
            throw Error.tooLong(length)
        }
    }

    public init(_ line: IETF.RFC.`5321`.Reply.Text) throws(IETF.RFC.`5321`.Keyword.Error) {
        let words = line.bytes.split { ASCII.Classification.isWhitespace($0.bitPattern) }
        self.keyword = try IETF.RFC.`5321`.Keyword(ascii: words.first ?? [])
        self.parameters = words.dropFirst().map { String(decoding: $0, as: UTF8.self) }
    }

    public var line: IETF.RFC.`5321`.Reply.Text {
        IETF.RFC.`5321`.Reply.Text(known: parameters.reduce(into: "\(keyword)") { $0 += " \($1)" })
    }
}

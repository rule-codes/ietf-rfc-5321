import ASCII
import Byte

extension IETF.RFC.`5321`.Host.Literal {

    @frozen public struct General {

        public let tag: String

        public let content: String

        public init(tag: some StringProtocol, content: some StringProtocol) throws(Error) {
            let tag = String(tag)
            guard
                tag.utf8.allSatisfy({ ASCII.Classification.isAlphanumeric($0) || $0 == ASCII.Code.hyphen.underlying }),
                tag.utf8.last.map(ASCII.Classification.isAlphanumeric) == true,
                tag.lowercased() != "ipv6"
            else {
                throw Error.invalidTag(tag)
            }
            let content = String(content)
            guard !content.isEmpty else { throw Error.emptyContent }
            if let unit = content.utf8.first(where: { !Self.isContent($0) }) {
                throw Error.invalidContent(Byte(bitPattern: unit))
            }
            self.tag = tag
            self.content = content
        }
    }
}

extension IETF.RFC.`5321`.Host.Literal.General {

    private static func isContent(_ unit: UInt8) -> Bool {
        ASCII.Classification.isVisible(unit)
            && unit != ASCII.Code.leftSquareBracket.underlying
            && unit != ASCII.Code.reverseSolidus.underlying
            && unit != ASCII.Code.rightSquareBracket.underlying
    }
}

extension IETF.RFC.`5321`.Host.Literal.General: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.tag.lowercased() == rhs.tag.lowercased() && lhs.content == rhs.content
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(tag.lowercased())
        hasher.combine(content)
    }
}

extension IETF.RFC.`5321`.Host.Literal.General: CustomStringConvertible {

    public var description: String {
        "\(tag):\(content)"
    }
}

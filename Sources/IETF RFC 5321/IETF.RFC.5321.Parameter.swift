import ASCII
public import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Parameter: Hashable {

        public let keyword: Keyword

        public let value: String?

        public init(_ keyword: Keyword, value: String? = nil) throws(Error) {
            if let value {
                guard !value.isEmpty else { throw Error.emptyValue }
                for unit in value.utf8 {
                    guard ASCII.Classification.isVisible(unit), unit != ASCII.Code.equalsSign.underlying else {
                        throw Error.invalidByte(Byte(bitPattern: unit))
                    }
                }
            }
            self.keyword = keyword
            self.value = value
        }
    }
}

extension IETF.RFC.`5321`.Parameter {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(parsing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection>(parsing bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let equals = bytes.firstIndex(of: ASCII.Code.equalsSign.byte)
        let keyword: IETF.RFC.`5321`.Keyword
        do throws(IETF.RFC.`5321`.Keyword.Error) {
            keyword = try IETF.RFC.`5321`.Keyword(parsing: bytes[..<(equals ?? bytes.endIndex)])
        } catch {
            throw Error.invalidKeyword(error)
        }
        let value = equals.map { String(decoding: bytes[bytes.index(after: $0)...], as: UTF8.self) }
        try self.init(keyword, value: value)
    }
}

extension IETF.RFC.`5321`.Parameter: CustomStringConvertible {

    public var description: String {
        guard let value else { return keyword.description }
        return "\(keyword)=\(value)"
    }
}

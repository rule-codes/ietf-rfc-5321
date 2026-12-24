import ASCII
public import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Keyword: Hashable {

        package let bytes: [Byte]
    }
}

extension IETF.RFC.`5321`.Keyword {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(parsing: String(string).utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(parsing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection>(parsing bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard let first = bytes.first else { throw Error.empty }
        guard first != ASCII.Code.hyphen.byte else { throw Error.invalidByte(first) }
        if let byte = bytes.first(where: {
            !ASCII.Classification.isAlphanumeric($0.bitPattern) && $0 != ASCII.Code.hyphen.byte
        }) {
            throw Error.invalidByte(byte)
        }
        self.bytes = bytes.map { ASCII.Code(unchecked: $0).uppercased().byte }
    }
}

extension IETF.RFC.`5321`.Keyword: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

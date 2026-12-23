import ASCII
public import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Keyword: Hashable {

        package let bytes: [Byte]
    }
}

extension IETF.RFC.`5321`.Keyword {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard let first = bytes.first else { throw Error.empty }
        guard first != ASCII.Code.hyphen.byte else { throw Error.invalidByte(first) }
        self.bytes = try bytes.map { (byte: Byte) throws(Error) -> Byte in
            guard ASCII.Classification.isAlphanumeric(byte.bitPattern) || byte == ASCII.Code.hyphen.byte else {
                throw Error.invalidByte(byte)
            }
            return ASCII.Code(unchecked: byte).uppercased().byte
        }
    }
}

extension IETF.RFC.`5321`.Keyword: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

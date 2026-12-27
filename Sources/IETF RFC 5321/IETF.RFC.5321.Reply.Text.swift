import ASCII
public import Byte

extension IETF.RFC.`5321`.Reply {

    @frozen public struct Text: Hashable {

        package let bytes: [Byte]
    }
}

extension IETF.RFC.`5321`.Reply.Text {

    public static let empty = Self(bytes: [])

    init(known string: String) {
        self.init(bytes: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(ascii: bytes, limit: .replyLine, allowing: Self.isText)
    }

    init<Bytes: Swift::Collection>(
        ascii bytes: Bytes,
        limit: IETF.RFC.`5321`.Limit,
        allowing isAllowed: (Byte) -> Bool
    ) throws(Error) where Bytes.Element == Byte {
        let text = [Byte](bytes)
        if let byte = text.first(where: { !isAllowed($0) }) {
            throw Error.invalidByte(byte)
        }
        guard limit.allows(text.count + "250 \r\n".utf8.count) else { throw Error.tooLong(text.count) }
        self.bytes = text
    }

    static func isText(_ byte: Byte) -> Bool {
        ASCII.Classification.isPrintable(byte.bitPattern) || byte == ASCII.Code.htab.byte
    }

    static func isGreet(_ byte: Byte) -> Bool {
        ASCII.Validation.isASCII(byte.bitPattern) && byte != ASCII.Code.cr.byte && byte != ASCII.Code.lf.byte
    }
}

extension IETF.RFC.`5321`.Reply.Text: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

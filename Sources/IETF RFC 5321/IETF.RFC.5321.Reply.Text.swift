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
        try self.init(ascii: bytes, limit: .replyLine)
    }

    init<Bytes: Swift::Collection>(ascii bytes: Bytes, limit: IETF.RFC.`5321`.Limit) throws(Error)
    where Bytes.Element == Byte {
        let text = [Byte](bytes)
        if let byte = text.first(where: { !ASCII.Classification.isPrintable($0.bitPattern) && $0 != ASCII.Code.htab.byte }) {
            throw Error.invalidByte(byte)
        }
        guard limit.allows(text.count + "250 \r\n".utf8.count) else { throw Error.tooLong(text.count) }
        self.bytes = text
    }
}

extension IETF.RFC.`5321`.Reply.Text: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

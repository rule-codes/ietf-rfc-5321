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
        for byte in bytes { _ = try Self.uppercased(byte) }
        self.bytes = try bytes.map { (byte: Byte) throws(Error) -> Byte in try Self.uppercased(byte) }
    }

    private static func uppercased(_ byte: Byte) throws(Error) -> Byte {
        let code: ASCII.Code
        do throws(ASCII.Code.Error) {
            code = try ASCII.Code(byte)
        } catch {
            throw Error.invalidByte(byte)
        }
        guard code.isAlphanumeric || code == ASCII.Code.hyphen else { throw Error.invalidByte(byte) }
        return code.uppercased().byte
    }
}

extension IETF.RFC.`5321`.Keyword: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

import ASCII
public import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Argument: Hashable {

        package let bytes: [Byte]
    }
}

extension IETF.RFC.`5321`.Argument {

    static let quote = ASCII.Code.quotationMark.byte

    static let escape = ASCII.Code.reverseSolidus.byte

    static func isPlain(_ byte: Byte) -> Bool {
        ASCII.Classification.isVisible(byte.bitPattern) && byte != quote && byte != escape
    }

    public init(_ string: some StringProtocol) throws(Error) {
        self.bytes = try string.utf8.map { (unit: UInt8) throws(Error) -> Byte in
            let byte = Byte(bitPattern: unit)
            guard ASCII.Classification.isPrintable(byte.bitPattern) else { throw Error.invalidByte(byte) }
            return byte
        }
    }

    init(line: ArraySlice<Byte>) throws(Error) {
        guard line.first == Self.quote else {
            if let byte = line.first(where: { !Self.isPlain($0) }) { throw Error.invalidByte(byte) }
            self.bytes = [Byte](line)
            return
        }

        var bytes: [Byte] = []
        bytes.reserveCapacity(line.count)
        var rest = line.dropFirst()
        while let byte = rest.popFirst() {
            if byte == Self.quote {
                guard rest.isEmpty else { throw Error.trailingText }
                self.bytes = bytes
                return
            }
            guard let next = byte == Self.escape ? rest.popFirst() : byte else { break }
            bytes.append(next)
        }
        throw Error.unterminated
    }

    var line: [Byte] {
        guard bytes.isEmpty || !bytes.allSatisfy({ $0.isAtext }) else { return bytes }
        var line: [Byte] = [Self.quote]
        line.reserveCapacity(bytes.count + 2)
        for byte in bytes {
            if byte == Self.quote || byte == Self.escape { line.append(Self.escape) }
            line.append(byte)
        }
        line.append(Self.quote)
        return line
    }
}

extension IETF.RFC.`5321`.Argument: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

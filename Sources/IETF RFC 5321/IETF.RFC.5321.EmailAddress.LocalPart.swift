import ASCII
public import Byte

extension IETF.RFC.`5321`.EmailAddress {

    @frozen public struct LocalPart {

        package let bytes: [Byte]

        package let format: Format
    }
}

extension IETF.RFC.`5321`.EmailAddress.LocalPart {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(ascii: [Byte](bytes))
    }

    public init(ascii bytes: [Byte]) throws(Error) {
        guard bytes.allSatisfy({ ASCII.Validation.isASCII($0.bitPattern) }) else { throw Error.nonASCII }

        guard let first = bytes.first, let last = bytes.last else { throw Error.empty }
        guard bytes.count <= Limits.maxLength else {
            throw Error.tooLong(bytes.count)
        }

        var rawValue: String { String(decoding: bytes, as: UTF8.self) }

        if first == ASCII.Code.quotationMark.byte {
            guard last == ASCII.Code.quotationMark.byte, bytes.count >= 2 else {
                throw Error.invalidQuotedString(rawValue)
            }

            var escaped = false
            for byte in bytes.lazy.dropFirst().dropLast() {
                if escaped {
                    escaped = false

                    guard ASCII.Classification.isPrintable(byte.bitPattern) else {
                        throw Error.invalidQuotedString(rawValue)
                    }
                } else if byte == ASCII.Code.reverseSolidus.byte {
                    escaped = true
                } else if byte == ASCII.Code.quotationMark.byte {
                    throw Error.invalidQuotedString(rawValue)
                } else {
                    guard ASCII.Classification.isPrintable(byte.bitPattern) else {
                        throw Error.invalidCharacter(rawValue, byte: byte)
                    }
                }
            }

            guard !escaped else {
                throw Error.invalidQuotedString(rawValue)
            }

            self.bytes = bytes
            self.format = .quoted
        } else {

            var lastWasDot = false

            for (offset, byte) in bytes.enumerated() {
                let isDot = byte == ASCII.Code.period.byte

                guard byte.isAtext || isDot else {
                    throw Error.invalidCharacter(rawValue, byte: byte)
                }

                if isDot {
                    guard offset != 0 else {
                        throw Error.invalidDotAtom(rawValue)
                    }
                    guard !lastWasDot else {
                        throw Error.invalidDotAtom(rawValue)
                    }
                }

                lastWasDot = isDot
            }

            guard !lastWasDot else {
                throw Error.invalidDotAtom(rawValue)
            }

            self.bytes = bytes
            self.format = .dotAtom
        }
    }
}

extension IETF.RFC.`5321`.EmailAddress.LocalPart {

    var content: [Byte] {
        guard format == .quoted else { return bytes }
        var content: [Byte] = []
        content.reserveCapacity(bytes.count - 2)
        var escaped = false
        for byte in bytes.lazy.dropFirst().dropLast() {
            if !escaped, byte == ASCII.Code.reverseSolidus.byte {
                escaped = true
            } else {
                content.append(byte)
                escaped = false
            }
        }
        return content
    }

    private var identity: [Byte] {
        let content = content
        let name = IETF.RFC.`5321`.Path.Forward.name
        guard content.count == name.utf8.count, content.hasPrefix(caseInsensitive: name) else { return content }
        return name.utf8.map(Byte.init(bitPattern:))
    }

    public var canonical: Self {
        let content = content
        let atoms = content.split(separator: ASCII.Code.period.byte, omittingEmptySubsequences: false)
        guard !atoms.allSatisfy({ !$0.isEmpty && $0.allSatisfy({ $0.isAtext }) }) else {
            return Self(bytes: content, format: .dotAtom)
        }
        var quoted: [Byte] = [ASCII.Code.quotationMark.byte]
        for byte in content {
            if byte == ASCII.Code.quotationMark.byte || byte == ASCII.Code.reverseSolidus.byte {
                quoted.append(ASCII.Code.reverseSolidus.byte)
            }
            quoted.append(byte)
        }
        quoted.append(ASCII.Code.quotationMark.byte)
        return Self(bytes: quoted, format: .quoted)
    }
}

extension IETF.RFC.`5321`.EmailAddress.LocalPart: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.identity == rhs.identity
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(identity)
    }
}

extension IETF.RFC.`5321`.EmailAddress.LocalPart: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

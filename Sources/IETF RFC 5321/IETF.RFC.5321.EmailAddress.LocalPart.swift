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
        for byte in bytes {
            do throws(ASCII.Code.Error) {
                _ = try ASCII.Code(byte)
            } catch {
                throw Error.nonASCII
            }
        }
        let codes = bytes.lazy.map { ASCII.Code(unchecked: $0) }

        guard let first = codes.first, let last = codes.last else { throw Error.empty }
        guard codes.count <= Limits.maxLength else {
            throw Error.tooLong(codes.count)
        }

        var rawValue: String { String(decoding: bytes, as: UTF8.self) }

        if first == ASCII.Code.quotationMark {
            guard last == ASCII.Code.quotationMark, codes.count >= 2 else {
                throw Error.invalidQuotedString(rawValue)
            }

            var escaped = false
            for code in codes.dropFirst().dropLast() {
                if escaped {
                    escaped = false

                    guard code.isPrintable else {
                        throw Error.invalidQuotedString(rawValue)
                    }
                } else if code == ASCII.Code.reverseSolidus {
                    escaped = true
                } else if code == ASCII.Code.quotationMark {
                    throw Error.invalidQuotedString(rawValue)
                } else {
                    guard code.isPrintable else {
                        throw Error.invalidCharacter(rawValue, byte: code.byte)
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

            for (offset, code) in codes.enumerated() {
                let isDot = code == ASCII.Code.period

                guard code.byte.isAtext || isDot else {
                    throw Error.invalidCharacter(rawValue, byte: code.byte)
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
        for byte in bytes.dropFirst().dropLast() {
            if !escaped, byte == ASCII.Code.reverseSolidus.byte {
                escaped = true
            } else {
                content.append(byte)
                escaped = false
            }
        }
        return content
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
        lhs.content == rhs.content
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(content)
    }
}

extension IETF.RFC.`5321`.EmailAddress.LocalPart: CustomStringConvertible {

    public var description: String {
        String(decoding: bytes, as: UTF8.self)
    }
}

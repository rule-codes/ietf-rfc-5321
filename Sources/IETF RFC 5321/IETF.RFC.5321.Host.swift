import ASCII
public import Byte
public import IETF_RFC_1123

extension IETF.RFC.`5321` {

    @frozen public enum Host: Hashable {

        case domain(IETF.RFC.`1123`.Domain)

        case literal(Literal)
    }
}

extension IETF.RFC.`5321`.Host {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(parsing: String(string).utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(parsing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection>(parsing bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        if bytes.first == ASCII.Code.leftSquareBracket.byte {
            do throws(Literal.Error) {
                self = .literal(try Literal(ascii: bytes))
            } catch {
                throw Error.invalidLiteral(error)
            }
        } else {
            do throws(IETF.RFC.`1123`.Domain.Error) {
                self = .domain(try Self.domain(parsing: bytes))
            } catch {
                throw Error.invalidDomain(error)
            }
        }
    }

    static func domain<Bytes: Swift::Collection>(
        parsing bytes: Bytes
    ) throws(IETF.RFC.`1123`.Domain.Error) -> IETF.RFC.`1123`.Domain
    where Bytes.Element == Byte {
        let isASCII = bytes.allSatisfy { ASCII.Validation.isASCII($0.bitPattern) }
        let domain =
            try isASCII
            ? IETF.RFC.`1123`.Domain(text(of: bytes)) : IETF.RFC.`1123`.Domain(ascii: [Byte](bytes))
        guard !domain.isFullyQualified else { throw .invalidLabel(.empty) }
        return domain
    }

    private static func text<Bytes: Swift::Collection>(of bytes: Bytes) -> String where Bytes.Element == Byte {
        var text = ""
        text.unicodeScalars.reserveCapacity(bytes.count)
        for byte in bytes { text.unicodeScalars.append(UnicodeScalar(byte.bitPattern)) }
        return text
    }
}

extension IETF.RFC.`5321`.Host: CustomStringConvertible {

    public var description: String {
        switch self {
        case .domain(let domain): domain.name
        case .literal(let literal): literal.description
        }
    }
}

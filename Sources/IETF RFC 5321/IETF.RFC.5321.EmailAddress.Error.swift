public import Byte
public import IETF_RFC_1123

extension IETF.RFC.`5321`.EmailAddress {

    @frozen public enum Error: Swift::Error, Equatable {

        case missingAtSign

        case totalLengthExceeded(_ length: Int)

        case invalidLocalPart(_ error: LocalPart.Error)

        case invalidDomain(_ error: IETF.RFC.`1123`.Domain.Error)

        case unterminatedAngleBracket

        case trailingText

        case invalidDisplayName(_ name: String, byte: Byte)
    }
}

extension IETF.RFC.`5321`.EmailAddress.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .missingAtSign:
            return "Email address must contain @ sign"

        case .totalLengthExceeded(let length):
            return "Email address is too long (\(length) bytes, maximum 254)"

        case .invalidLocalPart(let error):
            return "Invalid local-part: \(error)"

        case .invalidDomain(let error):
            return "Invalid domain: \(error)"

        case .unterminatedAngleBracket:
            return "Email address has an opening '<' with no matching '>'"

        case .trailingText:
            return "Email address has text after its closing '>'"

        case .invalidDisplayName(let name, let byte):
            return
                "Display name '\(name)' contains non-ASCII byte 0x\(String(byte.bitPattern, radix: 16)) (RFC 5321 requires ASCII-only mailboxes; RFC 2047-encode non-ASCII names upstream)"
        }
    }
}

extension IETF.RFC.`5321`.EmailAddress.Error: Swift.Hashable {}

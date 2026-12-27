import ASCII
public import Byte
public import IETF_RFC_1123
import INCITS_4
import Standard_Library_Extensions

extension IETF.RFC.`5321` {

    @frozen public struct EmailAddress: Hashable {

        public let displayName: String?

        public let localPart: LocalPart

        public let domain: IETF.RFC.`1123`.Domain

        public init(
            displayName: String? = nil,
            localPart: LocalPart,
            domain: IETF.RFC.`1123`.Domain
        ) throws(Error) {
            let trimmed = displayName.flatMap { name -> String? in
                let value = String(name.trimming(.ascii.whitespaces))
                return value.isEmpty ? nil : value
            }

            if let trimmed {
                for byte in trimmed.utf8 {
                    guard byte < 0x80 else {
                        throw Error.invalidDisplayName(trimmed, byte: Byte(bitPattern: byte))
                    }
                }
            }

            self.displayName = trimmed
            self.localPart = localPart
            self.domain = domain

            let addressLength = localPart.bytes.count + 1 + domain.name.utf8.count
            guard addressLength <= Limits.maxTotalLength else {
                throw Error.totalLengthExceeded(addressLength)
            }
        }
    }
}

extension IETF.RFC.`5321`.EmailAddress {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(parsing: String(string).utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(parsing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection>(parsing bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        if let (name, rest) = bytes.cut(atUnquoted: ASCII.Code.lessThanSign.byte) {
            guard let (address, trailing) = rest.cut(atLast: ASCII.Code.greaterThanSign.byte) else {
                throw Error.unterminatedAngleBracket
            }

            guard trailing.allSatisfy({ $0 == ASCII.Code.space.byte || $0 == ASCII.Code.htab.byte }) else {
                throw Error.trailingText
            }

            var displayName = String(String(decoding: name, as: UTF8.self).trimming(.ascii.whitespaces))
            if displayName.hasPrefix("\"") && displayName.hasSuffix("\"") {
                displayName = Self.unescapedFromQuotedString(String(displayName.dropFirst().dropLast()))
            }

            try self.init(displayName: displayName.isEmpty ? nil : displayName, address: address)
        } else {
            try self.init(displayName: nil, address: bytes)
        }
    }

    private init<Bytes: Swift::Collection>(displayName: String?, address: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard let (localPart, domain) = address.cut(atLast: ASCII.Code.commercialAt.byte) else {
            throw Error.missingAtSign
        }
        try self.init(
            displayName: displayName,
            localPart: try Self.validatedLocalPart(localPart),
            domain: try Self.validatedDomain(domain)
        )
    }

    private static func validatedLocalPart<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error) -> LocalPart where Bytes.Element == Byte {
        do throws(LocalPart.Error) {
            return try LocalPart(ascii: bytes)
        } catch {
            throw Error.invalidLocalPart(error)
        }
    }

    private static func validatedDomain<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error) -> IETF.RFC.`1123`.Domain where Bytes.Element == Byte {
        do throws(IETF.RFC.`1123`.Domain.Error) {
            return try IETF.RFC.`5321`.Host.domain(parsing: bytes)
        } catch {
            throw Error.invalidDomain(error)
        }
    }
}

extension IETF.RFC.`5321`.EmailAddress {

    public var address: String {
        "\(localPart)@\(domain.name)"
    }
}

extension IETF.RFC.`5321`.EmailAddress: CustomStringConvertible {

    public var description: String {
        guard let displayName else {
            return address
        }

        let needsQuoting = displayName.contains { character in
            !character.ascii.isLetter && !character.ascii.isDigit
                && !character.ascii.isWhitespace
        }

        let name = needsQuoting ? "\"\(Self.escapedForQuotedString(displayName))\"" : displayName
        return "\(name) <\(address)>"
    }

    private static func escapedForQuotedString(_ displayName: String) -> String {
        var escaped = ""
        for character in displayName {
            if character == "\\" || character == "\"" {
                escaped.append("\\")
            }
            escaped.append(character)
        }
        return escaped
    }

    private static func unescapedFromQuotedString(_ content: String) -> String {
        var unescaped = ""
        var pending = false
        for character in content {
            if !pending && character == "\\" {
                pending = true
                continue
            }
            unescaped.append(character)
            pending = false
        }
        return unescaped
    }
}

extension IETF.RFC.`5321`.EmailAddress: Swift::RawRepresentable {

    public var rawValue: String {
        description
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

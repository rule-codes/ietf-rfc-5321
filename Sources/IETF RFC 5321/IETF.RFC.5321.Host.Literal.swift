import ASCII
public import Byte
public import IETF_RFC_4291
public import IETF_RFC_791

extension IETF.RFC.`5321`.Host {

    @frozen public enum Literal: Hashable {

        case ipv4(IETF.RFC.`791`.IPv4.Address)

        case ipv6(IETF.RFC.`4291`.IPv6.Address)

        case general(General)
    }
}

extension IETF.RFC.`5321`.Host.Literal {

    static let tag = "IPv6:"

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let all = [Byte](bytes)
        guard
            all.count >= 2,
            all.first == ASCII.Code.leftSquareBracket.byte,
            all.last == ASCII.Code.rightSquareBracket.byte
        else {
            throw Error.missingBrackets
        }
        let content = all.dropFirst().dropLast()

        if content.hasPrefix(caseInsensitive: Self.tag) {
            do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
                self = .ipv6(try IETF.RFC.`4291`.IPv6.Address(ascii: content.dropFirst(Self.tag.utf8.count)))
            } catch {
                throw Error.invalidIPv6(error)
            }
        } else if let colon = content.firstIndex(of: ASCII.Code.colon.byte) {
            self = .general(
                try General(
                    tag: String(decoding: content[..<colon].lazy.map({ $0.bitPattern }), as: UTF8.self),
                    content: String(decoding: content[(colon + 1)...].lazy.map({ $0.bitPattern }), as: UTF8.self)
                )
            )
        } else {
            do throws(IETF.RFC.`791`.IPv4.Address.Error) {
                self = .ipv4(try IETF.RFC.`791`.IPv4.Address(ascii: Self.decimal(content)))
            } catch {
                throw Error.invalidIPv4(error)
            }
        }
    }

    private static func decimal(_ bytes: ArraySlice<Byte>) -> [Byte] {
        let numbers = bytes.split(separator: ASCII.Code.period.byte, omittingEmptySubsequences: false)
        let trimmed = numbers.map { number -> ArraySlice<Byte> in
            guard number.count <= 3 else { return number }
            let digits = number.drop { $0 == ASCII.Code.`0`.byte }
            return digits.isEmpty ? number.suffix(1) : digits
        }
        return [Byte](trimmed.joined(separator: [ASCII.Code.period.byte]))
    }
}

extension IETF.RFC.`5321`.Host.Literal: CustomStringConvertible {

    public var description: String {
        switch self {
        case .ipv4(let address): "[\(address)]"
        case .ipv6(let address): "[\(Self.tag)\(address)]"
        case .general(let literal): "[\(literal)]"
        }
    }
}

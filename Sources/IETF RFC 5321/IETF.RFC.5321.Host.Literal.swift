import ASCII
public import Byte
public import IETF_RFC_4291
public import IETF_RFC_791

extension IETF.RFC.`5321`.Host {

    @frozen public enum Literal: Hashable {

        case ipv4(IETF.RFC.`791`.IPv4.Address)

        case ipv6(IETF.RFC.`4291`.IPv6.Address)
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
        } else {
            do throws(IETF.RFC.`791`.IPv4.Address.Error) {
                self = .ipv4(try IETF.RFC.`791`.IPv4.Address(ascii: content))
            } catch {
                throw Error.invalidIPv4(error)
            }
        }
    }
}

extension IETF.RFC.`5321`.Host.Literal: CustomStringConvertible {

    public var description: String {
        switch self {
        case .ipv4(let address): "[\(address)]"
        case .ipv6(let address): "[\(Self.tag)\(address)]"
        }
    }
}

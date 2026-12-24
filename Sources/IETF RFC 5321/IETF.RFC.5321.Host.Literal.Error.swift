public import Byte
public import IETF_RFC_4291
public import IETF_RFC_791

extension IETF.RFC.`5321`.Host.Literal {

    @frozen public enum Error: Swift::Error, Hashable {

        case missingBrackets

        case invalidIPv4(_ error: IETF.RFC.`791`.IPv4.Address.Error)

        case invalidIPv6(_ error: IETF.RFC.`4291`.IPv6.Address.Error)

        case invalidTag(_ tag: String)

        case emptyContent

        case invalidContent(_ byte: Byte)
    }
}

public import IETF_RFC_1123

extension IETF.RFC.`5321`.Host {

    @frozen public enum Error: Swift::Error, Hashable {

        case invalidDomain(_ error: IETF.RFC.`1123`.Domain.Error)

        case invalidLiteral(_ error: Literal.Error)
    }
}

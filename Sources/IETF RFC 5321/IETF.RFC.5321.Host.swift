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
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        if bytes.first == ASCII.Code.leftSquareBracket.byte {
            do throws(Literal.Error) {
                self = .literal(try Literal(ascii: bytes))
            } catch {
                throw Error.invalidLiteral(error)
            }
        } else {
            do throws(IETF.RFC.`1123`.Domain.Error) {
                self = .domain(try IETF.RFC.`1123`.Domain(ascii: bytes))
            } catch {
                throw Error.invalidDomain(error)
            }
        }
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

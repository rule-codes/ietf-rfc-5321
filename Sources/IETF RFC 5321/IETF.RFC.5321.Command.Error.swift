public import Byte

extension IETF.RFC.`5321`.Command {

    @frozen public enum Error: Swift::Error, Hashable {

        case tooLong(_ length: Int)

        case unterminated

        case invalidByte(_ byte: Byte)

        case unrecognized(_ verb: String)

        case missingArgument

        case unexpectedArgument

        case invalidHost(_ error: IETF.RFC.`5321`.Host.Error)

        case invalidPath(_ error: IETF.RFC.`5321`.Path.Error)

        case invalidParameter(_ error: IETF.RFC.`5321`.Parameter.Error)

        case invalidArgument(_ error: IETF.RFC.`5321`.Argument.Error)
    }
}

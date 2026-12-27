import ASCII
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

extension IETF.RFC.`5321`.Command.Error {

    public var code: IETF.RFC.`5321`.Reply.Code {
        switch self {
        case .tooLong, .unterminated, .unrecognized: .unrecognizedCommand

        case .invalidByte(let byte): ASCII.Validation.isASCII(byte.bitPattern) ? .invalidParameters : .unrecognizedCommand

        case .missingArgument, .unexpectedArgument, .invalidHost, .invalidPath, .invalidParameter, .invalidArgument:
            .invalidParameters
        }
    }
}

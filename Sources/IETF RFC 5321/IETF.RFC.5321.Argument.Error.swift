public import Byte

extension IETF.RFC.`5321`.Argument {

    @frozen public enum Error: Swift::Error, Hashable {

        case unterminated

        case trailingText

        case invalidByte(_ byte: Byte)
    }
}

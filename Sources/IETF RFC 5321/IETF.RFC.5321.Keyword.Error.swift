public import Byte

extension IETF.RFC.`5321`.Keyword {

    @frozen public enum Error: Swift::Error, Hashable {

        case empty

        case invalidByte(_ byte: Byte)
    }
}

public import Byte

extension IETF.RFC.`5321`.Parameter {

    @frozen public enum Error: Swift::Error, Hashable {

        case invalidKeyword(_ error: IETF.RFC.`5321`.Keyword.Error)

        case emptyValue

        case invalidByte(_ byte: Byte)
    }
}

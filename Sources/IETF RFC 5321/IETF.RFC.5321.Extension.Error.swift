public import Byte

extension IETF.RFC.`5321`.Extension {

    @frozen public enum Error: Swift::Error, Hashable {

        case emptyParameter

        case invalidByte(_ byte: Byte)

        case tooLong(_ length: Int)
    }
}

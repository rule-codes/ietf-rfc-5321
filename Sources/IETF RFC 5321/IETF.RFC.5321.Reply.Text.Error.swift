public import Byte

extension IETF.RFC.`5321`.Reply.Text {

    @frozen public enum Error: Swift::Error, Hashable {

        case invalidByte(_ byte: Byte)

        case tooLong(_ length: Int)
    }
}

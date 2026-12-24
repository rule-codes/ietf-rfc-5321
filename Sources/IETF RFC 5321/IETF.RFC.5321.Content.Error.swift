extension IETF.RFC.`5321`.Content {

    @frozen public enum Error: Swift::Error, Hashable {

        case loneCarriageReturn

        case loneLineFeed

        case lineTooLong

        case eightBitByte
    }
}

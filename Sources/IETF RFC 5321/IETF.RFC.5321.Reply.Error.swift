extension IETF.RFC.`5321`.Reply {

    @frozen public enum Error: Swift::Error, Hashable {

        case lineTooLong

        case loneLineFeed

        case invalidCode

        case invalidSeparator

        case codeChanged(from: Code, to: Code)

        case invalidText(_ error: Text.Error)
    }
}

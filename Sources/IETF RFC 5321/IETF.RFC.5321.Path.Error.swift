extension IETF.RFC.`5321`.Path {

    @frozen public enum Error: Swift::Error, Hashable {

        case missingBrackets

        case trailingText

        case tooLong(_ length: Int)

        case invalidRoute

        case invalidMailbox(_ error: IETF.RFC.`5321`.Mailbox.Error)
    }
}

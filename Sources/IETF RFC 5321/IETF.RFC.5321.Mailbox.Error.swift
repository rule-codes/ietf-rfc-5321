extension IETF.RFC.`5321`.Mailbox {

    @frozen public enum Error: Swift::Error, Hashable {

        case missingAtSign

        case tooLong(_ length: Int)

        case invalidLocalPart(_ error: IETF.RFC.`5321`.EmailAddress.LocalPart.Error)

        case invalidHost(_ error: IETF.RFC.`5321`.Host.Error)
    }
}

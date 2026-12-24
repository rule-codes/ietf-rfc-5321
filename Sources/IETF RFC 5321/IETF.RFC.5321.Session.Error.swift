extension IETF.RFC.`5321`.Session {

    public enum Error: Swift::Error, Hashable {

        case badSequence
    }
}

extension IETF.RFC.`5321`.Session.Error {

    public var code: IETF.RFC.`5321`.Reply.Code {
        .badSequence
    }
}

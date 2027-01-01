extension IETF.RFC.`5321`.Reply.Code {

    public static let systemStatus = Self(known: 211)

    public static let help = Self(known: 214)

    public static let ready = Self(known: 220)

    public static let closing = Self(known: 221)

    public static let completed = Self(known: 250)

    public static let forwarding = Self(known: 251)

    public static let unverified = Self(known: 252)

    public static let startInput = Self(known: 354)

    public static let unavailable = Self(known: 421)

    public static let mailboxBusy = Self(known: 450)

    public static let localError = Self(known: 451)

    public static let insufficientStorage = Self(known: 452)

    public static let parametersNotAccommodated = Self(known: 455)

    public static let unrecognizedCommand = Self(known: 500)

    public static let invalidParameters = Self(known: 501)

    public static let commandNotImplemented = Self(known: 502)

    public static let badSequence = Self(known: 503)

    public static let parameterNotImplemented = Self(known: 504)

    public static let hostDoesNotAcceptMail = Self(known: 521)

    public static let mailboxUnavailable = Self(known: 550)

    public static let userNotLocal = Self(known: 551)

    public static let exceededStorage = Self(known: 552)

    public static let mailboxNameNotAllowed = Self(known: 553)

    public static let transactionFailed = Self(known: 554)

    public static let parametersNotRecognized = Self(known: 555)

    public static let domainDoesNotAcceptMail = Self(known: 556)
}

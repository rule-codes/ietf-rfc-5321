extension IETF.RFC.`5321`.Command {

    @frozen public struct Replies: Hashable {

        public let intermediate: [IETF.RFC.`5321`.Reply.Code]

        public let success: [IETF.RFC.`5321`.Reply.Code]

        public let error: [IETF.RFC.`5321`.Reply.Code]

        init(
            intermediate: [IETF.RFC.`5321`.Reply.Code] = [],
            success: [IETF.RFC.`5321`.Reply.Code] = [],
            error: [IETF.RFC.`5321`.Reply.Code] = []
        ) {
            self.intermediate = intermediate
            self.success = success
            self.error = error
        }
    }
}

extension IETF.RFC.`5321`.Command.Replies {

    public static let connection = Self(success: [.ready], error: [.hostDoesNotAcceptMail, .transactionFailed])

    public static let content = Self(
        success: [.completed],
        error: [
            .exceededStorage, .transactionFailed, .localError, .insufficientStorage, .mailboxBusy,
            .mailboxUnavailable,
        ]
    )

    public static let unusual = Self(error: [.unrecognizedCommand, .invalidParameters, .unavailable])
}

extension IETF.RFC.`5321`.Command {

    public var replies: Replies {
        switch self {
        case .ehlo, .helo:
            Replies(
                success: [.completed],
                error: [.parameterNotImplemented, .mailboxUnavailable, .commandNotImplemented]
            )

        case .mail:
            Replies(
                success: [.completed],
                error: [
                    .exceededStorage, .localError, .insufficientStorage, .mailboxUnavailable,
                    .mailboxNameNotAllowed, .badSequence, .parametersNotAccommodated, .parametersNotRecognized,
                ]
            )

        case .rcpt:
            Replies(
                success: [.completed, .forwarding],
                error: [
                    .mailboxUnavailable, .userNotLocal, .exceededStorage, .mailboxNameNotAllowed, .mailboxBusy,
                    .localError, .insufficientStorage, .badSequence, .parametersNotAccommodated,
                    .parametersNotRecognized, .domainDoesNotAcceptMail,
                ]
            )

        case .data: Replies(intermediate: [.startInput], error: [.badSequence, .transactionFailed])

        case .rset, .noop: Replies(success: [.completed])

        case .vrfy:
            Replies(
                success: [.completed, .forwarding, .unverified],
                error: [
                    .mailboxUnavailable, .userNotLocal, .mailboxNameNotAllowed, .commandNotImplemented,
                    .parameterNotImplemented,
                ]
            )

        case .expn:
            Replies(
                success: [.completed, .unverified],
                error: [
                    .mailboxUnavailable, .unrecognizedCommand, .commandNotImplemented, .parameterNotImplemented,
                ]
            )

        case .help:
            Replies(success: [.systemStatus, .help], error: [.commandNotImplemented, .parameterNotImplemented])

        case .quit: Replies(success: [.closing])
        }
    }
}

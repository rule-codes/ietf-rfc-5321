extension IETF.RFC.`5321`.Reply.Code {

    public var text: IETF.RFC.`5321`.Reply.Text? {
        let words: String? =
            switch self {
            case .systemStatus: "System status, or system help reply"
            case .help: "Help message"
            case .ready: "Service ready"
            case .closing: "Service closing transmission channel"
            case .completed: "Requested mail action okay, completed"
            case .forwarding: "User not local; will forward to"
            case .unverified: "Cannot VRFY user, but will accept message and attempt delivery"
            case .startInput: "Start mail input; end with <CRLF>.<CRLF>"
            case .unavailable: "Service not available, closing transmission channel"
            case .mailboxBusy: "Requested mail action not taken: mailbox unavailable"
            case .localError: "Requested action aborted: error in processing"
            case .insufficientStorage: "Requested action not taken: insufficient system storage"
            case .parametersNotAccommodated: "Server unable to accommodate parameters"
            case .unrecognizedCommand: "Syntax error, command unrecognized"
            case .invalidParameters: "Syntax error in parameters or arguments"
            case .commandNotImplemented: "Command not implemented"
            case .badSequence: "Bad sequence of commands"
            case .parameterNotImplemented: "Command parameter not implemented"
            case .hostDoesNotAcceptMail: "Host does not accept mail"
            case .mailboxUnavailable: "Requested action not taken: mailbox unavailable"
            case .userNotLocal: "User not local; please try"
            case .exceededStorage: "Requested mail action aborted: exceeded storage allocation"
            case .mailboxNameNotAllowed: "Requested action not taken: mailbox name not allowed"
            case .transactionFailed: "Transaction failed"
            case .parametersNotRecognized: "MAIL FROM/RCPT TO parameters not recognized or not implemented"
            case .domainDoesNotAcceptMail: "Domain does not accept mail"
            default: nil
            }
        return words.map(IETF.RFC.`5321`.Reply.Text.init(known:))
    }

    public var recipientClass: Class {
        self == .exceededStorage ? .transientNegative : self.class
    }
}

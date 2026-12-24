extension IETF.RFC.`5321` {

    public struct Session: Hashable, Sendable {

        public private(set) var isInitialized = false

        public private(set) var reversePath: Path.Reverse?

        public private(set) var parameters: [Parameter] = []

        public private(set) var recipients: [Envelope.Recipient] = []

        public private(set) var isReceivingData = false

        public private(set) var isClosed = false

        public init() {}
    }
}

extension IETF.RFC.`5321`.Session {

    public func allows(_ command: IETF.RFC.`5321`.Command) -> Bool {
        guard !isClosed, !isReceivingData else { return false }
        switch command {
        case .mail: return isInitialized && reversePath == nil
        case .rcpt: return reversePath != nil
        case .data: return !recipients.isEmpty
        case .ehlo, .helo, .rset, .noop, .quit, .vrfy, .expn, .help: return true
        }
    }

    public mutating func accept(_ command: IETF.RFC.`5321`.Command) throws(Error) {
        guard allows(command) else { throw Error.badSequence }
        switch command {
        case .ehlo, .helo:
            clear()
            isInitialized = true

        case .mail(let reversePath, let parameters):
            self.reversePath = reversePath
            self.parameters = parameters

        case .rcpt(let path, let parameters):
            recipients.append(IETF.RFC.`5321`.Envelope.Recipient(path, parameters: parameters))

        case .data: isReceivingData = true

        case .rset: clear()

        case .quit:
            clear()
            isClosed = true

        case .noop, .vrfy, .expn, .help: break
        }
    }

    public mutating func endData() throws(Error) -> IETF.RFC.`5321`.Envelope {
        guard isReceivingData, let reversePath else { throw Error.badSequence }
        let envelope: IETF.RFC.`5321`.Envelope
        do throws(IETF.RFC.`5321`.Envelope.Error) {
            envelope = try IETF.RFC.`5321`.Envelope(from: reversePath, parameters: parameters, to: recipients)
        } catch {
            throw Error.badSequence
        }
        clear()
        return envelope
    }

    private mutating func clear() {
        reversePath = nil
        parameters = []
        recipients = []
        isReceivingData = false
    }
}

extension IETF.RFC.`5321` {

    public struct Envelope: Hashable, Sendable {

        public let reversePath: Path.Reverse

        public let parameters: [Parameter]

        public let recipients: [Recipient]

        public init(
            from reversePath: Path.Reverse,
            parameters: [Parameter] = [],
            to recipients: [Recipient]
        ) throws(Error) {
            guard !recipients.isEmpty else { throw Error.noRecipients }
            self.reversePath = reversePath
            self.parameters = parameters
            self.recipients = recipients
        }
    }
}

extension IETF.RFC.`5321`.Envelope {

    public var forwardPaths: [IETF.RFC.`5321`.Path.Forward] {
        recipients.map({ $0.path })
    }

    public func expanding(
        alias: IETF.RFC.`5321`.Path.Forward,
        into members: [Recipient]
    ) throws(Error) -> Self {
        try Self(
            from: reversePath,
            parameters: parameters,
            to: recipients.flatMap { $0.path == alias ? members : [$0] }
        )
    }

    public func expanding(
        listInto members: [Recipient],
        administrator: IETF.RFC.`5321`.Mailbox
    ) throws(Error) -> Self {
        try Self(from: .mailbox(administrator), parameters: parameters, to: members)
    }

    public var notification: Self? {
        guard case .mailbox(let mailbox) = reversePath else { return nil }
        do throws(Error) {
            return try Self(from: .null, to: [Recipient(.mailbox(mailbox))])
        } catch {
            return nil
        }
    }

    public func divided(by limit: IETF.RFC.`5321`.Limit = .recipients) -> [Self] {
        var parts: [Self] = []
        var rest = recipients[...]
        while !rest.isEmpty {
            let part = limit.window(of: rest)
            do throws(Error) {
                parts.append(try Self(from: reversePath, parameters: parameters, to: Array(part)))
            } catch {
                break
            }
            rest = rest.dropFirst(part.count)
        }
        return parts
    }
}

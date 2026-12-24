extension IETF.RFC.`5321`.Envelope {

    public struct Recipient: Hashable, Sendable {

        public let path: IETF.RFC.`5321`.Path.Forward

        public let parameters: [IETF.RFC.`5321`.Parameter]

        public init(_ path: IETF.RFC.`5321`.Path.Forward, parameters: [IETF.RFC.`5321`.Parameter] = []) {
            self.path = path
            self.parameters = parameters
        }
    }
}

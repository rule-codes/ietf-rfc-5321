extension IETF.RFC.`5321` {

    @frozen public enum Timeout: Hashable, CaseIterable {

        case greeting

        case mail

        case recipient

        case dataInitiation

        case dataBlock

        case dataTermination

        case command
    }
}

extension IETF.RFC.`5321`.Timeout {

    public var duration: Duration {
        switch self {
        case .greeting, .mail, .recipient, .command: .seconds(300)
        case .dataInitiation: .seconds(120)
        case .dataBlock: .seconds(180)
        case .dataTermination: .seconds(600)
        }
    }
}

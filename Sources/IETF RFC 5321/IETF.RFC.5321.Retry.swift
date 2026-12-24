extension IETF.RFC.`5321` {

    @frozen public enum Retry: Hashable, CaseIterable {

        case interval

        case giveUp
    }
}

extension IETF.RFC.`5321`.Retry {

    public var duration: Duration {
        switch self {
        case .interval: .seconds(30 * 60)
        case .giveUp: .seconds(5 * 24 * 60 * 60)
        }
    }
}

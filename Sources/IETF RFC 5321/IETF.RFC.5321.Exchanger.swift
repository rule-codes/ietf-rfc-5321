public import IETF_RFC_1035

extension IETF.RFC.`5321` {

    public enum Exchanger {}
}

extension IETF.RFC.`5321`.Exchanger {

    public static func hosts(
        for domain: IETF.RFC.`1035`.Domain,
        records: some Swift.Sequence<IETF.RFC.`1035`.ResourceRecord.Data>,
        relayingAs names: some Swift.Sequence<IETF.RFC.`1035`.Domain> = [IETF.RFC.`1035`.Domain](),
        using generator: inout some RandomNumberGenerator
    ) throws(Error) -> [IETF.RFC.`1035`.Domain] {
        var exchangers: [(preference: UInt16, host: IETF.RFC.`1035`.Domain)] = []
        for record in records {
            guard case .mx(let preference, let exchange) = record else { continue }
            exchangers.append((preference, exchange))
        }
        if exchangers.isEmpty {
            exchangers = [(0, domain)]
        }

        let own = Set(names)
        if let lowest = exchangers.lazy.filter({ own.contains($0.host) }).map({ $0.preference }).min() {
            exchangers.removeAll { $0.preference >= lowest }
        }
        guard !exchangers.isEmpty else { throw .noHostLeft }

        return exchangers.shuffled(using: &generator)
            .enumerated()
            .sorted { ($0.element.preference, $0.offset) < ($1.element.preference, $1.offset) }
            .map({ $0.element.host })
    }
}

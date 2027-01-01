import IETF_RFC_1035
import IETF_RFC_5321
import Random
import Testing

@Suite
struct `IETF.RFC.5321.Exchanger Tests` {

    private func domain(_ name: String) throws -> IETF.RFC.`1035`.Domain {
        try .init(name)
    }

    private func mx(
        _ preference: UInt16,
        _ name: String
    ) throws -> IETF.RFC.`1035`.ResourceRecord.Data {
        .mx(preference: preference, exchange: try domain(name))
    }

    private func hosts(
        _ records: [IETF.RFC.`1035`.ResourceRecord.Data],
        relayingAs names: [String] = [],
        seed: UInt64 = 0
    ) throws -> [String] {
        var generator = Random.Splitmix64(seed: seed)
        return try IETF.RFC.`5321`.Exchanger.hosts(
            for: domain("example.org"),
            records: records,
            relayingAs: try names.map(domain),
            using: &generator
        ).map(\.name)
    }

    @Test(.tags(.`section 5.1`))
    func `the lowest preference number comes first`() throws {
        let records = [try mx(30, "c.example"), try mx(10, "a.example"), try mx(20, "b.example")]

        #expect(try hosts(records) == ["a.example", "b.example", "c.example"])
    }

    @Test(.tags(.`section 5.1`))
    func `equal preferences come in an order the generator decides`() throws {
        let records = [try mx(10, "a.example"), try mx(10, "b.example"), try mx(20, "c.example")]
        let orders = try Set((0..<64).map { try hosts(records, seed: $0) })

        #expect(
            orders == [
                ["a.example", "b.example", "c.example"],
                ["b.example", "a.example", "c.example"],
            ]
        )
        #expect(try hosts(records, seed: 7) == hosts(records, seed: 7))
    }

    @Test(.tags(.`section 5.1`))
    func `without an MX record the domain itself is the host`() throws {
        #expect(try hosts([]) == ["example.org"])
        #expect(try hosts([.cname(domain("other.example"))]) == ["example.org"])
    }

    @Test(.tags(.`section 5.1`))
    func `a relay drops its own preference and every higher number`() throws {
        let records = [
            try mx(10, "a.example"), try mx(20, "Relay.example"),
            try mx(20, "b.example"), try mx(30, "c.example"),
        ]

        #expect(try hosts(records, relayingAs: ["relay.example"]) == ["a.example"])
        #expect(try hosts(records, relayingAs: ["c.example", "relay.example"]) == ["a.example"])
    }

    @Test(.tags(.`section 5.1`))
    func `a relay with no record left has an error`() throws {
        let records = [try mx(10, "relay.example"), try mx(20, "a.example")]

        #expect(throws: IETF.RFC.`5321`.Exchanger.Error.noHostLeft) {
            try hosts(records, relayingAs: ["relay.example"])
        }
        #expect(throws: IETF.RFC.`5321`.Exchanger.Error.noHostLeft) {
            try hosts([], relayingAs: ["example.org"])
        }
    }
}

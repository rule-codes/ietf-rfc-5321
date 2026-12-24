#if RFC_5322
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321` {

        @frozen public struct Stamp: Hashable {

            public let from: ExtendedDomain

            public let by: ExtendedDomain

            public let via: Link?

            public let with: `Protocol`?

            public let id: ID?

            public let recipient: Recipient?

            public let clauses: [Clause]

            public let date: IETF.RFC.`5322`.DateTime

            public init(
                from: ExtendedDomain,
                by: ExtendedDomain,
                via: Link? = nil,
                with: `Protocol`? = nil,
                id: ID? = nil,
                recipient: Recipient? = nil,
                clauses: [Clause] = [],
                date: IETF.RFC.`5322`.DateTime
            ) throws(Error) {
                let year = date.components.year
                guard (1000...9999).contains(year) else { throw .invalidYear(year) }
                self.from = from
                self.by = by
                self.via = via
                self.with = with
                self.id = id
                self.recipient = recipient
                self.clauses = clauses
                self.date = date
            }
        }
    }
#endif

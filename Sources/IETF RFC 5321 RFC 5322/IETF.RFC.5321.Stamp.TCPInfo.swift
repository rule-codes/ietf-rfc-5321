#if RFC_5322
    public import IETF_RFC_1123
    public import IETF_RFC_5321

    extension IETF.RFC.`5321`.Stamp {

        @frozen public struct TCPInfo: Hashable {

            public let domain: IETF.RFC.`1123`.Domain?

            public let address: IETF.RFC.`5321`.Host.Literal

            public init(domain: IETF.RFC.`1123`.Domain? = nil, address: IETF.RFC.`5321`.Host.Literal) {
                self.domain = domain
                self.address = address
            }
        }
    }

    extension IETF.RFC.`5321`.Stamp.TCPInfo: CustomStringConvertible {

        public var description: String {
            guard let domain else { return address.description }
            return "\(domain.name) \(address)"
        }
    }
#endif

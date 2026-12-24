#if RFC_5322
    public import IETF_RFC_5321

    extension IETF.RFC.`5321`.Stamp {

        @frozen public struct ExtendedDomain: Hashable {

            public let host: IETF.RFC.`5321`.Host

            public let connection: TCPInfo?

            public init(
                _ host: IETF.RFC.`5321`.Host,
                connection: TCPInfo? = nil
            ) throws(IETF.RFC.`5321`.Stamp.Error) {
                if case .literal = host, connection == nil { throw .missingConnection }
                self.host = host
                self.connection = connection
            }
        }
    }

    extension IETF.RFC.`5321`.Stamp.ExtendedDomain: CustomStringConvertible {

        public var description: String {
            guard let connection else { return host.description }
            return "\(host) (\(connection))"
        }
    }
#endif

#if RFC_5322
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.Stamp {

        @frozen public struct Clause: Hashable {

            public let name: IETF.RFC.`5322`.Atom

            public let value: IETF.RFC.`5322`.Word

            public init(
                _ name: IETF.RFC.`5322`.Atom,
                value: IETF.RFC.`5322`.Word
            ) throws(IETF.RFC.`5321`.Stamp.Error) {
                guard !Self.reserved.contains(name.text.lowercased()) else { throw .reservedName(name.text) }
                self.name = name
                self.value = value
            }
        }
    }

    extension IETF.RFC.`5321`.Stamp.Clause {

        private static var reserved: [String] { ["from", "by", "via", "with", "id", "for"] }
    }

    extension IETF.RFC.`5321`.Stamp.Clause: CustomStringConvertible {

        public var description: String {
            "\(name) \(value)"
        }
    }
#endif

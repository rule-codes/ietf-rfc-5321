#if RFC_5322
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.Stamp {

        @frozen public struct Link: Hashable {

            public let name: String

            private init(registered name: String) {
                self.name = name
            }

            public init(_ atom: IETF.RFC.`5322`.Atom) {
                let registered = [Self.tcp]
                self = registered.first { $0.name.lowercased() == atom.text.lowercased() } ?? Self(registered: atom.text)
            }
        }
    }

    extension IETF.RFC.`5321`.Stamp.Link {

        public static var tcp: Self { Self(registered: "TCP") }

        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.name.lowercased() == rhs.name.lowercased()
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(name.lowercased())
        }
    }

    extension IETF.RFC.`5321`.Stamp.Link: CustomStringConvertible {

        public var description: String {
            name
        }
    }
#endif

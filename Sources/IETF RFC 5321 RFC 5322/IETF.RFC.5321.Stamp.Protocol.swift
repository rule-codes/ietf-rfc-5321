#if RFC_5322
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.Stamp {

        @frozen public struct `Protocol`: Hashable {

            public let name: String

            private init(registered name: String) {
                self.name = name
            }

            public init(_ atom: IETF.RFC.`5322`.Atom) {
                let registered = [Self.smtp, Self.esmtp]
                self = registered.first { $0.name.lowercased() == atom.text.lowercased() } ?? Self(registered: atom.text)
            }
        }
    }

    extension IETF.RFC.`5321`.Stamp.`Protocol` {

        public static var smtp: Self { Self(registered: "SMTP") }

        public static var esmtp: Self { Self(registered: "ESMTP") }

        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.name.lowercased() == rhs.name.lowercased()
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(name.lowercased())
        }
    }

    extension IETF.RFC.`5321`.Stamp.`Protocol`: CustomStringConvertible {

        public var description: String {
            name
        }
    }
#endif

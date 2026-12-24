#if RFC_5322
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.Stamp {

        @frozen public enum ID: Hashable {

            case atom(IETF.RFC.`5322`.Atom)

            case message(IETF.RFC.`5322`.Message.ID)
        }
    }

    extension IETF.RFC.`5321`.Stamp.ID: CustomStringConvertible {

        public var description: String {
            switch self {
            case .atom(let atom): atom.text
            case .message(let identifier): identifier.description
            }
        }
    }
#endif

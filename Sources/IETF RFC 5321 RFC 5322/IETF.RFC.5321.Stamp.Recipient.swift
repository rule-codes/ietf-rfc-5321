#if RFC_5322
    public import IETF_RFC_5321

    extension IETF.RFC.`5321`.Stamp {

        @frozen public enum Recipient: Hashable {

            case path(IETF.RFC.`5321`.Path.Forward)

            case mailbox(IETF.RFC.`5321`.Mailbox)
        }
    }

    extension IETF.RFC.`5321`.Stamp.Recipient: CustomStringConvertible {

        public var description: String {
            switch self {
            case .path(let path): path.description
            case .mailbox(let mailbox): mailbox.description
            }
        }
    }
#endif

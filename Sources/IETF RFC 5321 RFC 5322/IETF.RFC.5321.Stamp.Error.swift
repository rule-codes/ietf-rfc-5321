#if RFC_5322
    public import Byte
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.Stamp {

        @frozen public enum Error: Swift::Error, Hashable {

            case missingName

            case missingFrom

            case missingBy

            case missingDate

            case missingValue(_ clause: String)

            case repeatedClause(_ clause: String)

            case reservedName(_ name: String)

            case missingConnection

            case unexpectedByte(_ byte: Byte)

            case unterminated

            case tooLong(_ length: Int)

            case invalidYear(_ year: Int)

            case invalidHost(_ error: IETF.RFC.`5321`.Host.Error)

            case invalidPath(_ error: IETF.RFC.`5321`.Path.Error)

            case invalidMailbox(_ error: IETF.RFC.`5321`.Mailbox.Error)

            case invalidToken(_ error: IETF.RFC.`5322`.Token.Error)

            case invalidID(_ error: IETF.RFC.`5322`.Message.ID.Error)

            case invalidDate(_ error: IETF.RFC.`5322`.DateTime.Error)
        }
    }
#endif

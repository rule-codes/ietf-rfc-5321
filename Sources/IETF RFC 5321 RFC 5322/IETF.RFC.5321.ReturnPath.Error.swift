#if RFC_5322
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.ReturnPath {

        @frozen public enum Error: Swift::Error, Hashable {

            case missingName

            case missingPath

            case trailingText

            case invalidPath(_ error: IETF.RFC.`5321`.Path.Error)

            case invalidToken(_ error: IETF.RFC.`5322`.Token.Error)
        }
    }
#endif

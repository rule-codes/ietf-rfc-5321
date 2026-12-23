extension IETF.RFC.`5321`.Reply.Code {

    @frozen public enum Subject: Hashable {

        case syntax

        case information

        case connections

        case unspecified

        case mailSystem
    }
}

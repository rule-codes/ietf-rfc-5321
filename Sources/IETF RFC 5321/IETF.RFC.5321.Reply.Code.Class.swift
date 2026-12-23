extension IETF.RFC.`5321`.Reply.Code {

    @frozen public enum Class: Hashable {

        case positiveCompletion

        case positiveIntermediate

        case transientNegative

        case permanentNegative
    }
}

extension IETF.RFC.`5321`.EmailAddress.LocalPart {

    @usableFromInline package enum Format: Hashable, Sendable {
        case dotAtom
        case quoted
    }
}

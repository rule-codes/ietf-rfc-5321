extension IETF.RFC.`5321`.Content.Line {

    @usableFromInline enum Step {

        case text

        case held

        case end
    }
}

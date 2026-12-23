public import IETF_RFC_1123

extension IETF.RFC.`5321` {

    @frozen public enum Command: Hashable {

        case ehlo(Host)

        case helo(IETF.RFC.`1123`.Domain)

        case mail(from: Path.Reverse, [Parameter] = [])

        case rcpt(to: Path.Forward, [Parameter] = [])

        case data

        case rset

        case noop(Argument? = nil)

        case quit

        case vrfy(Argument)

        case expn(Argument)

        case help(Argument? = nil)
    }
}

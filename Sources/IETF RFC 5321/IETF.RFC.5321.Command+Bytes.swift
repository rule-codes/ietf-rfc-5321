public import Byte
import IETF_RFC_1123

extension IETF.RFC.`5321`.Command {

    var text: String {
        switch self {
        case .ehlo(let host): "EHLO \(host)"
        case .helo(let domain): "HELO \(domain.name)"
        case .mail(let path, let parameters): "MAIL FROM:\(path)\(Self.text(parameters))"
        case .rcpt(let path, let parameters): "RCPT TO:\(path)\(Self.text(parameters))"
        case .data: "DATA"
        case .rset: "RSET"
        case .noop(let argument): "NOOP\(Self.text(argument))"
        case .quit: "QUIT"
        case .vrfy(let argument): "VRFY\(Self.text(argument))"
        case .expn(let argument): "EXPN\(Self.text(argument))"
        case .help(let argument): "HELP\(Self.text(argument))"
        }
    }

    private static func text(_ parameters: [IETF.RFC.`5321`.Parameter]) -> String {
        parameters.reduce(into: "") { $0 += " \($1)" }
    }

    private static func text(_ argument: IETF.RFC.`5321`.Argument?) -> String {
        argument.map { " \(String(decoding: $0.line, as: UTF8.self))" } ?? ""
    }
}

extension [Byte] {

    public init(
        _ command: IETF.RFC.`5321`.Command,
        limit: IETF.RFC.`5321`.Limit = .commandLine
    ) throws(IETF.RFC.`5321`.Command.Error) {
        let line = "\(command.text)\r\n".utf8
        guard limit.allows(line.count) else { throw .tooLong(line.count) }
        self = line.map(Byte.init(bitPattern:))
    }
}

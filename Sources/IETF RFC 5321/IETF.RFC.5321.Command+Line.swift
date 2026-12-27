import ASCII
public import Byte
import IETF_RFC_1123

extension IETF.RFC.`5321`.Command {

    public init<Bytes: Swift::Collection>(
        ascii bytes: Bytes,
        limit: IETF.RFC.`5321`.Limit = .commandLine
    ) throws(Error) where Bytes.Element == Byte {
        let line = [Byte](bytes)
        guard limit.allows(line.count) else { throw Error.tooLong(line.count) }
        guard line.last == ASCII.Code.lf.byte, line.dropLast().last == ASCII.Code.cr.byte
        else { throw Error.unterminated }

        var text = line.dropLast(2)
        while let last = text.last, last == ASCII.Code.space.byte || last == ASCII.Code.htab.byte {
            text.removeLast()
        }
        if let byte = text.first(where: { !ASCII.Classification.isPrintable($0.bitPattern) }) {
            throw Error.invalidByte(byte)
        }

        let verb = text.prefix { $0 != ASCII.Code.space.byte }
        try self.init(
            verb: String(decoding: verb, as: UTF8.self).uppercased(),
            rest: text.dropFirst(verb.count).dropFirst()
        )
    }

    private init(verb: String, rest: ArraySlice<Byte>) throws(Error) {
        switch verb {
        case "EHLO": self = .ehlo(try Self.host(rest))
        case "HELO": self = .helo(try Self.domain(rest))

        case "MAIL":
            let (path, parameters) = try Self.envelope(rest, after: "FROM:")
            do throws(IETF.RFC.`5321`.Path.Error) {
                self = .mail(from: try IETF.RFC.`5321`.Path.Reverse(ascii: path), parameters)
            } catch {
                throw Error.invalidPath(error)
            }

        case "RCPT":
            let (path, parameters) = try Self.envelope(rest, after: "TO:")
            do throws(IETF.RFC.`5321`.Path.Error) {
                self = .rcpt(to: try IETF.RFC.`5321`.Path.Forward(ascii: path), parameters)
            } catch {
                throw Error.invalidPath(error)
            }

        case "DATA": self = try Self.bare(.data, rest)
        case "RSET": self = try Self.bare(.rset, rest)
        case "QUIT": self = try Self.bare(.quit, rest)
        case "NOOP": self = .noop(rest.isEmpty ? nil : try Self.argument(rest))
        case "HELP": self = .help(rest.isEmpty ? nil : try Self.argument(rest))
        case "VRFY": self = .vrfy(try Self.argument(rest))
        case "EXPN": self = .expn(try Self.argument(rest))
        default: throw Error.unrecognized(verb)
        }
    }

    private static func bare(_ command: Self, _ rest: ArraySlice<Byte>) throws(Error) -> Self {
        guard rest.isEmpty else { throw Error.unexpectedArgument }
        return command
    }

    private static func host(_ rest: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5321`.Host {
        guard !rest.isEmpty else { throw Error.missingArgument }
        do throws(IETF.RFC.`5321`.Host.Error) {
            return try IETF.RFC.`5321`.Host(parsing: rest)
        } catch {
            throw Error.invalidHost(error)
        }
    }

    private static func domain(_ rest: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`1123`.Domain {
        guard !rest.isEmpty else { throw Error.missingArgument }
        do throws(IETF.RFC.`1123`.Domain.Error) {
            return try IETF.RFC.`5321`.Host.domain(parsing: rest)
        } catch {
            throw Error.invalidHost(.invalidDomain(error))
        }
    }

    private static func argument(_ rest: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5321`.Argument {
        guard !rest.isEmpty else { throw Error.missingArgument }
        do throws(IETF.RFC.`5321`.Argument.Error) {
            return try IETF.RFC.`5321`.Argument(line: rest)
        } catch {
            throw Error.invalidArgument(error)
        }
    }

    private static func envelope(
        _ rest: ArraySlice<Byte>,
        after label: String
    ) throws(Error) -> (path: ArraySlice<Byte>, parameters: [IETF.RFC.`5321`.Parameter]) {
        guard rest.hasPrefix(caseInsensitive: label) else { throw Error.missingArgument }
        let text = rest.dropFirst(label.utf8.count)

        let path: ArraySlice<Byte>
        let tail: ArraySlice<Byte>
        do throws(IETF.RFC.`5321`.Path.Error) {
            (path, tail) = try IETF.RFC.`5321`.Path.split(text)
        } catch {
            throw Error.invalidPath(error)
        }

        guard let separator = tail.first else { return (path, []) }
        guard separator == ASCII.Code.space.byte else { throw Error.invalidPath(.trailingText) }

        let words = tail.dropFirst().split(separator: separator, omittingEmptySubsequences: false)
        let parameters = try words.map { (word: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5321`.Parameter in
            do throws(IETF.RFC.`5321`.Parameter.Error) {
                return try IETF.RFC.`5321`.Parameter(parsing: word)
            } catch {
                throw Error.invalidParameter(error)
            }
        }
        return (path, parameters)
    }
}

import ASCII
import Byte
import IETF_RFC_1123

extension IETF.RFC.`5321` {

    public enum Path {}
}

extension IETF.RFC.`5321`.Path {

    static func split(
        _ bytes: ArraySlice<Byte>
    ) throws(Error) -> (path: ArraySlice<Byte>, tail: ArraySlice<Byte>) {
        guard
            bytes.first == ASCII.Code.lessThanSign.byte,
            let (_, tail) = bytes.cut(atUnquoted: ASCII.Code.greaterThanSign.byte)
        else {
            throw Error.missingBrackets
        }
        return (bytes.dropLast(tail.count), tail)
    }

    static func content(of bytes: ArraySlice<Byte>) throws(Error) -> ArraySlice<Byte> {
        guard try split(bytes).tail.isEmpty else { throw Error.trailingText }
        guard IETF.RFC.`5321`.Limit.path.allows(bytes.count) else {
            throw Error.tooLong(bytes.count)
        }
        let content = bytes.dropFirst().dropLast()
        guard content.first == ASCII.Code.commercialAt.byte else { return content }

        guard let colon = content.firstIndex(of: ASCII.Code.colon.byte) else {
            throw Error.invalidRoute
        }
        for hop in content[..<colon].split(separator: ASCII.Code.comma.byte, omittingEmptySubsequences: false) {
            guard hop.first == ASCII.Code.commercialAt.byte else { throw Error.invalidRoute }
            do throws(IETF.RFC.`1123`.Domain.Error) {
                _ = try IETF.RFC.`5321`.Host.domain(parsing: hop.dropFirst())
            } catch {
                throw Error.invalidRoute
            }
        }
        return content[colon...].dropFirst()
    }

    static func mailbox(in content: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5321`.Mailbox {
        do throws(IETF.RFC.`5321`.Mailbox.Error) {
            return try IETF.RFC.`5321`.Mailbox(ascii: content)
        } catch {
            throw Error.invalidMailbox(error)
        }
    }
}

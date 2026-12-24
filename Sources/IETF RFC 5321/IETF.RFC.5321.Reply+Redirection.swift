import ASCII
import Byte

extension IETF.RFC.`5321`.Reply {

    public var forwardPath: IETF.RFC.`5321`.Path.Forward? {
        guard code == .forwarding || code == .userNotLocal else { return nil }
        for line in lines {
            let bytes = line.bytes[...]
            guard let open = bytes.firstIndex(of: ASCII.Code.lessThanSign.byte) else { continue }
            do throws(IETF.RFC.`5321`.Path.Error) {
                let end = try IETF.RFC.`5321`.Path.end(of: bytes[open...])
                return try IETF.RFC.`5321`.Path.Forward(ascii: bytes[open..<end])
            } catch {
                continue
            }
        }
        return nil
    }

    public static func forwarding(to path: IETF.RFC.`5321`.Path.Forward) -> Self {
        redirection(.forwarding, path)
    }

    public static func userNotLocal(tryAt path: IETF.RFC.`5321`.Path.Forward) -> Self {
        redirection(.userNotLocal, path)
    }

    private static func redirection(_ code: Code, _ path: IETF.RFC.`5321`.Path.Forward) -> Self {
        Self(code, Text(known: code.text.map { "\($0) \(path)" } ?? "\(path)"))
    }
}

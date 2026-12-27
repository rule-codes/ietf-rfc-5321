import ASCII
import Byte

extension IETF.RFC.`5321`.Reply {

    public var forwardPath: IETF.RFC.`5321`.Path.Forward? {
        guard code == .forwarding || code == .userNotLocal else { return nil }
        for line in lines {
            let bytes = line.bytes[...]
            guard let open = bytes.firstIndex(of: ASCII.Code.lessThanSign.byte) else { continue }
            do throws(IETF.RFC.`5321`.Path.Error) {
                return try IETF.RFC.`5321`.Path.Forward(ascii: try IETF.RFC.`5321`.Path.split(bytes[open...]).path)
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
        var line = ""
        if let text = code.text { line += "\(text) " }
        line += "\(path)"
        return Self(code, Text(known: line))
    }
}

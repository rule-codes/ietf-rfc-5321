import ASCII
import Byte

extension IETF.RFC.`5321`.Reply {

    @frozen public struct Greeting: Hashable {

        public let host: IETF.RFC.`5321`.Host

        public let text: Text

        public let line: Text
    }
}

extension IETF.RFC.`5321`.Reply.Greeting {

    public init(
        host: IETF.RFC.`5321`.Host,
        text: IETF.RFC.`5321`.Reply.Text = .empty
    ) throws(IETF.RFC.`5321`.Reply.Text.Error) {
        let name = host.description
        let line = text.bytes.isEmpty ? name : "\(name) \(text)"
        self.host = host
        self.text = text
        self.line = try IETF.RFC.`5321`.Reply.Text(line)
    }

    public init?(_ line: IETF.RFC.`5321`.Reply.Text) {
        let bytes = line.bytes
        let space = bytes.firstIndex(of: ASCII.Code.space.byte) ?? bytes.endIndex
        do throws(IETF.RFC.`5321`.Host.Error) {
            self.host = try IETF.RFC.`5321`.Host(ascii: bytes[..<space])
        } catch {
            return nil
        }
        self.text = IETF.RFC.`5321`.Reply.Text(bytes: [Byte](bytes[space...].dropFirst()))
        self.line = line
    }

    public init?(_ reply: IETF.RFC.`5321`.Reply) {
        guard reply.code == .ready || reply.code == .closing || reply.code == .unavailable,
            let first = reply.lines.first
        else { return nil }
        self.init(first)
    }
}

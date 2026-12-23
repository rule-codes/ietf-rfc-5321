public import Byte

extension IETF.RFC.`5321`.Path {

    @frozen public enum Forward: Hashable {

        case administrator

        case mailbox(IETF.RFC.`5321`.Mailbox)
    }
}

extension IETF.RFC.`5321`.Path.Forward {

    static let name = "Postmaster"

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(IETF.RFC.`5321`.Path.Error)
    where Bytes.Element == Byte {
        let path = ArraySlice(bytes)
        let content = try IETF.RFC.`5321`.Path.content(of: path)
        self =
            if path.count == Self.name.utf8.count + 2, content.hasPrefix(caseInsensitive: Self.name) {
                .administrator
            } else {
                .mailbox(try IETF.RFC.`5321`.Path.mailbox(in: content))
            }
    }
}

extension IETF.RFC.`5321`.Path.Forward: CustomStringConvertible {

    public var description: String {
        switch self {
        case .administrator: "<\(Self.name)>"
        case .mailbox(let mailbox): "<\(mailbox)>"
        }
    }
}

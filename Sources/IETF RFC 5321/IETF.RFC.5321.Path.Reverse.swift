public import Byte

extension IETF.RFC.`5321`.Path {

    @frozen public enum Reverse: Hashable {

        case null

        case mailbox(IETF.RFC.`5321`.Mailbox)
    }
}

extension IETF.RFC.`5321`.Path.Reverse {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(IETF.RFC.`5321`.Path.Error)
    where Bytes.Element == Byte {
        let path = ArraySlice(bytes)
        let content = try IETF.RFC.`5321`.Path.content(of: path)
        self =
            if path.count == 2 {
                .null
            } else {
                .mailbox(try IETF.RFC.`5321`.Path.mailbox(in: content))
            }
    }
}

extension IETF.RFC.`5321`.Path.Reverse: CustomStringConvertible {

    public var description: String {
        switch self {
        case .null: "<>"
        case .mailbox(let mailbox): "<\(mailbox)>"
        }
    }
}

import ASCII
public import Byte

extension IETF.RFC.`5321` {

    @frozen public struct Mailbox: Hashable {

        public let localPart: EmailAddress.LocalPart

        public let host: Host

        public init(localPart: EmailAddress.LocalPart, host: Host) throws(Error) {
            let length = localPart.bytes.count + 1 + host.description.utf8.count
            guard length <= EmailAddress.Limits.maxTotalLength else {
                throw Error.tooLong(length)
            }
            self.localPart = localPart
            self.host = host
        }

        public init(_ address: EmailAddress) {
            self.localPart = address.localPart
            self.host = .domain(address.domain)
        }
    }
}

extension IETF.RFC.`5321`.Mailbox {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(parsing: String(string).utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(parsing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection>(parsing bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard let at = bytes.firstUnquotedIndex(of: ASCII.Code.commercialAt.byte) else {
            throw Error.missingAtSign
        }

        let localPart: IETF.RFC.`5321`.EmailAddress.LocalPart
        do throws(IETF.RFC.`5321`.EmailAddress.LocalPart.Error) {
            localPart = try IETF.RFC.`5321`.EmailAddress.LocalPart(ascii: bytes[..<at])
        } catch {
            throw Error.invalidLocalPart(error)
        }

        let host: IETF.RFC.`5321`.Host
        do throws(IETF.RFC.`5321`.Host.Error) {
            host = try IETF.RFC.`5321`.Host(parsing: bytes[bytes.index(after: at)...])
        } catch {
            throw Error.invalidHost(error)
        }

        try self.init(localPart: localPart, host: host)
    }
}

extension IETF.RFC.`5321`.Mailbox: CustomStringConvertible {

    public var description: String {
        "\(localPart)@\(host)"
    }
}

public import Cardinal

extension IETF.RFC.`5321` {

    @frozen public struct Limit: Hashable, Swift::RawRepresentable {

        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`5321`.Limit {

    public func allows(_ count: Cardinal) -> Bool {
        count <= Cardinal(UInt(clamping: rawValue))
    }

    package func allows(_ length: Int) -> Bool {
        length <= rawValue
    }

    func window<Bytes: Swift::Collection>(of bytes: Bytes) -> Bytes.SubSequence {
        bytes.prefix(max(0, rawValue))
    }
}

extension IETF.RFC.`5321`.Limit {

    public static let localPart = Self(rawValue: 64)

    public static let domain = Self(rawValue: 255)

    public static let path = Self(rawValue: 256)

    public static let commandLine = Self(rawValue: 512)

    public static let replyLine = Self(rawValue: 512)

    public static let textLine = Self(rawValue: 1000)

    public static let content = Self(rawValue: 65_536)

    public static let recipients = Self(rawValue: 100)

    public static let received = Self(rawValue: 100)
}

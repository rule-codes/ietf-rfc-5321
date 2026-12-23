extension IETF.RFC.`5321`.Reply {

    @frozen public struct Code: Hashable, Swift::RawRepresentable {

        public let rawValue: UInt16

        public init?(rawValue: UInt16) {
            guard 200..<600 ~= rawValue, rawValue / 10 % 10 < 6 else { return nil }
            self.rawValue = rawValue
        }

        init(known: UInt16) {
            self.rawValue = known
        }
    }
}

extension IETF.RFC.`5321`.Reply.Code {

    public var `class`: Class {
        switch rawValue / 100 {
        case 2: .positiveCompletion
        case 3: .positiveIntermediate
        case 4: .transientNegative
        default: .permanentNegative
        }
    }

    public var subject: Subject {
        switch rawValue / 10 % 10 {
        case 0: .syntax
        case 1: .information
        case 2: .connections
        case 5: .mailSystem
        default: .unspecified
        }
    }
}

extension IETF.RFC.`5321`.Reply.Code: CustomStringConvertible {

    public var description: String {
        String(rawValue)
    }
}

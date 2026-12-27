public import ASCII
public import Byte

extension IETF.RFC.`5321`.Content {

    @usableFromInline struct Line: Sendable, Hashable {

        @usableFromInline var length = 0

        @usableFromInline var hasReturn = false

        @usableFromInline init() {}
    }
}

extension IETF.RFC.`5321`.Content.Line {

    @usableFromInline static let maximum = IETF.RFC.`5321`.Limit.textLine.rawValue &- "\r\n".utf8.count

    @inlinable var isAtStart: Bool {
        length == 0 && !hasReturn
    }

    @inlinable
    mutating func take(_ byte: Byte) throws(IETF.RFC.`5321`.Content.Error) -> Step {
        if byte == ASCII.Code.lf.byte {
            guard hasReturn else { throw .loneLineFeed }
            self = Self()
            return .end
        }
        guard !hasReturn else { throw .loneCarriageReturn }
        if byte == ASCII.Code.cr.byte {
            hasReturn = true
            return .held
        }
        guard length < Self.maximum else { throw .lineTooLong }
        length += 1
        return .text
    }
}

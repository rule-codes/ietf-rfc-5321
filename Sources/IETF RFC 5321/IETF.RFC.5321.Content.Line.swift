import ASCII
import Byte

extension IETF.RFC.`5321`.Content {

    struct Line: Hashable {

        var length = 0

        var hasReturn = false
    }
}

extension IETF.RFC.`5321`.Content.Line {

    static let maximum = IETF.RFC.`5321`.Limit.textLine.rawValue - "\r\n".utf8.count

    var isAtStart: Bool {
        length == 0 && !hasReturn
    }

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

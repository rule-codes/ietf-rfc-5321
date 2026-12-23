import ASCII
import Byte
import INCITS_4_1986

extension Swift::Collection where Element == Byte {

    func firstUnquotedIndex(of target: Byte) -> Index? {
        var isQuoted = false
        var isEscaped = false
        return firstIndex { byte in
            if isEscaped {
                isEscaped = false
            } else if isQuoted, byte == ASCII.Code.reverseSolidus.byte {
                isEscaped = true
            } else if byte == ASCII.Code.quotationMark.byte {
                isQuoted.toggle()
            } else {
                return !isQuoted && byte == target
            }
            return false
        }
    }

    func hasPrefix(caseInsensitive text: String) -> Bool {
        let start = prefix(text.utf8.count)
        guard start.allSatisfy({ ASCII.Validation.isASCII($0.bitPattern) }) else { return false }
        return start.lazy.map(ASCII.Code.init(unchecked:)).ascii
            .hasPrefix(caseInsensitive: [ASCII.Code].ascii.unchecked(text))
    }
}

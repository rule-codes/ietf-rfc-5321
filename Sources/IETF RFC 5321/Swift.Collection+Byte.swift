import ASCII
import Byte

extension Swift::Collection where Element == Byte {

    func cut(atUnquoted target: Byte) -> (head: SubSequence, tail: SubSequence)? {
        var isQuoted = false
        var isEscaped = false
        let found = firstIndex { byte in
            if isEscaped {
                isEscaped = false
            } else if isQuoted, byte == ASCII.Code.reverseSolidus.byte {
                isEscaped = true
            } else if byte == ASCII.Code.quotationMark.byte {
                isQuoted = !isQuoted
            } else {
                return !isQuoted && byte == target
            }
            return false
        }
        guard let index = found else { return nil }
        return (self[..<index], self[index...].dropFirst())
    }

    func cut(atLast target: Byte) -> (head: SubSequence, tail: SubSequence)? {
        guard let first = firstIndex(of: target) else { return nil }
        var tail = self[first...].dropFirst()
        while let next = tail.firstIndex(of: target) { tail = tail[next...].dropFirst() }
        return (dropLast(tail.count).dropLast(), tail)
    }

    func hasPrefix(caseInsensitive text: String) -> Bool {
        prefix(text.utf8.count).elementsEqual(text.utf8) { byte, unit in
            do throws(ASCII.Code.Error) {
                return try ASCII.Code(byte).lowercased() == ASCII.Code(Byte(bitPattern: unit)).lowercased()
            } catch {
                return false
            }
        }
    }
}

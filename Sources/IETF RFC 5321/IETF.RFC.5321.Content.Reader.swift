public import ASCII
public import Byte

extension IETF.RFC.`5321`.Content {

    public struct Reader: Sendable, Hashable {

        @usableFromInline var line = Line()

        @usableFromInline var isStuffed = false

        @usableFromInline var failure: IETF.RFC.`5321`.Content.Error?

        public init() {}
    }
}

extension IETF.RFC.`5321`.Content.Reader {

    @inlinable
    public mutating func read<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        into output: inout [Byte]
    ) throws(IETF.RFC.`5321`.Content.Error) -> Bytes.SubSequence? where Bytes.Element == Byte {
        if let failure { throw failure }
        do throws(IETF.RFC.`5321`.Content.Error) {
            var count = 0
            for byte in bytes {
                count += 1
                if line.isAtStart, !isStuffed, byte == ASCII.Code.period.byte {
                    isStuffed = true
                    continue
                }

                let isMark = isStuffed && line.length == 0
                switch try line.take(byte) {
                case .held: break
                case .text: output.append(byte)

                case .end:
                    isStuffed = false
                    if isMark { return bytes.dropFirst(count) }
                    output.append(ASCII.Code.cr.byte)
                    output.append(byte)
                }
            }
            return nil
        } catch {
            failure = error
            throw error
        }
    }
}

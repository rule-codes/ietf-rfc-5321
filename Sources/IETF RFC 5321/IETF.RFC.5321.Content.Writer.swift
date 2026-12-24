public import ASCII
public import Byte

extension IETF.RFC.`5321`.Content {

    public struct Writer: Sendable, Hashable {

        @usableFromInline var line = Line()

        @usableFromInline var failure: IETF.RFC.`5321`.Content.Error?

        @usableFromInline let allowsEightBit: Bool

        public init(allowsEightBit: Bool = false) {
            self.allowsEightBit = allowsEightBit
        }
    }
}

extension IETF.RFC.`5321`.Content.Writer {

    @inlinable
    public mutating func write(
        _ bytes: some Swift::Collection<Byte>,
        into output: inout [Byte]
    ) throws(IETF.RFC.`5321`.Content.Error) {
        if let failure { throw failure }
        do throws(IETF.RFC.`5321`.Content.Error) {
            for byte in bytes {
                guard allowsEightBit || byte.bitPattern < 0x80 else {
                    throw IETF.RFC.`5321`.Content.Error.eightBitByte
                }
                let isStuffed = line.isAtStart && byte == ASCII.Code.period.byte
                switch try line.take(byte) {
                case .held: break

                case .text:
                    if isStuffed { output.append(byte) }
                    output.append(byte)

                case .end:
                    output.append(ASCII.Code.cr.byte)
                    output.append(byte)
                }
            }
        } catch {
            failure = error
            throw error
        }
    }

    public mutating func finish(into output: inout [Byte]) throws(IETF.RFC.`5321`.Content.Error) {
        if let failure { throw failure }
        guard !line.hasReturn else {
            failure = .loneCarriageReturn
            throw .loneCarriageReturn
        }
        let mark = line.isAtStart ? ".\r\n" : "\r\n.\r\n"
        output.append(contentsOf: mark.utf8.lazy.map(Byte.init(bitPattern:)))
        line = IETF.RFC.`5321`.Content.Line()
    }
}

import Byte

extension Swift.String {

    var wire: [Byte] {
        utf8.map(Byte.init(bitPattern:))
    }

    init(wire: some Swift.Collection<Byte>) {
        self.init(decoding: wire.map(\.bitPattern), as: UTF8.self)
    }
}

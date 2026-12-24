import ASCII
import Byte

extension Byte {

    var isAtext: Bool {
        ASCII.Classification.isVisible(bitPattern) && !Self.specials.contains(bitPattern)
    }

    private static var specials: String.UTF8View { "()<>[]:;@\\,.\"".utf8 }
}

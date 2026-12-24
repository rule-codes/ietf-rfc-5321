import ASCII
import Byte

extension IETF.RFC.`5321`.Keyword {

    public static let expn = Self(known: "EXPN")

    public static let help = Self(known: "HELP")

    public static let vrfy = Self(known: "VRFY")

    private init(known word: String) {
        self.init(bytes: word.utf8.map(Byte.init(bitPattern:)))
    }

    public var isPrivate: Bool {
        bytes.first == ASCII.Code.X.byte
    }
}

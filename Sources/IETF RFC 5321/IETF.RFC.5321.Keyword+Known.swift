import ASCII
import Byte

extension IETF.RFC.`5321`.Keyword {

    public static let expn = Self(known: "EXPN")

    public static let help = Self(known: "HELP")

    public static let vrfy = Self(known: "VRFY")

    private init(known word: String) {
        self.init(bytes: [Byte](utf8: word))
    }

    public var isPrivate: Bool {
        bytes.first == ASCII.Code.X.byte
    }
}

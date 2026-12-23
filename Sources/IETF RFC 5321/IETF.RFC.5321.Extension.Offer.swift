extension IETF.RFC.`5321`.Extension {

    @frozen public struct Offer: Hashable {

        public let greeting: IETF.RFC.`5321`.Reply.Text

        public let extensions: [IETF.RFC.`5321`.Extension]

        public let unrecognized: [IETF.RFC.`5321`.Reply.Text]
    }
}

extension IETF.RFC.`5321`.Extension.Offer {

    public init?(_ reply: IETF.RFC.`5321`.Reply) {
        guard reply.code == .completed, let greeting = reply.lines.first else { return nil }

        var extensions: [IETF.RFC.`5321`.Extension] = []
        extensions.reserveCapacity(reply.lines.count)
        var unrecognized: [IETF.RFC.`5321`.Reply.Text] = []
        for line in reply.lines.dropFirst() {
            do throws(IETF.RFC.`5321`.Keyword.Error) {
                extensions.append(try IETF.RFC.`5321`.Extension(line))
            } catch {
                unrecognized.append(line)
            }
        }

        self.greeting = greeting
        self.extensions = extensions
        self.unrecognized = unrecognized
    }

    public subscript(_ keyword: IETF.RFC.`5321`.Keyword) -> IETF.RFC.`5321`.Extension? {
        extensions.first { $0.keyword == keyword }
    }
}

extension IETF.RFC.`5321`.Extension {

    @frozen public struct Offer: Hashable {

        public let line: IETF.RFC.`5321`.Reply.Text

        public let extensions: [IETF.RFC.`5321`.Extension]

        public let unrecognized: [IETF.RFC.`5321`.Reply.Text]
    }
}

extension IETF.RFC.`5321`.Extension.Offer {

    public init(
        greeting: IETF.RFC.`5321`.Reply.Greeting,
        extensions: [IETF.RFC.`5321`.Extension] = []
    ) {
        self.line = greeting.line
        self.extensions = extensions
        self.unrecognized = []
    }

    public init?(_ reply: IETF.RFC.`5321`.Reply) {
        guard reply.code == .completed, let first = reply.lines.first else { return nil }

        var extensions: [IETF.RFC.`5321`.Extension] = []
        extensions.reserveCapacity(reply.lines.count)
        var unrecognized: [IETF.RFC.`5321`.Reply.Text] = []
        for line in reply.lines.lazy.dropFirst() {
            do throws(IETF.RFC.`5321`.Keyword.Error) {
                extensions.append(try IETF.RFC.`5321`.Extension(line))
            } catch {
                unrecognized.append(line)
            }
        }

        self.line = first
        self.extensions = extensions
        self.unrecognized = unrecognized
    }

    public var greeting: IETF.RFC.`5321`.Reply.Greeting? {
        IETF.RFC.`5321`.Reply.Greeting(line)
    }

    public subscript(_ keyword: IETF.RFC.`5321`.Keyword) -> IETF.RFC.`5321`.Extension? {
        extensions.first { $0.keyword == keyword }
    }

    public subscript(_ keyword: some StringProtocol) -> IETF.RFC.`5321`.Extension? {
        do throws(IETF.RFC.`5321`.Keyword.Error) {
            return self[try IETF.RFC.`5321`.Keyword(keyword)]
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`5321`.Reply {

    public init(_ offer: IETF.RFC.`5321`.Extension.Offer) {
        self.init(
            .completed,
            offer.line,
            following: offer.extensions.map({ $0.line }) + offer.unrecognized
        )
    }
}

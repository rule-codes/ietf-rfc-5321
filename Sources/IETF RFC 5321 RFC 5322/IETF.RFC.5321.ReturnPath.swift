#if RFC_5322
    public import IETF_RFC_5321

    extension IETF.RFC.`5321` {

        @frozen public struct ReturnPath: Hashable {

            public let path: Path.Reverse

            public init(_ path: Path.Reverse) {
                self.path = path
            }
        }
    }
#endif

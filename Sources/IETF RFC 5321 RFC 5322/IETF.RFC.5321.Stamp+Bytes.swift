#if RFC_5322
    public import Byte
    public import IETF_RFC_5321
    import IETF_RFC_5322

    extension [Byte] {

        public init(
            _ stamp: IETF.RFC.`5321`.Stamp,
            limit: IETF.RFC.`5321`.Limit = .textLine
        ) throws(IETF.RFC.`5321`.Stamp.Error) {
            var lines = ["Received: from \(stamp.from)", "by \(stamp.by)"]
            if let via = stamp.via { lines.append("via \(via)") }
            if let with = stamp.with { lines.append("with \(with)") }
            if let id = stamp.id { lines.append("id \(id)") }
            if let recipient = stamp.recipient { lines.append("for \(recipient)") }
            lines += stamp.clauses.map(\.description)
            if let last = lines.popLast() { lines.append("\(last);") }
            lines.append(stamp.date.description)
            for (index, line) in lines.enumerated() {
                let length = line.utf8.count + (index == 0 ? 2 : 3)
                guard limit.allows(length) else { throw .tooLong(length) }
            }
            self = "\(lines.joined(separator: "\r\n\t"))\r\n".utf8.map(Byte.init(bitPattern:))
        }
    }
#endif

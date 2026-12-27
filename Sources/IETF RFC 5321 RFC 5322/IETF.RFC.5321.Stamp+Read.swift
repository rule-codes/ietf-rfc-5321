#if RFC_5322
    import ASCII
    public import Byte
    import IETF_RFC_1123
    public import IETF_RFC_5321
    import IETF_RFC_5322

    extension IETF.RFC.`5321`.Stamp {

        public init<Bytes: Swift::Collection>(ascii line: Bytes) throws(Error)
        where Bytes.Element == Byte {
            guard var input = IETF.RFC.`5321`.Trace.body(of: line, named: "Received") else { throw .missingName }

            guard try Self.keyword(&input) == "from" else { throw .missingFrom }
            let from = try Self.domain(&input, after: "from")
            guard try Self.keyword(&input) == "by" else { throw .missingBy }
            let by = try Self.domain(&input, after: "by")

            var via: Link?
            var with: `Protocol`?
            var id: ID?
            var recipient: Recipient?
            var clauses: [Clause] = []
            while let name = try Self.keyword(&input) {
                let value = try Self.value(&input, of: name)
                switch name {
                case "via":
                    guard via == nil else { throw .repeatedClause(name) }
                    via = Link(try Self.atom(value))

                case "with":
                    guard with == nil else { throw .repeatedClause(name) }
                    with = `Protocol`(try Self.atom(value))

                case "id":
                    guard id == nil else { throw .repeatedClause(name) }
                    id = try Self.identifier(value)

                case "for":
                    guard recipient == nil else { throw .repeatedClause(name) }
                    recipient = try Self.recipient(value)

                default:
                    clauses.append(try Clause(try Self.atom(ArraySlice(name.utf8.map(Byte.init(bitPattern:)))), value: try Self.word(value)))
                }
            }

            guard input.first?.bitPattern == 0x3B else {
                guard let byte = input.first else { throw .missingDate }
                throw .unexpectedByte(byte)
            }
            let date: IETF.RFC.`5322`.DateTime
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                date = try IETF.RFC.`5322`.DateTime(ascii: input.dropFirst())
            } catch {
                throw .invalidDate(error)
            }

            try self.init(
                from: from,
                by: by,
                via: via,
                with: with,
                id: id,
                recipient: recipient,
                clauses: clauses,
                date: date
            )
        }
    }

    extension IETF.RFC.`5321`.Stamp {

        private static func comment(_ input: inout ArraySlice<Byte>) throws(Error) -> ArraySlice<Byte>? {
            do throws(IETF.RFC.`5322`.Token.Error) {
                return try IETF.RFC.`5321`.Trace.comment(&input)
            } catch {
                throw .invalidToken(error)
            }
        }

        private static func next(_ input: inout ArraySlice<Byte>) throws(Error) -> ArraySlice<Byte>? {
            while try comment(&input) != nil {}
            return IETF.RFC.`5321`.Trace.word(&input)
        }

        private static func keyword(_ input: inout ArraySlice<Byte>) throws(Error) -> String? {
            guard let word = try next(&input) else { return nil }
            return String(decoding: word.map(\.bitPattern), as: UTF8.self).lowercased()
        }

        private static func value(
            _ input: inout ArraySlice<Byte>,
            of name: String
        ) throws(Error) -> ArraySlice<Byte> {
            guard let word = try next(&input) else { throw .missingValue(name) }
            return word
        }

        private static func domain(
            _ input: inout ArraySlice<Byte>,
            after name: String
        ) throws(Error) -> ExtendedDomain {
            let host = try host(try value(&input, of: name))
            var connection: TCPInfo?
            while let content = try comment(&input) {
                if connection == nil { connection = Self.connection(content) }
            }
            return try ExtendedDomain(host, connection: connection)
        }

        private static func connection(_ content: ArraySlice<Byte>) -> TCPInfo? {
            let words = content.split { [0x20, 0x09, 0x0D, 0x0A].contains($0.bitPattern) }
            guard (1...2).contains(words.count), let first = words.first, let last = words.last else { return nil }
            do throws(Error) {
                guard case .literal(let address) = try host(last) else { return nil }
                guard words.count == 2 else { return TCPInfo(address: address) }
                guard case .domain(let domain) = try host(first) else { return nil }
                return TCPInfo(domain: domain, address: address)
            } catch {
                return nil
            }
        }

        private static func host(_ word: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5321`.Host {
            do throws(IETF.RFC.`5321`.Host.Error) {
                return try IETF.RFC.`5321`.Host(ascii: word)
            } catch {
                throw .invalidHost(error)
            }
        }

        private static func atom(_ word: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5322`.Atom {
            do throws(IETF.RFC.`5322`.Token.Error) {
                return try IETF.RFC.`5322`.Atom(String(decoding: word.map(\.bitPattern), as: UTF8.self))
            } catch {
                throw .invalidToken(error)
            }
        }

        private static func word(_ bytes: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`5322`.Word {
            guard bytes.first?.bitPattern == 0x22 else { return .atom(try atom(bytes)) }
            var input = bytes
            do throws(IETF.RFC.`5322`.Token.Error) {
                if let string = try IETF.RFC.`5322`.QuotedString.read(&input), input.isEmpty {
                    return .quotedString(string)
                }
            } catch {
                throw .invalidToken(error)
            }
            throw .unterminated
        }

        private static func identifier(_ word: ArraySlice<Byte>) throws(Error) -> ID {
            guard word.first?.bitPattern == 0x3C else { return .atom(try atom(word)) }
            do throws(IETF.RFC.`5322`.Message.ID.Error) {
                return .message(try IETF.RFC.`5322`.Message.ID(ascii: word))
            } catch {
                throw .invalidID(error)
            }
        }

        private static func recipient(_ word: ArraySlice<Byte>) throws(Error) -> Recipient {
            if word.first?.bitPattern == 0x3C {
                do throws(IETF.RFC.`5321`.Path.Error) {
                    return .path(try IETF.RFC.`5321`.Path.Forward(ascii: word))
                } catch {
                    throw .invalidPath(error)
                }
            }
            do throws(IETF.RFC.`5321`.Mailbox.Error) {
                return .mailbox(try IETF.RFC.`5321`.Mailbox(ascii: word))
            } catch {
                throw .invalidMailbox(error)
            }
        }
    }
#endif

#if RFC_5322
    public import Byte
    public import IETF_RFC_5321
    import IETF_RFC_5322

    extension IETF.RFC.`5321`.ReturnPath {

        public init<Bytes: Swift::Collection>(ascii line: Bytes) throws(Error)
        where Bytes.Element == Byte {
            guard var input = IETF.RFC.`5321`.Trace.body(of: line, named: "Return-Path") else { throw .missingName }
            do throws(IETF.RFC.`5322`.Token.Error) {
                while try IETF.RFC.`5321`.Trace.comment(&input) != nil {}
            } catch {
                throw .invalidToken(error)
            }
            guard let word = IETF.RFC.`5321`.Trace.word(&input) else { throw .missingPath }
            do throws(IETF.RFC.`5322`.Token.Error) {
                while try IETF.RFC.`5321`.Trace.comment(&input) != nil {}
            } catch {
                throw .invalidToken(error)
            }
            guard input.isEmpty else { throw .trailingText }
            do throws(IETF.RFC.`5321`.Path.Error) {
                self.init(try IETF.RFC.`5321`.Path.Reverse(ascii: word))
            } catch {
                throw .invalidPath(error)
            }
        }
    }

    extension [Byte] {

        public init(_ returnPath: IETF.RFC.`5321`.ReturnPath) {
            self = "Return-Path: \(returnPath.path)\r\n".utf8.map(Byte.init(bitPattern:))
        }
    }
#endif

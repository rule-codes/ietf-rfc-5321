#if RFC_5322
    import IETF_RFC_1123
    public import IETF_RFC_5321
    public import IETF_RFC_5322

    extension IETF.RFC.`5321`.EmailAddress {

        public init(_ rfc5322: IETF.RFC.`5322`.Mailbox) throws(Error) {
            let localPart: LocalPart
            do throws(LocalPart.Error) {
                localPart = try .init(String(describing: rfc5322.localPart))
            } catch {
                throw .invalidLocalPart(error)
            }
            let domain: IETF.RFC.`1123`.Domain
            do throws(IETF.RFC.`1123`.Domain.Error) {
                domain = try IETF.RFC.`1123`.Domain(rfc5322.domain.name)
            } catch {
                throw .invalidDomain(error)
            }
            try self.init(
                displayName: rfc5322.displayName,
                localPart: localPart,
                domain: domain
            )
        }
    }

    extension IETF.RFC.`5322`.Mailbox {

        public init(_ rfc5321: IETF.RFC.`5321`.EmailAddress) throws(Error) {
            let localPart: LocalPart
            do throws(LocalPart.Error) {
                localPart = try .init(String(describing: rfc5321.localPart))
            } catch {
                throw .localPart(error)
            }
            try self.init(
                displayName: rfc5321.displayName,
                localPart: localPart,
                domain: rfc5321.domain
            )
        }
    }
#endif

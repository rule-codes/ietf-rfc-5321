# ietf-rfc-5321

An independent implementation of IETF RFC 5321. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need an email address in the strict ASCII form SMTP accepts in its envelope, for example to check a MAIL FROM or RCPT TO address before sending.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5321", branch: "main")`
- `.product(name: "IETF RFC 5321", package: "ietf-rfc-5321")`
- `.product(name: "IETF RFC 5321 Foundation Integration", package: "ietf-rfc-5321")`
- `.product(name: "IETF RFC 5321 RFC 5322", package: "ietf-rfc-5321")`, which needs `traits: ["RFC_5322"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5321` (library)
- `IETF RFC 5321 Foundation Integration` (library)
- `IETF RFC 5321 RFC 5322` (library)

## Traits

- `RFC_5322`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5321

- `IETF.RFC.5321` (enum)
- `IETF.RFC.5321.Argument` (struct)
- `IETF.RFC.5321.Argument.Error` (enum)
- `IETF.RFC.5321.Command` (enum)
- `IETF.RFC.5321.Command.Error` (enum)
- `IETF.RFC.5321.Command.Replies` (struct)
- `IETF.RFC.5321.Command.Stream` (struct)
- `IETF.RFC.5321.Content` (enum)
- `IETF.RFC.5321.Content.Error` (enum)
- `IETF.RFC.5321.Content.Reader` (struct)
- `IETF.RFC.5321.Content.Writer` (struct)
- `IETF.RFC.5321.EmailAddress` (struct)
- `IETF.RFC.5321.EmailAddress.Error` (enum)
- `IETF.RFC.5321.EmailAddress.LocalPart` (struct)
- `IETF.RFC.5321.EmailAddress.LocalPart.Error` (enum)
- `IETF.RFC.5321.Envelope` (struct)
- `IETF.RFC.5321.Envelope.Error` (enum)
- `IETF.RFC.5321.Envelope.Recipient` (struct)
- `IETF.RFC.5321.Exchanger` (enum)
- `IETF.RFC.5321.Exchanger.Error` (enum)
- `IETF.RFC.5321.Extension` (struct)
- `IETF.RFC.5321.Extension.Error` (enum)
- `IETF.RFC.5321.Extension.Offer` (struct)
- `IETF.RFC.5321.Host` (enum)
- `IETF.RFC.5321.Host.Error` (enum)
- `IETF.RFC.5321.Host.Literal` (enum)
- `IETF.RFC.5321.Host.Literal.Error` (enum)
- `IETF.RFC.5321.Host.Literal.General` (struct)
- `IETF.RFC.5321.Keyword` (struct)
- `IETF.RFC.5321.Keyword.Error` (enum)
- `IETF.RFC.5321.Limit` (struct)
- `IETF.RFC.5321.Mailbox` (struct)
- `IETF.RFC.5321.Mailbox.Error` (enum)
- `IETF.RFC.5321.Parameter` (struct)
- `IETF.RFC.5321.Parameter.Error` (enum)
- `IETF.RFC.5321.Path` (enum)
- `IETF.RFC.5321.Path.Error` (enum)
- `IETF.RFC.5321.Path.Forward` (enum)
- `IETF.RFC.5321.Path.Reverse` (enum)
- `IETF.RFC.5321.Reply` (struct)
- `IETF.RFC.5321.Reply.Code` (struct)
- `IETF.RFC.5321.Reply.Code.Class` (enum)
- `IETF.RFC.5321.Reply.Code.Subject` (enum)
- `IETF.RFC.5321.Reply.Error` (enum)
- `IETF.RFC.5321.Reply.Greeting` (struct)
- `IETF.RFC.5321.Reply.Stream` (struct)
- `IETF.RFC.5321.Reply.Text` (struct)
- `IETF.RFC.5321.Reply.Text.Error` (enum)
- `IETF.RFC.5321.Retry` (enum)
- `IETF.RFC.5321.Session` (struct)
- `IETF.RFC.5321.Session.Error` (enum)
- `IETF.RFC.5321.Timeout` (enum)

### IETF_RFC_5321_RFC_5322

- `IETF.RFC.5321.ReturnPath` (struct)
- `IETF.RFC.5321.ReturnPath.Error` (enum)
- `IETF.RFC.5321.Stamp` (struct)
- `IETF.RFC.5321.Stamp.Clause` (struct)
- `IETF.RFC.5321.Stamp.Error` (enum)
- `IETF.RFC.5321.Stamp.ExtendedDomain` (struct)
- `IETF.RFC.5321.Stamp.ID` (enum)
- `IETF.RFC.5321.Stamp.Link` (struct)
- `IETF.RFC.5321.Stamp.Protocol` (struct)
- `IETF.RFC.5321.Stamp.Recipient` (enum)
- `IETF.RFC.5321.Stamp.TCPInfo` (struct)

## Left out

- Sections 1.1, 1.2, 1.3, 2.1 and 3: advice that code cannot carry out. They say what the protocol is for, its history, the words of the document and an outline of what follows; what they ask is asked again in the sections after them.
- Sections 2.3.2, 2.3.3 and 2.3.10: advice that code cannot carry out. They name the programs that take part in mail and ask nothing of them.
- Sections 3.2, 4.5.3.2 and 4.5.4.1: in another package: rule-codes/smtp, which opens the connection, falls back to HELO and runs the timers, or the program that sends, which keeps the queue. The times are here, in Timeout and Retry
- Sections 3.5.3, 3.6.2, 4.2.5, 4.5.4, 4.5.4.2, 7.3, 7.8 and 7.9: in another package: a mail server, which rule-codes does not have yet; it verifies, relays, stores, retries and refuses
- Sections 3.5.4 and 5.2: advice that code cannot carry out. The one warns against removing duplicates by expanding lists; the other leaves the choice between IPv4 and IPv6 to local circumstances.
- Sections 3.7, 3.7.1, 3.7.2, 3.7.3, 3.7.4 and 3.7.5 and appendix E: advice that code cannot carry out. They guide who builds a gateway to another mail system, and what to do depends on that system.
- Sections 6.2, 6.4, 7.1, 7.2, 7.4, 7.5, 7.6 and 7.7: advice that code cannot carry out. They weigh how a site treats faulty, unwanted or forged mail and what it discloses, which is a choice of that site.
- Section 8: advice that code cannot carry out. It tells IANA and the authors of extensions what to register.
- Appendix B: in another package: rule-codes/mail, which takes the recipients from To, Cc and Bcc
- Appendices F, F.1 and F.6: obsolete. They name commands of RFC 821 that are not to be used any more: TURN, SEND, SOML and SAML.
- The rules `Keyword` and `Argument`: obsolete. No other rule of the document uses them.

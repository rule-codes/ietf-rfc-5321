# ietf-rfc-5321

Use this package when you need an email address in the strict ASCII form SMTP accepts in its envelope, for example to check a MAIL FROM or RCPT TO address before sending.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5321", branch: "main")`
- `.product(name: "IETF RFC 5321", package: "ietf-rfc-5321")`
- `.product(name: "IETF RFC 5321 Foundation Integration", package: "ietf-rfc-5321")`
- `.product(name: "IETF RFC 5321 RFC 5322", package: "ietf-rfc-5321")`, which needs `traits: ["RFC_5322"]` on the `.package` line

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

What this package leaves out of RFC 5321, each with its reason.

Obsolete:

- TURN, SEND, SOML, SAML and #-literals (appendix F.1, F.4, F.6).
- Generating source routes or relaying along them (appendix C, F.2). A source route that is received is read and dropped.

Belongs elsewhere:

- SIZE, 8BITMIME, STARTTLS and PIPELINING: RFC 1870, 6152, 3207 and 2920, which have no package yet.
- Enhanced status codes (RFC 3463) and the reply codes 521 and 556 (RFC 7504), which have no package yet. Both codes are read by their class.
- The formats of delivery and disposition notifications: RFC 3461, 3464 and 3798, which have no package yet.
- Message syntax, date-time, msg-id and folding white space: `ietf-rfc-5322`.
- The recipients taken from To, Cc and Bcc (appendix B): `rule-codes/mail`.
- The connection, the timers, the order and schedule of sending, the list of unreachable hosts and the fall back to HELO (sections 3.2, 4.5.3.2 and 4.5.4.1): `rule-codes/smtp` or the program that sends.
- The DNS lookup, what follows from its errors, and the addresses of a host (sections 5.1 and 5.2): a resolver. A relay states the names it is known by; its addresses are not matched against the addresses of the exchangers, which only a lookup gives.
- Message submission (section 3.6.3): RFC 6409, which has no package yet.
- A mail server: its queue, storage, relaying, delivery and what a site accepts (sections 3.6, 4.2.5, 4.5.4, 6.1, 7.8 and 7.9). No package yet.

Advice or procedure that code of this kind cannot carry out:

- Gateways (section 3.7 and appendix E).
- The handling of unwanted, faulty or forged mail, disclosure, and what a greeting or HELP tells (sections 3.1, 6.2, 6.4 and 7).
- Registration with IANA (sections 2.2.2 and 8).

Where the package reads or writes differently from the grammar or the advice:

- The last label of a domain is letters or an A-label, as RFC 1123 says; the grammar of RFC 5321 alone would allow `a@b.c1`.
- `::` in an IPv6 literal may stand for one group, as RFC 4291 says; RFC 5321 asks for two.
- A reply code whose second digit is above 5, such as 560, is refused, as the grammar says.
- A reply without text is written as the code alone, as the grammar says, although section 4.2.1 advises a space.
- Text after the address literal in EHLO is refused; section 4.1.1.1 calls accepting it wise and does not require it.

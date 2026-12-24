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
- `IETF.RFC.5321.Content` (enum)
- `IETF.RFC.5321.Content.Error` (enum)
- `IETF.RFC.5321.Content.Reader` (struct)
- `IETF.RFC.5321.Content.Writer` (struct)
- `IETF.RFC.5321.EmailAddress` (struct)
- `IETF.RFC.5321.EmailAddress.Error` (enum)
- `IETF.RFC.5321.EmailAddress.LocalPart` (struct)
- `IETF.RFC.5321.EmailAddress.LocalPart.Error` (enum)
- `IETF.RFC.5321.Extension` (struct)
- `IETF.RFC.5321.Extension.Offer` (struct)
- `IETF.RFC.5321.Host` (enum)
- `IETF.RFC.5321.Host.Error` (enum)
- `IETF.RFC.5321.Host.Literal` (enum)
- `IETF.RFC.5321.Host.Literal.Error` (enum)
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
- `IETF.RFC.5321.Reply.Stream` (struct)
- `IETF.RFC.5321.Reply.Text` (struct)
- `IETF.RFC.5321.Reply.Text.Error` (enum)
- `IETF.RFC.5321.Timeout` (enum)

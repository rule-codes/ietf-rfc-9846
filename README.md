# ietf-rfc-9846

An independent implementation of IETF RFC 9846. Not affiliated with, endorsed by or certified by the IETF.

TLS 1.3 as RFC 9846 states it: wire structures and secrets, for callers that bring their own cryptography.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9846", branch: "main")`
- `.product(name: "IETF RFC 9846", package: "ietf-rfc-9846")`
- `.product(name: "IETF RFC 9846 Standard Library Integration", package: "ietf-rfc-9846")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9846` (library)
- `IETF RFC 9846 Standard Library Integration` (library)

## Traits

- `Byte`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9846

- `IETF.RFC.9846` (enum)
- `IETF.RFC.9846.Alert` (struct)
- `IETF.RFC.9846.Alert.Description` (struct)
- `IETF.RFC.9846.Alert.Error` (enum)
- `IETF.RFC.9846.Alert.Level` (struct)
- `IETF.RFC.9846.CipherSuite` (struct)
- `IETF.RFC.9846.ContentType` (struct)
- `IETF.RFC.9846.Extension` (enum)
- `IETF.RFC.9846.Extension.CertificateAuthorities` (struct)
- `IETF.RFC.9846.Extension.CertificateAuthorities.Error` (enum)
- `IETF.RFC.9846.Extension.Cookie` (struct)
- `IETF.RFC.9846.Extension.Cookie.Error` (enum)
- `IETF.RFC.9846.Extension.Data` (struct)
- `IETF.RFC.9846.Extension.Data.Error` (enum)
- `IETF.RFC.9846.Extension.EarlyData` (enum)
- `IETF.RFC.9846.Extension.EarlyData.Error` (enum)
- `IETF.RFC.9846.Extension.EarlyData.Indication` (struct)
- `IETF.RFC.9846.Extension.EarlyData.Ticket` (struct)
- `IETF.RFC.9846.Extension.KeyShare` (enum)
- `IETF.RFC.9846.Extension.KeyShare.ClientHello` (struct)
- `IETF.RFC.9846.Extension.KeyShare.Entry` (struct)
- `IETF.RFC.9846.Extension.KeyShare.Error` (enum)
- `IETF.RFC.9846.Extension.KeyShare.HelloRetryRequest` (struct)
- `IETF.RFC.9846.Extension.KeyShare.ServerHello` (struct)
- `IETF.RFC.9846.Extension.NamedGroup` (struct)
- `IETF.RFC.9846.Extension.OidFilters` (struct)
- `IETF.RFC.9846.Extension.OidFilters.Error` (enum)
- `IETF.RFC.9846.Extension.OidFilters.Filter` (struct)
- `IETF.RFC.9846.Extension.Padding` (struct)
- `IETF.RFC.9846.Extension.Padding.Error` (enum)
- `IETF.RFC.9846.Extension.PostHandshakeAuth` (struct)
- `IETF.RFC.9846.Extension.PostHandshakeAuth.Error` (enum)
- `IETF.RFC.9846.Extension.PreSharedKey` (enum)
- `IETF.RFC.9846.Extension.PreSharedKey.Error` (enum)
- `IETF.RFC.9846.Extension.PreSharedKey.Identity` (struct)
- `IETF.RFC.9846.Extension.PreSharedKey.OfferedPsks` (struct)
- `IETF.RFC.9846.Extension.PreSharedKey.ServerHello` (struct)
- `IETF.RFC.9846.Extension.PskKeyExchangeMode` (struct)
- `IETF.RFC.9846.Extension.PskKeyExchangeModes` (struct)
- `IETF.RFC.9846.Extension.PskKeyExchangeModes.Error` (enum)
- `IETF.RFC.9846.Extension.SignatureAlgorithms` (struct)
- `IETF.RFC.9846.Extension.SignatureAlgorithms.Error` (enum)
- `IETF.RFC.9846.Extension.SignatureAlgorithmsCert` (struct)
- `IETF.RFC.9846.Extension.SignatureAlgorithmsCert.Error` (enum)
- `IETF.RFC.9846.Extension.SignatureScheme` (struct)
- `IETF.RFC.9846.Extension.SupportedGroups` (struct)
- `IETF.RFC.9846.Extension.SupportedGroups.Error` (enum)
- `IETF.RFC.9846.Extension.SupportedVersions` (enum)
- `IETF.RFC.9846.Extension.SupportedVersions.ClientHello` (struct)
- `IETF.RFC.9846.Extension.SupportedVersions.Error` (enum)
- `IETF.RFC.9846.Extension.SupportedVersions.ServerHello` (struct)
- `IETF.RFC.9846.ExtensionType` (struct)
- `IETF.RFC.9846.Handshake` (enum)
- `IETF.RFC.9846.Handshake.Certificate` (struct)
- `IETF.RFC.9846.Handshake.Certificate.Entry` (struct)
- `IETF.RFC.9846.Handshake.Certificate.Error` (enum)
- `IETF.RFC.9846.Handshake.CertificateRequest` (struct)
- `IETF.RFC.9846.Handshake.CertificateRequest.Error` (enum)
- `IETF.RFC.9846.Handshake.CertificateVerify` (struct)
- `IETF.RFC.9846.Handshake.CertificateVerify.Context` (enum)
- `IETF.RFC.9846.Handshake.CertificateVerify.Error` (enum)
- `IETF.RFC.9846.Handshake.ClientHello` (struct)
- `IETF.RFC.9846.Handshake.ClientHello.Error` (enum)
- `IETF.RFC.9846.Handshake.EncryptedExtensions` (struct)
- `IETF.RFC.9846.Handshake.EncryptedExtensions.Error` (enum)
- `IETF.RFC.9846.Handshake.EndOfEarlyData` (struct)
- `IETF.RFC.9846.Handshake.EndOfEarlyData.Error` (enum)
- `IETF.RFC.9846.Handshake.Finished` (struct)
- `IETF.RFC.9846.Handshake.Finished.Error` (enum)
- `IETF.RFC.9846.Handshake.KeyUpdate` (struct)
- `IETF.RFC.9846.Handshake.KeyUpdate.Error` (enum)
- `IETF.RFC.9846.Handshake.KeyUpdate.Request` (struct)
- `IETF.RFC.9846.Handshake.Message` (struct)
- `IETF.RFC.9846.Handshake.Message.Error` (enum)
- `IETF.RFC.9846.Handshake.MessageType` (struct)
- `IETF.RFC.9846.Handshake.NewSessionTicket` (struct)
- `IETF.RFC.9846.Handshake.NewSessionTicket.Error` (enum)
- `IETF.RFC.9846.Handshake.Reader` (struct)
- `IETF.RFC.9846.Handshake.ServerHello` (struct)
- `IETF.RFC.9846.Handshake.ServerHello.Downgrade` (enum)
- `IETF.RFC.9846.Handshake.ServerHello.Error` (enum)
- `IETF.RFC.9846.KeySchedule` (enum)
- `IETF.RFC.9846.KeySchedule.Binder` (enum)
- `IETF.RFC.9846.KeySchedule.HkdfLabel` (struct)
- `IETF.RFC.9846.KeySchedule.HkdfLabel.Error` (enum)
- `IETF.RFC.9846.KeySchedule.Label` (enum)
- `IETF.RFC.9846.KeySchedule.Transcript` (struct)
- `IETF.RFC.9846.KeySchedule.Witness` (struct)
- `IETF.RFC.9846.ProtocolVersion` (struct)
- `IETF.RFC.9846.Record` (struct)
- `IETF.RFC.9846.Record.Error` (enum)
- `IETF.RFC.9846.Record.InnerPlaintext` (struct)
- `IETF.RFC.9846.Record.InnerPlaintext.Error` (enum)
- `IETF.RFC.9846.Record.Limits` (enum)
- `IETF.RFC.9846.Record.Protection` (enum)
- `IETF.RFC.9846.Record.Protection.Error` (enum)
- `IETF.RFC.9846.Wire` (enum)
- `IETF.RFC.9846.Wire.Error` (enum)
- `IETF.RFC.9846.Wire.Reader` (struct)

## Left out

RFC 9846 replaced RFC 8446 in July 2026, and this package follows RFC 9846. It holds the wire structures, the constants and the key schedule. These parts are left out:

- The course of a handshake (sections 2, 4 and 6, appendix A): which message may come when, which alert answers which fault, and which extension may stand in which message. That belongs to the package that runs a connection, such as `tls`.
- The limits that need a connection or a clock: a key share used for one connection only (section 4.3.8), a ticket used for at most 7 days (4.7.1), at most 2^48-1 key updates (4.7.3), and a key update or a close before the limits on key usage are reached (5.5).
- The cryptography: the hash, HMAC, the AEAD ciphers, signatures and key exchange. The caller brings them.
- The bodies of extensions that another document defines. `ExtensionType` names their code points only.
- The names that appendix B marks `_RESERVED`: TLS 1.3 never sends them. A received value keeps its number.
- The lower bound of 6 bytes on `ServerHello.extensions`. A client reads the ServerHello of a server that speaks only TLS 1.2 with the same type, and that block can be shorter.

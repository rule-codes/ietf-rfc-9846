import IETF_RFC_9846
import Testing

@Suite struct `IETF.RFC.9846.Wire.Writer Tests` {
    private static func zeros(_ count: Int) -> [Byte] { [Byte](repeating: Byte(0), count: count) }

    private static func ones(_ count: Int) -> [Byte] { [Byte](repeating: Byte(1), count: count) }

    @Test
    func `the longest cookie states its length and reads back`() throws {
        let cookie = try IETF.RFC.`9846`.Extension.Cookie(cookie: Self.ones(0xFFFD))
        #expect(Array(cookie.bytes.prefix(2)) == hex("ff fd"))
        #expect(try IETF.RFC.`9846`.Extension.Cookie(binary: cookie.bytes) == cookie)
        #expect(Array(cookie.extensionData.bytes.prefix(6)) == hex("00 2c ff ff ff fd"))
    }

    @Test
    func `the longest list of authorities states its length and reads back`() throws {
        let names = [Self.ones(0xFFF0), Self.ones(9)]
        let authorities = try IETF.RFC.`9846`.Extension.CertificateAuthorities(authorities: names)
        #expect(Array(authorities.bytes.prefix(4)) == hex("ff fd ff f0"))
        #expect(try IETF.RFC.`9846`.Extension.CertificateAuthorities(binary: authorities.bytes) == authorities)
        #expect(throws: IETF.RFC.`9846`.Extension.CertificateAuthorities.Error.authoritiesTooLong(0xFFFE)) {
            try IETF.RFC.`9846`.Extension.CertificateAuthorities(authorities: [Self.ones(0xFFF0), Self.ones(10)])
        }
    }

    @Test
    func `the longest list of key shares states its length and reads back`() throws {
        let entries = [
            try IETF.RFC.`9846`.Extension.KeyShare.Entry(group: .x25519, keyExchange: Self.ones(0xFFF0)),
            try IETF.RFC.`9846`.Extension.KeyShare.Entry(group: .x448, keyExchange: Self.ones(5)),
        ]
        let shares = try IETF.RFC.`9846`.Extension.KeyShare.ClientHello(clientShares: entries)
        #expect(Array(shares.bytes.prefix(6)) == hex("ff fd 00 1d ff f0"))
        #expect(try IETF.RFC.`9846`.Extension.KeyShare.ClientHello(binary: shares.bytes) == shares)
    }

    @Test
    func `the longest list of OID filters states its length and reads back`() throws {
        let filter = try IETF.RFC.`9846`.Extension.OidFilters.Filter(
            certificateExtensionOID: Self.ones(255),
            certificateExtensionValues: Self.ones(0xFFFD - 258)
        )
        let filters = try IETF.RFC.`9846`.Extension.OidFilters(filters: [filter])
        #expect(Array(filters.bytes.prefix(3)) == hex("ff fd ff"))
        #expect(try IETF.RFC.`9846`.Extension.OidFilters(binary: filters.bytes) == filters)
    }

    @Test
    func `the longest offer of pre-shared keys states both lengths and reads back`() throws {
        let binder = Self.ones(255)
        let identity = try IETF.RFC.`9846`.Extension.PreSharedKey.Identity(
            identity: Self.ones(0xFFFF - 4 - 6 - 256),
            obfuscatedTicketAge: 0x0102_0304
        )
        let offer = try IETF.RFC.`9846`.Extension.PreSharedKey.OfferedPsks(identities: [identity], binders: [binder])
        #expect(offer.bytes.count == 0xFFFF)
        #expect(Array(offer.bytes.prefix(4)) == hex("fe fb fe f5"))
        #expect(Array(offer.bytes.suffix(258)) == hex("01 00 ff") + binder)
        #expect(try IETF.RFC.`9846`.Extension.PreSharedKey.OfferedPsks(binary: offer.bytes) == offer)
    }

    @Test
    func `the longest lists of modes and versions state their lengths and read back`() throws {
        let modes = try IETF.RFC.`9846`.Extension.PskKeyExchangeModes(
            keModes: Array(repeating: .pskDheKe, count: 255)
        )
        #expect(modes.bytes == [Byte(255)] + Self.ones(255))
        #expect(try IETF.RFC.`9846`.Extension.PskKeyExchangeModes(binary: modes.bytes) == modes)

        let versions = try IETF.RFC.`9846`.Extension.SupportedVersions.ClientHello(
            versions: Array(repeating: .tls1_3, count: 127)
        )
        #expect(Array(versions.bytes.prefix(3)) == hex("fe 03 04"))
        #expect(try IETF.RFC.`9846`.Extension.SupportedVersions.ClientHello(binary: versions.bytes) == versions)
    }

    @Test
    func `the longest list of signature algorithms states its length and reads back`() throws {
        let algorithms = try IETF.RFC.`9846`.Extension.SignatureAlgorithms(
            supportedSignatureAlgorithms: Array(repeating: .ed25519, count: 32766)
        )
        #expect(Array(algorithms.bytes.prefix(4)) == hex("ff fc 08 07"))
        #expect(try IETF.RFC.`9846`.Extension.SignatureAlgorithms(binary: algorithms.bytes) == algorithms)
    }

    @Test
    func `the longest certificate message states every length and reads back`() throws {
        let block = try IETF.RFC.`9846`.Extension.Data(type: .statusRequest, data: Self.ones(0xFFFF - 4))
        let rest = 0xFF_FFFF - 4 - 255 - 5 - 0xFFFF
        let entry = try IETF.RFC.`9846`.Handshake.Certificate.Entry(
            certificateData: Self.ones(rest),
            extensions: [block]
        )
        let certificate = try IETF.RFC.`9846`.Handshake.Certificate(
            certificateRequestContext: Self.ones(255),
            certificateList: [entry]
        )
        let bytes = certificate.bytes
        #expect(bytes.count == 0xFF_FFFF)
        #expect(Array(bytes[256..<262]) == hex("ff fe fc fe fe f8"))
        #expect(Array(bytes[(262 + rest)..<(268 + rest)]) == hex("ff ff 00 05 ff fb"))
        #expect(Array(certificate.message.bytes.prefix(4)) == hex("0b ff ff ff"))
        #expect(try IETF.RFC.`9846`.Handshake.Certificate(binary: bytes) == certificate)
    }

    @Test
    func `the longest record fragment states its length and reads back`() throws {
        let record = try IETF.RFC.`9846`.Record(encryptedRecord: Self.ones(16640))
        #expect(Array(record.bytes.prefix(5)) == hex("17 03 03 41 00"))
        #expect(try IETF.RFC.`9846`.Record(binary: record.bytes) == record)
        #expect(try IETF.RFC.`9846`.Record.Protection.additionalData(length: 16640) == hex("17 03 03 41 00"))
    }

    @Test
    func `the longest key label and context state their lengths and read back`() throws {
        let label = try IETF.RFC.`9846`.KeySchedule.HkdfLabel(
            length: .max,
            label: String(repeating: "a", count: 249),
            context: Self.zeros(255)
        )
        let bytes = label.bytes
        #expect(Array(bytes.prefix(3)) == hex("ff ff ff"))
        #expect(Array(bytes.suffix(256)) == [Byte(255)] + Self.zeros(255))
        #expect(try IETF.RFC.`9846`.KeySchedule.HkdfLabel(binary: bytes) == label)
    }

    private static func block(_ count: Int) throws -> [IETF.RFC.`9846`.Extension.Data] {
        [try IETF.RFC.`9846`.Extension.Data(type: .cookie, data: ones(count - 4))]
    }

    @Test
    func `an extensions block of 65535 bytes is the longest a message holds`() throws {
        let longest = try Self.block(0xFFFF)
        let random = Self.ones(32)
        #expect(try IETF.RFC.`9846`.Handshake.EncryptedExtensions(extensions: longest).bytes.count == 2 + 0xFFFF)
        #expect(try IETF.RFC.`9846`.Handshake.CertificateRequest(extensions: longest).bytes.count == 3 + 0xFFFF)
        #expect(
            try IETF.RFC.`9846`.Handshake.ClientHello(random: random, cipherSuites: [.aes128GcmSha256], extensions: longest)
                .extensions == longest
        )
        #expect(
            try IETF.RFC.`9846`.Handshake.ServerHello(random: random, cipherSuite: .aes128GcmSha256, extensions: longest)
                .extensions == longest
        )
        #expect(
            try IETF.RFC.`9846`.Handshake.NewSessionTicket(
                ticketLifetime: 0,
                ticketAgeAdd: 0,
                ticketNonce: Self.ones(255),
                ticket: Self.ones(1),
                extensions: longest
            ).extensions == longest
        )
    }

    @Test
    func `an extensions block of 65536 bytes is refused and its length told`() throws {
        let long = try Self.block(0xFFFF) + [IETF.RFC.`9846`.Extension.Data(type: .cookie, data: [])]
        let count = 0xFFFF + 4
        let certificate = #expect(throws: IETF.RFC.`9846`.Handshake.Certificate.Error.self) {
            try IETF.RFC.`9846`.Handshake.Certificate.Entry(certificateData: Self.ones(1), extensions: long)
        }
        #expect(certificate?.description == "TLS CertificateEntry extensions too long: \(count) bytes (max 65535)")
        let request = #expect(throws: IETF.RFC.`9846`.Handshake.CertificateRequest.Error.self) {
            try IETF.RFC.`9846`.Handshake.CertificateRequest(extensions: long)
        }
        #expect(request?.description == "TLS CertificateRequest extensions too long: \(count) bytes (max 65535)")
        let hello = #expect(throws: IETF.RFC.`9846`.Handshake.ServerHello.Error.self) {
            try IETF.RFC.`9846`.Handshake.ServerHello(
                random: Self.ones(32),
                cipherSuite: .aes128GcmSha256,
                extensions: long
            )
        }
        #expect(hello?.description == "TLS ServerHello extensions too long: \(count) bytes (max 65535)")
    }

    @Test
    func `a certificate list one byte too long is refused and its length told`() throws {
        let entry = try IETF.RFC.`9846`.Handshake.Certificate.Entry(certificateData: Self.ones(0xFF_FFFF - 8))
        let error = #expect(throws: IETF.RFC.`9846`.Handshake.Certificate.Error.self) {
            try IETF.RFC.`9846`.Handshake.Certificate(certificateList: [entry])
        }
        #expect(error?.description == "TLS Certificate certificate_list too long: 16777212 bytes")
    }

    @Test
    func `the longest single fields are accepted`() throws {
        let request = try IETF.RFC.`9846`.Handshake.CertificateRequest(
            certificateRequestContext: Self.ones(255),
            extensions: []
        )
        #expect(request.bytes == [Byte(255)] + Self.ones(255) + Self.zeros(2))
        let verify = try IETF.RFC.`9846`.Handshake.CertificateVerify(algorithm: .ed25519, signature: Self.ones(0xFFFF))
        #expect(verify.bytes == hex("08 07 ff ff") + Self.ones(0xFFFF))
        let filter = try IETF.RFC.`9846`.Extension.OidFilters.Filter(
            certificateExtensionOID: Self.ones(1),
            certificateExtensionValues: Self.ones(0xFFFF)
        )
        #expect(filter.bytes == hex("01 01 ff ff") + Self.ones(0xFFFF))
        let finished = try IETF.RFC.`9846`.Handshake.Finished(verifyData: Self.ones(0xFF_FFFF))
        #expect(try IETF.RFC.`9846`.Handshake.Finished(binary: finished.bytes) == finished)
        let record = try IETF.RFC.`9846`.Record(contentType: .handshake, fragment: Self.ones(16384))
        #expect(record.bytes == hex("16 03 03 40 00") + Self.ones(16384))
        #expect(throws: IETF.RFC.`9846`.Record.Error.fragmentTooLarge(16641)) {
            try IETF.RFC.`9846`.Record(encryptedRecord: Self.ones(16641))
        }
    }

    @Test
    func `padding is zeros up to 65535 bytes`() throws {
        let longest = try IETF.RFC.`9846`.Extension.Padding(length: 0xFFFF)
        #expect(longest.bytes == Self.zeros(0xFFFF))
        #expect(try IETF.RFC.`9846`.Extension.Padding(padding: Self.zeros(0xFFFF)) == longest)
        #expect(throws: IETF.RFC.`9846`.Extension.Padding.Error.invalidPaddingLength(0x1_0000)) {
            try IETF.RFC.`9846`.Extension.Padding(length: 0x1_0000)
        }
    }
}

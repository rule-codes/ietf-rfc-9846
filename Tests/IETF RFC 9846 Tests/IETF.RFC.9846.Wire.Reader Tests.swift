import IETF_RFC_9846
import Testing

@Suite struct `IETF.RFC.9846.Wire.Reader Tests` {
    struct Structure: Sendable, CustomTestStringConvertible {
        let name: String
        let wire: String
        let parse: @Sendable ([Byte]) throws -> Void

        var testDescription: String { name }

        init<Value>(_ name: String, _ wire: String, _ parse: @escaping @Sendable ([Byte]) throws -> Value) {
            self.name = name
            self.wire = wire
            self.parse = { bytes in _ = try parse(bytes) }
        }

        func refusal(of bytes: [Byte]) -> String? {
            switch Result(catching: { try parse(bytes) }) {
            case .success: nil
            case .failure(let error): String(describing: error)
            }
        }
    }

    static let extensions: [Structure] = [
        Structure("certificate_authorities", "00 03 00 01 30") { try IETF.RFC.`9846`.Extension.CertificateAuthorities(binary: $0) },
        Structure("cookie", "00 01 ab") { try IETF.RFC.`9846`.Extension.Cookie(binary: $0) },
        Structure("extension", "00 2c 00 01 ab") { try IETF.RFC.`9846`.Extension.Data(binary: $0) },
        Structure("early_data", "00 00 10 00") { try IETF.RFC.`9846`.Extension.EarlyData.Ticket(binary: $0) },
        Structure("key_share", "00 05 00 1d 00 01 ab") { try IETF.RFC.`9846`.Extension.KeyShare.ClientHello(binary: $0) },
        Structure("key_share", "00 1d") { try IETF.RFC.`9846`.Extension.KeyShare.HelloRetryRequest(binary: $0) },
        Structure("key_share", "00 1d 00 01 ab") { try IETF.RFC.`9846`.Extension.KeyShare.ServerHello(binary: $0) },
        Structure("oid_filters", "00 04 01 2a 00 00") { try IETF.RFC.`9846`.Extension.OidFilters(binary: $0) },
        Structure("pre_shared_key", "00 07 00 01 ab 00 00 00 01 00 21 20" + String(repeating: " cd", count: 32)) {
            try IETF.RFC.`9846`.Extension.PreSharedKey.OfferedPsks(binary: $0)
        },
        Structure("pre_shared_key", "00 01") { try IETF.RFC.`9846`.Extension.PreSharedKey.ServerHello(binary: $0) },
        Structure("psk_key_exchange_modes", "01 01") { try IETF.RFC.`9846`.Extension.PskKeyExchangeModes(binary: $0) },
        Structure("signature_algorithms", "00 02 08 07") { try IETF.RFC.`9846`.Extension.SignatureAlgorithms(binary: $0) },
        Structure("signature_algorithms_cert", "00 02 08 07") {
            try IETF.RFC.`9846`.Extension.SignatureAlgorithmsCert(binary: $0)
        },
        Structure("supported_groups", "00 02 00 1d") { try IETF.RFC.`9846`.Extension.SupportedGroups(binary: $0) },
        Structure("supported_versions", "02 03 04") { try IETF.RFC.`9846`.Extension.SupportedVersions.ClientHello(binary: $0) },
        Structure("supported_versions", "03 04") { try IETF.RFC.`9846`.Extension.SupportedVersions.ServerHello(binary: $0) },
    ]

    static let messages: [Structure] = [
        Structure("Alert", "02 28") { try IETF.RFC.`9846`.Alert(binary: $0) },
        Structure("Certificate", "00 00 00 06 00 00 01 30 00 00") { try IETF.RFC.`9846`.Handshake.Certificate(binary: $0) },
        Structure("CertificateRequest", "00 00 04 00 2c 00 00") { try IETF.RFC.`9846`.Handshake.CertificateRequest(binary: $0) },
        Structure("CertificateVerify", "08 07 00 01 ab") { try IETF.RFC.`9846`.Handshake.CertificateVerify(binary: $0) },
        Structure("ClientHello", "03 03" + String(repeating: " 07", count: 32) + " 00 00 02 13 01 01 00 00 07 00 2b 00 03 02 03 04") {
            try IETF.RFC.`9846`.Handshake.ClientHello(binary: $0)
        },
        Structure("EncryptedExtensions", "00 04 00 2c 00 00") { try IETF.RFC.`9846`.Handshake.EncryptedExtensions(binary: $0) },
        Structure("KeyUpdate", "01") { try IETF.RFC.`9846`.Handshake.KeyUpdate(binary: $0) },
        Structure("NewSessionTicket", "00 00 00 01 00 00 00 02 00 00 01 ab 00 00") {
            try IETF.RFC.`9846`.Handshake.NewSessionTicket(binary: $0)
        },
        Structure("ServerHello", "03 03" + String(repeating: " 07", count: 32) + " 00 13 01 00 00 00") {
            try IETF.RFC.`9846`.Handshake.ServerHello(binary: $0)
        },
        Structure("HkdfLabel", "00 20 07 74 6c 73 31 33 20 61 00") { try IETF.RFC.`9846`.KeySchedule.HkdfLabel(binary: $0) },
    ]

    @Test(arguments: extensions + messages)
    func `a structure cut short at any byte is refused as truncated`(_ structure: Structure) throws {
        let wire = hex(structure.wire)
        try structure.parse(wire)
        for count in wire.indices {
            #expect(structure.refusal(of: Array(wire.prefix(count))) == "TLS \(structure.name) truncated", "first \(count) bytes")
        }
    }

    @Test(arguments: extensions + messages)
    func `bytes after a structure are refused and counted`(_ structure: Structure) {
        let wire = hex(structure.wire)
        #expect(structure.refusal(of: wire + hex("00")) == "TLS \(structure.name) has 1 trailing bytes")
        #expect(structure.refusal(of: wire + hex("00 00 00")) == "TLS \(structure.name) has 3 trailing bytes")
    }

    @Test(arguments: [
        Structure("early_data has 2 trailing bytes", "") { try IETF.RFC.`9846`.Extension.EarlyData.Indication(binary: $0) },
        Structure("post_handshake_auth has 2 trailing bytes (body must be empty)", "") {
            try IETF.RFC.`9846`.Extension.PostHandshakeAuth(binary: $0)
        },
        Structure("EndOfEarlyData has 2 trailing bytes (body must be empty)", "") {
            try IETF.RFC.`9846`.Handshake.EndOfEarlyData(binary: $0)
        },
    ])
    func `a structure without content refuses any byte`(_ structure: Structure) throws {
        try structure.parse([])
        #expect(structure.refusal(of: hex("00 00")) == "TLS \(structure.name)")
    }

    @Test
    func `a handshake message holds exactly the length it states`() {
        let message = Structure("handshake message", "") { try IETF.RFC.`9846`.Handshake.Message(binary: $0) }
        #expect(message.refusal(of: hex("14 00 00")) == "TLS handshake message truncated")
        #expect(message.refusal(of: hex("14 00 00 00")) == nil)
        #expect(
            message.refusal(of: hex("14 00 00 02 01"))
                == "TLS handshake message length mismatch: declared 2, available 1"
        )
        #expect(
            message.refusal(of: hex("14 00 00 02 01 02 03"))
                == "TLS handshake message length mismatch: declared 2, available 3"
        )
    }

    @Test
    func `a record holds at least its header and the length it states`() throws {
        let record = Structure("record", "") { try IETF.RFC.`9846`.Record(binary: $0) }
        #expect(record.refusal(of: hex("16 03 03 00")) == "TLS record truncated: 4 bytes")
        #expect(record.refusal(of: hex("16 03 03 00 02 01")) == "TLS record truncated: 6 bytes")
        #expect(throws: IETF.RFC.`9846`.Record.Error.fragmentTooLarge(16641)) {
            try IETF.RFC.`9846`.Record(binary: hex("17 03 03 41 01"))
        }
        let empty = try IETF.RFC.`9846`.Record(binary: hex("17 03 01 00 00"))
        #expect(empty.fragment.isEmpty)
        #expect(empty.legacyVersion == .tls1_0)
        #expect(try IETF.RFC.`9846`.Record(binary: hex("16 03 03 00 01 aa bb")).fragment == hex("aa"))
    }
}

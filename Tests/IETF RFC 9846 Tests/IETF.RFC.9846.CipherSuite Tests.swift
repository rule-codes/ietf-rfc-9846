import IETF_RFC_9846
import Testing

extension `IETF.RFC.9846.CipherSuite Tests` {
    @Suite struct Parameters {
        @Test(arguments: [
            (0x1301, "AES-128-GCM", "SHA-256", 16),
            (0x1302, "AES-256-GCM", "SHA-384", 32),
            (0x1303, "ChaCha20-Poly1305", "SHA-256", 32),
            (0x1304, "AES-128-CCM", "SHA-256", 16),
            (0x1305, "AES-128-CCM-8", "SHA-256", 16),
        ])
        func `a TLS 1.3 suite states its cipher, hash and key length`(rawValue: UInt16, cipher: String, hash: String, key: Int) {
            let suite = IETF.RFC.`9846`.CipherSuite(rawValue: rawValue)
            #expect(suite.isTLS13)
            #expect(suite.aeadAlgorithm == cipher)
            #expect(suite.hashAlgorithm == hash)
            #expect(suite.keyLength == key)
        }

        @Test(arguments: [0x1300, 0x1306, 0x002F])
        func `any other suite states none of them`(rawValue: UInt16) {
            let suite = IETF.RFC.`9846`.CipherSuite(rawValue: rawValue)
            #expect(!suite.isTLS13)
            #expect(suite.aeadAlgorithm == nil)
            #expect(suite.hashAlgorithm == nil)
            #expect(suite.keyLength == nil)
        }
    }
}

import Binary
import IETF_RFC_9846
import Testing

extension `IETF.RFC.9846.Extension.KeyShare.ClientHello Tests` {
    @Suite struct `Parse` {
        @Test func `parse rejects an empty key_exchange`() {
            #expect(throws: IETF.RFC.`9846`.Extension.KeyShare.Error.invalidKeyExchangeLength(0)) {
                _ = try IETF.RFC.`9846`.Extension.KeyShare.ClientHello(
                    binary: [Byte(0), Byte(4), Byte(0), Byte(0x1D), Byte(0), Byte(0)]
                )
            }
        }
    }
}

enum `IETF.RFC.9846.Extension.KeyShare.ServerHello Tests` {}

extension `IETF.RFC.9846.Extension.KeyShare.ServerHello Tests` {
    @Suite struct `Parse` {
        @Test func `parse rejects an empty key_exchange`() {
            #expect(throws: IETF.RFC.`9846`.Extension.KeyShare.Error.invalidKeyExchangeLength(0)) {
                _ = try IETF.RFC.`9846`.Extension.KeyShare.ServerHello(
                    binary: [Byte(0), Byte(0x1D), Byte(0), Byte(0)]
                )
            }
        }
    }
}

extension `IETF.RFC.9846.Handshake.Certificate Tests` {
    @Suite struct `Parse` {
        @Test func `parse rejects an empty cert_data`() {
            #expect(throws: IETF.RFC.`9846`.Handshake.Certificate.Error.invalidCertificateDataLength(0)) {
                _ = try IETF.RFC.`9846`.Handshake.Certificate(
                    binary: [Byte(0), Byte(0), Byte(0), Byte(5), Byte(0), Byte(0), Byte(0), Byte(0), Byte(0)]
                )
            }
        }
    }
}

extension `IETF.RFC.9846.Extension.OidFilters Tests` {
    @Suite struct `Parse` {
        @Test func `parse rejects an empty OID`() {
            #expect(throws: IETF.RFC.`9846`.Extension.OidFilters.Error.invalidOIDLength(0)) {
                _ = try IETF.RFC.`9846`.Extension.OidFilters(
                    binary: [Byte(0), Byte(3), Byte(0), Byte(0), Byte(0)]
                )
            }
        }
    }
}

extension `IETF.RFC.9846.Extension.SupportedVersions.ClientHello Tests` {
    @Suite struct `Parse` {
        @Test func `parse rejects an empty version list`() {
            #expect(throws: IETF.RFC.`9846`.Extension.SupportedVersions.Error.invalidVersionCount(0)) {
                _ = try IETF.RFC.`9846`.Extension.SupportedVersions.ClientHello(binary: [Byte(0)])
            }
        }
    }
}

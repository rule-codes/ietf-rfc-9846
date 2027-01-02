import IETF_RFC_5869
import IETF_RFC_9846
import Testing

import struct Cardinal.Cardinal

@Suite struct `IETF.RFC.9846.KeySchedule.Derivation Tests` {
    private static let secret = [Byte](repeating: Byte(2), count: 32)

    private static func expanded(label: String, context: Int) throws -> [Byte] {
        try IETF.RFC.`9846`.KeySchedule.expandLabel(
            .sha256,
            secret: secret,
            label: label,
            context: [Byte](repeating: Byte(1), count: context),
            length: 0x0102
        )
    }

    @Test(arguments: [(1, 0), (249, 255)])
    func `expandLabel expands the secret over the encoded HkdfLabel`(label: Int, context: Int) throws {
        let label = String(repeating: "a", count: label)
        let info = try IETF.RFC.`9846`.KeySchedule.HkdfLabel(
            length: 0x0102,
            label: label,
            context: [Byte](repeating: Byte(1), count: context)
        )
        let expected = try IETF.RFC.`5869`.HKDF(.sha256).expand(
            Self.secret.map(\.underlying),
            info: info.bytes.map(\.underlying),
            length: Cardinal(0x0102)
        )
        #expect(try Self.expanded(label: label, context: context) == expected.map(Byte.init(bitPattern:)))
    }

    @Test
    func `expandLabel refuses a label or a context that has no encoding`() {
        #expect(throws: IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error.invalidLabelLength(6)) {
            try Self.expanded(label: "", context: 0)
        }
        #expect(throws: IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error.invalidLabelLength(256)) {
            try Self.expanded(label: String(repeating: "a", count: 250), context: 0)
        }
        #expect(throws: IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error.invalidContextLength(256)) {
            try Self.expanded(label: "key", context: 256)
        }
    }

    @Test
    func `a length that the hash cannot expand to is refused`() {
        typealias Error = IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error
        #expect(throws: Error.invalidLength(8161)) {
            try IETF.RFC.`9846`.KeySchedule.writeKey(.sha256, secret: [], keyLength: 8161)
        }
        #expect(Error.invalidLength(8161).description == "TLS HkdfLabel length invalid: the hash cannot expand to 8161 bytes")
    }
}

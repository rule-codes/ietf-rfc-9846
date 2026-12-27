import IETF_RFC_9846
import Testing

@Suite struct `IETF.RFC.9846.KeySchedule.Derivation Tests` {
    private static func info(label: String, context: Int) throws -> [Byte] {
        let witness = IETF.RFC.`9846`.KeySchedule.Witness(
            hashLength: 32,
            hash: { $0 },
            extract: { salt, _ in salt },
            expand: { _, info, _ in info }
        )
        return try IETF.RFC.`9846`.KeySchedule.expandLabel(
            witness,
            secret: [],
            label: label,
            context: [Byte](repeating: Byte(1), count: context),
            length: 0x0102
        )
    }

    @Test(arguments: [(1, 0), (249, 255)])
    func `expandLabel hands on the encoded HkdfLabel`(label: Int, context: Int) throws {
        let label = String(repeating: "a", count: label)
        let expected = try IETF.RFC.`9846`.KeySchedule.HkdfLabel(
            length: 0x0102,
            label: label,
            context: [Byte](repeating: Byte(1), count: context)
        )
        #expect(try Self.info(label: label, context: context) == expected.bytes)
    }

    @Test
    func `expandLabel refuses a label or a context that has no encoding`() {
        #expect(throws: IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error.invalidLabelLength(6)) {
            try Self.info(label: "", context: 0)
        }
        #expect(throws: IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error.invalidLabelLength(256)) {
            try Self.info(label: String(repeating: "a", count: 250), context: 0)
        }
        #expect(throws: IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error.invalidContextLength(256)) {
            try Self.info(label: "key", context: 256)
        }
    }
}

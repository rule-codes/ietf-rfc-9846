import Cardinal
import IETF_RFC_9846
import Testing

extension `IETF.RFC.9846.Record.InnerPlaintext Tests` {
    @Suite struct `Edge Case` {
        @Test
        func `padding of the largest count is refused`() {
            #expect(throws: IETF.RFC.`9846`.Record.InnerPlaintext.Error.tooLarge(.max)) {
                try IETF.RFC.`9846`.Record.InnerPlaintext(
                    content: [Byte(1)],
                    type: .applicationData,
                    padding: Cardinal(UInt.max)
                )
            }
        }

        @Test
        func `padding that fills the record is written and read back`() throws {
            let inner = try IETF.RFC.`9846`.Record.InnerPlaintext(content: [], type: .applicationData, padding: 16384)
            #expect(inner.bytes == [Byte(0x17)] + [Byte](repeating: Byte(0), count: 16384))
            #expect(try IETF.RFC.`9846`.Record.InnerPlaintext(binary: inner.bytes) == inner)
        }

        @Test
        func `content over 2^14 bytes and the type invalid are refused`() {
            let error = #expect(throws: IETF.RFC.`9846`.Record.InnerPlaintext.Error.self) {
                try IETF.RFC.`9846`.Record.InnerPlaintext(
                    content: [Byte](repeating: Byte(1), count: 16385),
                    type: .applicationData
                )
            }
            #expect(error?.description == "TLSInnerPlaintext content too large: 16385 bytes (max 16384)")
            #expect(throws: IETF.RFC.`9846`.Record.InnerPlaintext.Error.missingContentType) {
                try IETF.RFC.`9846`.Record.InnerPlaintext(content: [Byte(1)], type: .invalid)
            }
        }
    }
}

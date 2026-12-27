import IETF_RFC_9846
import Testing

extension `IETF.RFC.9846.Record.Protection Tests` {
    @Suite struct Comparison {
        private static func reference(_ iv: [Byte], _ sequence: UInt64) -> [Byte] {
            var nonce = iv
            for index in 0..<8 {
                let byte = UInt8((sequence >> UInt64(56 - 8 * index)) & 0xFF)
                nonce[iv.count - 8 + index] = Byte(nonce[iv.count - 8 + index].underlying ^ byte)
            }
            return nonce
        }

        @Test
        func `the nonce is the write IV XOR the sequence number padded on the left`() throws {
            let spread = (1...100).map { UInt64($0) &* 0x9E37_79B9_7F4A_7C15 }
            for count in [8, 9, 12, 16, 32] {
                let iv = (0..<count).map { Byte(UInt8($0 * 7 + 3)) }
                for sequence in [0, 1, UInt64.max, UInt64.max - 1] + spread {
                    let nonce = try IETF.RFC.`9846`.Record.Protection.nonce(writeIV: iv, sequenceNumber: sequence)
                    #expect(nonce == Self.reference(iv, sequence), "write IV \(iv), sequence number \(sequence)")
                }
            }
        }
    }
}

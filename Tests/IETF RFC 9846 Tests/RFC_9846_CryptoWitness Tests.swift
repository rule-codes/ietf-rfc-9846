import IETF_RFC_2104
import Testing
@testable import IETF_RFC_9846

extension IETF.RFC.`9846`.KeySchedule.Witness {

    static var sha256: IETF.RFC.`9846`.KeySchedule.Witness {
        witness(IETF.RFC.`2104`.HMAC(.sha256), hashLength: 32)
    }

    static var sha384: IETF.RFC.`9846`.KeySchedule.Witness {
        witness(IETF.RFC.`2104`.HMAC(.sha384), hashLength: 48)
    }

    static func witness(_ hmac: IETF.RFC.`2104`.HMAC, hashLength: UInt16) -> IETF.RFC.`9846`.KeySchedule.Witness {
        IETF.RFC.`9846`.KeySchedule.Witness(
            hashLength: hashLength,
            hash: { message in
                hmac.hash(message.map(\.underlying)).map(Byte.init(bitPattern:))
            },
            extract: { salt, ikm in
                hmac.code(for: ikm.map(\.underlying), key: salt.map(\.underlying)).map(Byte.init(bitPattern:))
            },
            expand: { prk, info, length in
                let key = prk.map(\.underlying)
                let infoBytes = info.map(\.underlying)
                var okm: [UInt8] = []
                var previousBlock: [UInt8] = []
                var counter: UInt8 = 1
                while okm.count < length {
                    previousBlock = hmac.code(for: previousBlock + infoBytes + [counter], key: key)
                    okm.append(contentsOf: previousBlock)
                    counter &+= 1
                }
                return okm.prefix(length).map(Byte.init(bitPattern:))
            }
        )
    }
}

private enum StoredWitness {
    static let witness: IETF.RFC.`9846`.KeySchedule.Witness = .sha256
}

extension IETF.RFC.`9846`.KeySchedule.Witness {
    @Suite struct Integration {
        @Test func `a static let stores a witness`() {
            #expect(StoredWitness.witness.hashLength == 32)
        }

        @Test func `a length that the hash cannot expand to is refused`() {
            typealias Error = IETF.RFC.`9846`.KeySchedule.HkdfLabel.Error
            let witness = IETF.RFC.`9846`.KeySchedule.Witness(
                hashLength: 32,
                hash: { $0 },
                extract: { salt, _ in salt },
                expand: { _, _, length throws(Error) in throw .invalidLength(length) }
            )
            #expect(throws: Error.invalidLength(8161)) {
                try IETF.RFC.`9846`.KeySchedule.writeKey(witness, secret: [], keyLength: 8161)
            }
            #expect(Error.invalidLength(8161).description == "TLS HkdfLabel length invalid: the hash cannot expand to 8161 bytes")
        }
    }
}

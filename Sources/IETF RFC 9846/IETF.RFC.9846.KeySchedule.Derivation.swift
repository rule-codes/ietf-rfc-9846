public import Binary
internal import CPU
public import IETF_RFC_2104
internal import IETF_RFC_5869

extension IETF.RFC.`9846`.KeySchedule {

    public static func extract(
        _ hash: IETF.RFC.`2104`.Hash,
        salt: [Byte],
        ikm: [Byte]
    ) -> [Byte] {
        unsafe CPU.Secret.mark(salt.span.bytes)
        unsafe CPU.Secret.mark(ikm.span.bytes)
        var keyingMaterial = ikm.map({ $0.underlying })
        var saltOctets = salt.map({ $0.underlying })
        var extracted = IETF.RFC.`5869`.HKDF(hash).extract(salt: saltOctets, keyingMaterial: keyingMaterial)
        defer {
            CPU.Secret.wipe(&keyingMaterial)
            CPU.Secret.wipe(&saltOctets)
            CPU.Secret.wipe(&extracted)
        }
        let key = extracted.map(Byte.init(bitPattern:))
        unsafe CPU.Secret.mark(key.span.bytes)
        return key
    }

    public static func expandLabel(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte],
        label: some StringProtocol,
        context: [Byte],
        length: UInt16
    ) throws(HkdfLabel.Error) -> [Byte] {
        unsafe CPU.Secret.mark(secret.span.bytes)
        let info = try HkdfLabel.bytes(length: length, label: label, context: context).map({ $0.underlying })
        var pseudorandomKey = secret.map({ $0.underlying })
        defer { CPU.Secret.wipe(&pseudorandomKey) }
        var expanded: [UInt8]
        do throws(IETF.RFC.`5869`.Error) {
            expanded = try IETF.RFC.`5869`.HKDF(hash).expand(pseudorandomKey, info: info, length: Cardinal(UInt(length)))
        } catch {
            throw .invalidLength(Int(length))
        }
        defer { CPU.Secret.wipe(&expanded) }
        let key = [Byte](bitPatterns: expanded)
        unsafe CPU.Secret.mark(key.span.bytes)
        return key
    }

    public static func deriveSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte],
        label: some StringProtocol,
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            hash,
            secret: secret,
            label: label,
            context: transcriptHash,
            length: outputLength(of: hash)
        )
    }

    public static func deriveSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte],
        label: some StringProtocol,
        messages: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(hash, secret: secret, label: label, transcriptHash: digest(hash, of: messages))
    }

    public static func zeros(_ hash: IETF.RFC.`2104`.Hash) -> [Byte] {
        Array(repeating: Byte(0), count: hash.outputLength)
    }

    static func digest(_ hash: IETF.RFC.`2104`.Hash, of messages: [Byte]) -> [Byte] {
        hash(messages.map({ $0.underlying })).map(Byte.init(bitPattern:))
    }

    static func outputLength(of hash: IETF.RFC.`2104`.Hash) -> UInt16 {
        UInt16(hash.outputLength)
    }
}

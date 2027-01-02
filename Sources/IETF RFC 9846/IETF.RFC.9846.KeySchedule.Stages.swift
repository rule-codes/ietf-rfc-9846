public import Binary
public import IETF_RFC_2104

extension IETF.RFC.`9846`.KeySchedule {

    public static func earlySecret(_ hash: IETF.RFC.`2104`.Hash, psk: [Byte]? = nil) -> [Byte] {
        let zeros = zeros(hash)
        return extract(hash, salt: zeros, ikm: psk ?? zeros)
    }

    public static func binderKey(
        _ hash: IETF.RFC.`2104`.Hash,
        earlySecret: [Byte],
        binder: Binder
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: earlySecret,
            label: binder.label,
            transcriptHash: digest(hash, of: [])
        )
    }

    public static func clientEarlyTrafficSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        earlySecret: [Byte],
        clientHello: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: earlySecret,
            label: Label.clientEarlyTraffic,
            messages: clientHello
        )
    }

    public static func earlyExporterSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        earlySecret: [Byte],
        clientHello: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: earlySecret,
            label: Label.earlyExporterSecret,
            messages: clientHello
        )
    }

    public static func derivedSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: secret,
            label: Label.derived,
            transcriptHash: digest(hash, of: [])
        )
    }

    public static func handshakeSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        previousDerived: [Byte],
        sharedSecret: [Byte]
    ) -> [Byte] {
        extract(hash, salt: previousDerived, ikm: sharedSecret)
    }

    public static func clientHandshakeTrafficSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        handshakeSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: handshakeSecret,
            label: Label.clientHandshakeTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func serverHandshakeTrafficSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        handshakeSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: handshakeSecret,
            label: Label.serverHandshakeTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func mainSecret(_ hash: IETF.RFC.`2104`.Hash, previousDerived: [Byte]) -> [Byte] {
        extract(hash, salt: previousDerived, ikm: zeros(hash))
    }

    public static func clientApplicationTrafficSecret0(
        _ hash: IETF.RFC.`2104`.Hash,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: mainSecret,
            label: Label.clientApplicationTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func serverApplicationTrafficSecret0(
        _ hash: IETF.RFC.`2104`.Hash,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: mainSecret,
            label: Label.serverApplicationTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func exporterSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: mainSecret,
            label: Label.exporterSecret,
            transcriptHash: transcriptHash
        )
    }

    public static func resumptionSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            hash,
            secret: mainSecret,
            label: Label.resumptionSecret,
            transcriptHash: transcriptHash
        )
    }

    public static func finishedKey(
        _ hash: IETF.RFC.`2104`.Hash,
        baseKey: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            hash,
            secret: baseKey,
            label: Label.finished,
            context: [],
            length: outputLength(of: hash)
        )
    }

    public static func finishedVerifyData(
        _ hash: IETF.RFC.`2104`.Hash,
        finishedKey: [Byte],
        transcriptHash: [Byte]
    ) -> [Byte] {
        extract(hash, salt: finishedKey, ikm: transcriptHash)
    }

    public static func writeKey(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte],
        keyLength: UInt16
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(hash, secret: secret, label: Label.key, context: [], length: keyLength)
    }

    public static func writeIV(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte],
        ivLength: UInt16
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(hash, secret: secret, label: Label.iv, context: [], length: ivLength)
    }

    public static func nextApplicationTrafficSecret(
        _ hash: IETF.RFC.`2104`.Hash,
        secret: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            hash,
            secret: secret,
            label: Label.trafficUpdate,
            context: [],
            length: outputLength(of: hash)
        )
    }

    public static func resumptionPSK(
        _ hash: IETF.RFC.`2104`.Hash,
        resumptionSecret: [Byte],
        ticketNonce: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            hash,
            secret: resumptionSecret,
            label: Label.resumption,
            context: ticketNonce,
            length: outputLength(of: hash)
        )
    }
}

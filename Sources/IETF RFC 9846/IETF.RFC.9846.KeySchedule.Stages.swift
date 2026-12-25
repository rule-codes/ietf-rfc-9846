public import Binary

extension IETF.RFC.`9846`.KeySchedule {

    public static func earlySecret(_ witness: Witness, psk: [Byte]? = nil) -> [Byte] {
        let zeros = zeros(witness)
        return extract(witness, salt: zeros, ikm: psk ?? zeros)
    }

    public static func binderKey(
        _ witness: Witness,
        earlySecret: [Byte],
        binder: Binder
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: earlySecret,
            label: binder.label,
            transcriptHash: witness.hash([])
        )
    }

    public static func clientEarlyTrafficSecret(
        _ witness: Witness,
        earlySecret: [Byte],
        clientHello: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: earlySecret,
            label: Label.clientEarlyTraffic,
            messages: clientHello
        )
    }

    public static func earlyExporterSecret(
        _ witness: Witness,
        earlySecret: [Byte],
        clientHello: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: earlySecret,
            label: Label.earlyExporterSecret,
            messages: clientHello
        )
    }

    public static func derivedSecret(
        _ witness: Witness,
        secret: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: secret,
            label: Label.derived,
            transcriptHash: witness.hash([])
        )
    }

    public static func handshakeSecret(
        _ witness: Witness,
        previousDerived: [Byte],
        sharedSecret: [Byte]
    ) -> [Byte] {
        extract(witness, salt: previousDerived, ikm: sharedSecret)
    }

    public static func clientHandshakeTrafficSecret(
        _ witness: Witness,
        handshakeSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: handshakeSecret,
            label: Label.clientHandshakeTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func serverHandshakeTrafficSecret(
        _ witness: Witness,
        handshakeSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: handshakeSecret,
            label: Label.serverHandshakeTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func mainSecret(_ witness: Witness, previousDerived: [Byte]) -> [Byte] {
        extract(witness, salt: previousDerived, ikm: zeros(witness))
    }

    public static func clientApplicationTrafficSecret0(
        _ witness: Witness,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: mainSecret,
            label: Label.clientApplicationTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func serverApplicationTrafficSecret0(
        _ witness: Witness,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: mainSecret,
            label: Label.serverApplicationTraffic,
            transcriptHash: transcriptHash
        )
    }

    public static func exporterSecret(
        _ witness: Witness,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: mainSecret,
            label: Label.exporterSecret,
            transcriptHash: transcriptHash
        )
    }

    public static func resumptionSecret(
        _ witness: Witness,
        mainSecret: [Byte],
        transcriptHash: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try deriveSecret(
            witness,
            secret: mainSecret,
            label: Label.resumptionSecret,
            transcriptHash: transcriptHash
        )
    }

    public static func finishedKey(
        _ witness: Witness,
        baseKey: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            witness,
            secret: baseKey,
            label: Label.finished,
            context: [],
            length: witness.hashLength
        )
    }

    public static func finishedVerifyData(
        _ witness: Witness,
        finishedKey: [Byte],
        transcriptHash: [Byte]
    ) -> [Byte] {
        extract(witness, salt: finishedKey, ikm: transcriptHash)
    }

    public static func writeKey(
        _ witness: Witness,
        secret: [Byte],
        keyLength: UInt16
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(witness, secret: secret, label: Label.key, context: [], length: keyLength)
    }

    public static func writeIV(
        _ witness: Witness,
        secret: [Byte],
        ivLength: UInt16
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(witness, secret: secret, label: Label.iv, context: [], length: ivLength)
    }

    public static func nextApplicationTrafficSecret(
        _ witness: Witness,
        secret: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            witness,
            secret: secret,
            label: Label.trafficUpdate,
            context: [],
            length: witness.hashLength
        )
    }

    public static func resumptionPSK(
        _ witness: Witness,
        resumptionSecret: [Byte],
        ticketNonce: [Byte]
    ) throws(HkdfLabel.Error) -> [Byte] {
        try expandLabel(
            witness,
            secret: resumptionSecret,
            label: Label.resumption,
            context: ticketNonce,
            length: witness.hashLength
        )
    }
}

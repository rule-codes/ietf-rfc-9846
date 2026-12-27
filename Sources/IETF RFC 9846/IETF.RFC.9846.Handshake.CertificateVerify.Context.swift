public import Binary

extension IETF.RFC.`9846`.Handshake.CertificateVerify {

    @frozen public enum Context: Hashable {

        case server

        case client
    }
}

extension IETF.RFC.`9846`.Handshake.CertificateVerify.Context {
    public var string: String {
        switch self {
        case .server: return "TLS 1.3, server CertificateVerify"
        case .client: return "TLS 1.3, client CertificateVerify"
        }
    }
}

extension IETF.RFC.`9846`.Handshake.CertificateVerify {

    public static func content(
        _ context: Context,
        transcriptHash: [Byte]
    ) -> [Byte] {
        let string = context.string.utf8
        var bytes: [Byte] = []
        bytes.reserveCapacity(64 + string.count + 1 + transcriptHash.count)
        IETF.RFC.`9846`.Wire.append(Byte(0x20), count: 64, into: &bytes)
        for unit in string {
            bytes.append(Byte(unit))
        }
        bytes.append(Byte(0))
        bytes.append(contentsOf: transcriptHash)
        return bytes
    }
}

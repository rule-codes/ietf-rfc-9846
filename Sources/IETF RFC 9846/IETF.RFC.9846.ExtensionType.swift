public import Binary

extension IETF.RFC.`9846` {

    @frozen public struct ExtensionType: RawRepresentable, Hashable {
        public let rawValue: UInt16

        public init(rawValue: UInt16) {
            self.rawValue = rawValue
        }

        init(__unchecked: Void, rawValue: UInt16) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9846`.ExtensionType {

    public static let serverName = Self(__unchecked: (), rawValue: 0)

    public static let statusRequest = Self(__unchecked: (), rawValue: 5)

    public static let supportedGroups = Self(__unchecked: (), rawValue: 10)

    public static let signatureAlgorithms = Self(__unchecked: (), rawValue: 13)

    public static let useSRTP = Self(__unchecked: (), rawValue: 14)

    public static let heartbeat = Self(__unchecked: (), rawValue: 15)

    public static let alpn = Self(__unchecked: (), rawValue: 16)

    public static let clientCertificateType = Self(__unchecked: (), rawValue: 19)

    public static let serverCertificateType = Self(__unchecked: (), rawValue: 20)

    public static let padding = Self(__unchecked: (), rawValue: 21)

    public static let compressCertificate = Self(__unchecked: (), rawValue: 27)

    public static let recordSizeLimit = Self(__unchecked: (), rawValue: 28)

    public static let delegatedCredential = Self(__unchecked: (), rawValue: 34)

    public static let supportedEKTCiphers = Self(__unchecked: (), rawValue: 39)

    public static let preSharedKey = Self(__unchecked: (), rawValue: 41)

    public static let earlyData = Self(__unchecked: (), rawValue: 42)

    public static let supportedVersions = Self(__unchecked: (), rawValue: 43)

    public static let cookie = Self(__unchecked: (), rawValue: 44)

    public static let pskKeyExchangeModes = Self(__unchecked: (), rawValue: 45)

    public static let certificateAuthorities = Self(__unchecked: (), rawValue: 47)

    public static let oidFilters = Self(__unchecked: (), rawValue: 48)

    public static let postHandshakeAuth = Self(__unchecked: (), rawValue: 49)

    public static let signatureAlgorithmsCert = Self(__unchecked: (), rawValue: 50)

    public static let keyShare = Self(__unchecked: (), rawValue: 51)

    public static let transparencyInfo = Self(__unchecked: (), rawValue: 52)

    public static let externalIDHash = Self(__unchecked: (), rawValue: 55)

    public static let externalSessionID = Self(__unchecked: (), rawValue: 56)

    public static let quicTransportParameters = Self(__unchecked: (), rawValue: 57)

    public static let ticketRequest = Self(__unchecked: (), rawValue: 58)

    public static let echOuterExtensions = Self(__unchecked: (), rawValue: 64768)

    public static let encryptedClientHello = Self(__unchecked: (), rawValue: 65037)
}

extension IETF.RFC.`9846`.ExtensionType: CustomStringConvertible {
    public var description: String {
        switch rawValue {
        case 0: return "server_name"
        case 5: return "status_request"
        case 10: return "supported_groups"
        case 13: return "signature_algorithms"
        case 14: return "use_srtp"
        case 15: return "heartbeat"
        case 16: return "application_layer_protocol_negotiation"
        case 19: return "client_certificate_type"
        case 20: return "server_certificate_type"
        case 21: return "padding"
        case 27: return "compress_certificate"
        case 28: return "record_size_limit"
        case 34: return "delegated_credential"
        case 39: return "supported_ekt_ciphers"
        case 41: return "pre_shared_key"
        case 42: return "early_data"
        case 43: return "supported_versions"
        case 44: return "cookie"
        case 45: return "psk_key_exchange_modes"
        case 47: return "certificate_authorities"
        case 48: return "oid_filters"
        case 49: return "post_handshake_auth"
        case 50: return "signature_algorithms_cert"
        case 51: return "key_share"
        case 52: return "transparency_info"
        case 55: return "external_id_hash"
        case 56: return "external_session_id"
        case 57: return "quic_transport_parameters"
        case 58: return "ticket_request"
        case 64768: return "ech_outer_extensions"
        case 65037: return "encrypted_client_hello"
        default: return "extension(\(rawValue))"
        }
    }
}

extension IETF.RFC.`9846`.ExtensionType: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(value.rawValue, endianness: .big)
    }
}

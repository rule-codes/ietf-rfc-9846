extension IETF.RFC.`9846` {

    @frozen public struct ContentType: RawRepresentable, Hashable {
        public let rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }

        init(__unchecked: Void, rawValue: UInt8) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9846`.ContentType {
    public static let invalid = Self(__unchecked: (), rawValue: 0)

    public static let changeCipherSpec = Self(__unchecked: (), rawValue: 20)

    public static let alert = Self(__unchecked: (), rawValue: 21)

    public static let handshake = Self(__unchecked: (), rawValue: 22)

    public static let applicationData = Self(__unchecked: (), rawValue: 23)
}

extension IETF.RFC.`9846`.ContentType: CustomStringConvertible {
    public var description: String {
        switch rawValue {
        case 0: return "invalid"
        case 20: return "change_cipher_spec"
        case 21: return "alert"
        case 22: return "handshake"
        case 23: return "application_data"
        default: return "content_type(\(rawValue))"
        }
    }
}

extension IETF.RFC.`9846`.ContentType {
    var byte: Byte { Byte(rawValue) }
}

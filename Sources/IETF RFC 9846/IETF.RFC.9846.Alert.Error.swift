extension IETF.RFC.`9846`.Alert {

    @frozen public enum Error: Swift::Error, Equatable {

        case truncated

        case trailingData(_ remaining: Int)

        case unknownLevel(_ value: UInt8)
    }
}

extension IETF.RFC.`9846`.Alert.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .truncated:
            return "TLS Alert truncated"

        case .trailingData(let remaining):
            return "TLS Alert has \(remaining) trailing bytes"

        case .unknownLevel(let value):
            return "TLS Alert has unknown level \(value)"
        }
    }
}

extension IETF.RFC.`9846`.Alert.Error: Swift.Hashable {}

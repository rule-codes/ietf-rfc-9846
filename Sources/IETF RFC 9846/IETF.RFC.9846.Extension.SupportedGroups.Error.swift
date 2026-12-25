extension IETF.RFC.`9846`.Extension.SupportedGroups {

    @frozen public enum Error: Swift::Error, Equatable {

        case truncated

        case trailingData(_ remaining: Int)

        case invalidGroupCount(_ count: Int)

        case duplicateGroup(_ group: IETF.RFC.`9846`.Extension.NamedGroup)
    }
}

extension IETF.RFC.`9846`.Extension.SupportedGroups.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .truncated:
            return "TLS supported_groups truncated"

        case .trailingData(let remaining):
            return "TLS supported_groups has \(remaining) trailing bytes"

        case .invalidGroupCount(let count):
            return "TLS supported_groups group count invalid: \(count) (expected 1...32766)"

        case .duplicateGroup(let group):
            return "TLS supported_groups holds \(group) more than once"
        }
    }
}

extension IETF.RFC.`9846`.Extension.SupportedGroups.Error: Swift.Hashable {}

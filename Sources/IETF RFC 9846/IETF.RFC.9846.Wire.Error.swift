extension IETF.RFC.`9846`.Wire {

    public enum Error: Swift::Error, Equatable {

        case truncated

        case lengthOverflow

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`9846`.Wire.Error: Swift.Hashable {}

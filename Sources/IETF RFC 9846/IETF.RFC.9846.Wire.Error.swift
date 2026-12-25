extension IETF.RFC.`9846`.Wire {

    public enum Error: Swift::Error, Sendable, Equatable {

        case truncated

        case lengthOverflow

        case trailingData(_ remaining: Int)
    }
}

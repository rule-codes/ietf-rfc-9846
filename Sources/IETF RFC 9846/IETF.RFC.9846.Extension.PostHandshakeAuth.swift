public import Binary

extension IETF.RFC.`9846`.Extension {

    @frozen public struct PostHandshakeAuth: Hashable {

        public init() {}
    }
}

extension IETF.RFC.`9846`.Extension.PostHandshakeAuth {
    public static let extensionType: IETF.RFC.`9846`.ExtensionType = .postHandshakeAuth
}

extension IETF.RFC.`9846`.Extension.PostHandshakeAuth: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {}

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard bytes.isEmpty else { throw .trailingData(bytes.count) }
        self.init()
    }
}

extension IETF.RFC.`9846`.Extension.PostHandshakeAuth: IETF.RFC.`9846`.Extension.Payload {
    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

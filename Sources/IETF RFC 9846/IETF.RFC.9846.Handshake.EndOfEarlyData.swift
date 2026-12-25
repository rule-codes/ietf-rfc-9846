public import Binary

extension IETF.RFC.`9846`.Handshake {

    @frozen public struct EndOfEarlyData: Hashable {

        public init() {}
    }
}

extension IETF.RFC.`9846`.Handshake.EndOfEarlyData {
    public static let handshakeType: IETF.RFC.`9846`.Handshake.MessageType = .endOfEarlyData
}

extension IETF.RFC.`9846`.Handshake.EndOfEarlyData: Binary.Serializable {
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

extension IETF.RFC.`9846`.Handshake.EndOfEarlyData: IETF.RFC.`9846`.Handshake.Payload {
    public var message: IETF.RFC.`9846`.Handshake.Message {
        IETF.RFC.`9846`.Handshake.Message(self)
    }
}

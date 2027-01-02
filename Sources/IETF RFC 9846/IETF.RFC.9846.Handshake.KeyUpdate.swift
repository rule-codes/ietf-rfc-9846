public import Binary

extension IETF.RFC.`9846`.Handshake {

    @frozen public struct KeyUpdate: Hashable {

        public let requestUpdate: Request

        public init(requestUpdate: Request) {
            self.requestUpdate = requestUpdate
        }
    }
}

extension IETF.RFC.`9846`.Handshake.KeyUpdate {
    public static let handshakeType: IETF.RFC.`9846`.Handshake.MessageType = .keyUpdate

    public static let maxCount: UInt64 = 0xFFFF_FFFF_FFFF
}

extension IETF.RFC.`9846`.Handshake.KeyUpdate: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ update: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(update.requestUpdate.byte)
    }

    @inlinable
    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(reading: Array(bytes))
    }

    @usableFromInline
    init(reading bytes: [Byte]) throws(Error) {
        var reader = IETF.RFC.`9846`.Wire.Reader(bytes)
        let raw: UInt8
        do throws(IETF.RFC.`9846`.Wire.Error) {
            raw = try reader.byte()
        } catch {
            throw .truncated
        }
        guard reader.isAtEnd else { throw .trailingData(reader.remaining) }
        self.init(requestUpdate: Request(rawValue: raw))
    }
}

extension IETF.RFC.`9846`.Handshake.KeyUpdate: IETF.RFC.`9846`.Handshake.Payload {
    public var message: IETF.RFC.`9846`.Handshake.Message {
        IETF.RFC.`9846`.Handshake.Message(self)
    }
}

public import Binary

extension IETF.RFC.`9846`.Handshake {

    @frozen public struct Message: Hashable {

        public let type: MessageType

        public let body: [Byte]

        public init(type: MessageType, body: [Byte]) throws(Error) {
            guard body.count <= 0xFF_FFFF else {
                throw Error.bodyTooLong(body.count)
            }
            self.type = type
            self.body = body
        }

        init(__unchecked: Void, type: MessageType, body: [Byte]) {
            self.type = type
            self.body = body
        }
    }
}

extension IETF.RFC.`9846`.Handshake.Message {
    init<Payload: IETF.RFC.`9846`.Handshake.Payload>(_ payload: Payload) {
        self.init(__unchecked: (), type: Payload.handshakeType, body: payload.bytes)
    }
}

extension IETF.RFC.`9846`.Handshake.Message: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

        buffer.append(message.type.byte)

        let length = message.body.count
        buffer.append(Byte(UInt8((length >> 16) & 0xFF)))
        buffer.append(Byte(UInt8((length >> 8) & 0xFF)))
        buffer.append(Byte(UInt8(length & 0xFF)))

        buffer.append(contentsOf: message.body)
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let bytes = Array(bytes)
        var reader = IETF.RFC.`9846`.Wire.Reader(bytes)
        let rawType: UInt8
        let length: Int
        do throws(IETF.RFC.`9846`.Wire.Error) {
            rawType = try reader.byte()
            length = Int(try reader.uint24())
        } catch {
            throw .truncated
        }
        let body = Array(bytes.dropFirst(4))
        guard body.count == length else {
            throw .lengthMismatch(length, body.count)
        }

        self.init(
            __unchecked: (),
            type: IETF.RFC.`9846`.Handshake.MessageType(rawValue: rawType),
            body: body
        )
    }
}

public import Binary
public import struct Cardinal.Cardinal

extension IETF.RFC.`9846`.Handshake {

    @frozen public struct Reader {

        @usableFromInline var buffer: [Byte]

        @usableFromInline var start: Int

        public let maximumBodyLength: Cardinal

        public init(maximumBodyLength: Cardinal = Cardinal(0xFF_FFFF as UInt)) {
            self.buffer = []
            self.start = 0
            self.maximumBodyLength = min(maximumBodyLength, Cardinal(0xFF_FFFF as UInt))
        }
    }
}

extension IETF.RFC.`9846`.Handshake.Reader {

    public var pending: Int { unread.remaining }

    public mutating func append<Bytes: Swift::Sequence>(_ fragment: Bytes)
    where Bytes.Element == Byte {
        buffer.append(contentsOf: fragment)
    }

    public mutating func next() throws(IETF.RFC.`9846`.Handshake.Message.Error)
        -> IETF.RFC.`9846`.Handshake.Message?
    {
        guard let (rawType, body, end) = try frame() else { return nil }
        start = end
        if start == buffer.count {
            buffer.removeAll(keepingCapacity: true)
            start = 0
        }
        return try IETF.RFC.`9846`.Handshake.Message(
            type: IETF.RFC.`9846`.Handshake.MessageType(rawValue: rawType),
            body: body
        )
    }
}

extension IETF.RFC.`9846`.Handshake.Reader {

    private var unread: IETF.RFC.`9846`.Wire.Reader { IETF.RFC.`9846`.Wire.Reader(buffer, after: start) }

    private func frame() throws(IETF.RFC.`9846`.Handshake.Message.Error)
        -> (type: UInt8, body: [Byte], end: Int)?
    {
        var reader = unread
        let type: UInt8
        let length: UInt32
        do throws(IETF.RFC.`9846`.Wire.Error) {
            type = try reader.byte()
            length = try reader.uint24()
        } catch {
            return nil
        }
        guard Cardinal(UInt(length)) <= maximumBodyLength else {
            throw .bodyTooLong(Int(length))
        }
        do throws(IETF.RFC.`9846`.Wire.Error) {
            let body = try reader.take(length)
            return (type, body, reader.position)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`9846`.Handshake.Reader: Swift.Equatable {}
extension IETF.RFC.`9846`.Handshake.Reader: Swift.Hashable {}

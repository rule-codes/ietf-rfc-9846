public import Binary
internal import CPU
public import struct Cardinal.Cardinal

extension IETF.RFC.`9846`.Record {

    @frozen public struct InnerPlaintext: Hashable {

        public let content: [Byte]

        public let type: IETF.RFC.`9846`.ContentType

        public let padding: Cardinal

        public init(
            content: [Byte],
            type: IETF.RFC.`9846`.ContentType,
            padding: Cardinal = .zero
        ) throws(Error) {
            guard content.count <= IETF.RFC.`9846`.Record.Limits.maxPlaintextLength else {
                throw Error.contentTooLarge(content.count)
            }
            let length = IETF.RFC.`9846`.Wire.sum(content.count + 1, Int(clamping: padding))
            guard length <= IETF.RFC.`9846`.Record.Limits.maxInnerPlaintextLength else {
                throw Error.tooLarge(length)
            }
            guard type != .invalid else {
                throw Error.missingContentType
            }
            self.content = content
            self.type = type
            self.padding = padding
        }

        init(
            __unchecked: Void,
            content: [Byte],
            type: IETF.RFC.`9846`.ContentType,
            padding: Cardinal
        ) {
            self.content = content
            self.type = type
            self.padding = padding
        }
    }
}

extension IETF.RFC.`9846`.Record.InnerPlaintext: Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ inner: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(contentsOf: inner.content)
        buffer.append(inner.type.byte)
        IETF.RFC.`9846`.Wire.append(Byte(0), count: Int(clamping: inner.padding), into: &buffer)
    }

    @inlinable
    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(reading: Array(bytes))
    }

    @usableFromInline
    init(reading bytes: [Byte]) throws(Error) {
        guard bytes.count <= IETF.RFC.`9846`.Record.Limits.maxInnerPlaintextLength else {
            throw Error.tooLarge(bytes.count)
        }
        for index in bytes.indices.reversed() {
            let octet = CPU.Secret.release(bytes[index].underlying)
            guard octet != 0 else { continue }
            let type = IETF.RFC.`9846`.ContentType(rawValue: octet)
            if index == 0, type == .handshake || type == .alert {
                throw Error.emptyContent(type)
            }
            self.init(
                __unchecked: (),
                content: Array(bytes[..<index]),
                type: type,
                padding: Cardinal(UInt(clamping: bytes.endIndex - index - 1))
            )
            return
        }
        throw Error.missingContentType
    }
}

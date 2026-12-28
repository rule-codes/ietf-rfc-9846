public import Binary
internal import CPU

public import struct Cardinal.Cardinal

extension IETF.RFC.`9846`.Record {

    public enum Protection {}
}

extension IETF.RFC.`9846`.Record.Protection {

    public static func nonce(
        writeIV: [Byte],
        sequenceNumber: UInt64
    ) throws(Error) -> [Byte] {
        unsafe CPU.Secret.mark(writeIV.span.bytes)
        guard writeIV.count >= 8 else {
            throw Error.writeIVTooShort(writeIV.count)
        }
        var shift = writeIV.count &* 8
        return writeIV.map { byte in
            shift &-= 8
            return Byte(byte.underlying ^ UInt8(truncatingIfNeeded: sequenceNumber >> shift))
        }
    }

    public static func additionalData(length: Cardinal) throws(Error) -> [Byte] {
        let length = Int(clamping: length)
        guard length <= IETF.RFC.`9846`.Record.Limits.maxCiphertextLength else {
            throw Error.ciphertextTooLarge(length)
        }
        var bytes: [Byte] = []
        bytes.reserveCapacity(IETF.RFC.`9846`.Record.Limits.headerSize)
        bytes.append(IETF.RFC.`9846`.ContentType.applicationData.byte)
        IETF.RFC.`9846`.ProtocolVersion.legacy.serialize(into: &bytes)
        IETF.RFC.`9846`.Wire.appendLength16(length, into: &bytes)
        return bytes
    }
}

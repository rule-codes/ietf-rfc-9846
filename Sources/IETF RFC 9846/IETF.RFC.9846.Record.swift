public import Binary

extension IETF.RFC.`9846` {

    @frozen public struct Record: Hashable {

        public let contentType: ContentType

        public let legacyVersion: ProtocolVersion

        public let fragment: [Byte]

        public init(
            contentType: ContentType,
            fragment: [Byte]
        ) throws(Error) {
            guard fragment.count <= Limits.maxPlaintextLength else {
                throw Error.fragmentTooLarge(fragment.count)
            }
            self.contentType = contentType
            self.legacyVersion = .legacy
            self.fragment = fragment
        }

        init(
            __unchecked: Void,
            contentType: ContentType,
            legacyVersion: ProtocolVersion,
            fragment: [Byte]
        ) {
            self.contentType = contentType
            self.legacyVersion = legacyVersion
            self.fragment = fragment
        }
    }
}

extension IETF.RFC.`9846`.Record: Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ record: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

        buffer.append(record.contentType.byte)

        record.legacyVersion.serialize(into: &buffer)

        IETF.RFC.`9846`.Wire.appendVector16(record.fragment, into: &buffer)
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let bytes = Array(bytes)
        guard bytes.count >= 5 else {
            throw Error.truncated(bytes.count)
        }

        self.contentType = IETF.RFC.`9846`.ContentType(rawValue: bytes[0].underlying)
        self.legacyVersion = IETF.RFC.`9846`.ProtocolVersion(rawValue: (UInt16(bytes[1].underlying) << 8) | UInt16(bytes[2].underlying))

        let length = Int((UInt16(bytes[3].underlying) << 8) | UInt16(bytes[4].underlying))

        guard length <= Limits.maxCiphertextLength else {
            throw Error.fragmentTooLarge(length)
        }

        guard bytes.count >= 5 + length else {
            throw Error.truncated(bytes.count)
        }

        self.fragment = Array(bytes[5..<5 + length])
    }
}

extension IETF.RFC.`9846`.Record {

    public init(encryptedRecord: [Byte]) throws(Error) {
        guard encryptedRecord.count <= Limits.maxCiphertextLength else {
            throw Error.fragmentTooLarge(encryptedRecord.count)
        }
        self.init(
            __unchecked: (),
            contentType: .applicationData,
            legacyVersion: .legacy,
            fragment: encryptedRecord
        )
    }
}

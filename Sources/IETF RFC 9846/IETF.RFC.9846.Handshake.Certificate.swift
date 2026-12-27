public import Binary

extension IETF.RFC.`9846`.Handshake {

    @frozen public struct Certificate: Hashable {

        public let certificateRequestContext: [Byte]

        public let certificateList: [Entry]

        public init(certificateRequestContext: [Byte] = [], certificateList: [Entry]) throws(Error) {
            guard certificateRequestContext.count <= 0xFF else {
                throw Error.invalidContextLength(certificateRequestContext.count)
            }
            let blockLength = IETF.RFC.`9846`.Wire.length(of: certificateList) { $0.encodedLength }
            guard blockLength <= 0xFF_FFFF - 4 - certificateRequestContext.count else {
                throw Error.certificateListTooLong(blockLength)
            }
            self.certificateRequestContext = certificateRequestContext
            self.certificateList = certificateList
        }
    }
}

extension IETF.RFC.`9846`.Handshake.Certificate {
    public static let handshakeType: IETF.RFC.`9846`.Handshake.MessageType = .certificate
}

extension IETF.RFC.`9846`.Handshake.Certificate: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ certificate: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        IETF.RFC.`9846`.Wire.appendVector8(certificate.certificateRequestContext, into: &buffer)

        IETF.RFC.`9846`.Wire.appendLength24(
            IETF.RFC.`9846`.Wire.length(of: certificate.certificateList) { $0.encodedLength },
            into: &buffer
        )
        for entry in certificate.certificateList {
            Entry.serialize(entry, into: &buffer)
        }
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`9846`.Wire.Reader(Array(bytes))
        let context: [Byte]
        let entries: [Entry]
        do throws(IETF.RFC.`9846`.Wire.Error) {
            context = try reader.vector8()
            var sub = try reader.block24()
            entries = try sub.elements(minimumSize: 5) { cursor throws(IETF.RFC.`9846`.Wire.Error) in
                try IETF.RFC.`9846`.Handshake.Certificate.Entry(reading: &cursor)
            }
            try reader.expectEnd()
        } catch {
            switch error {
            case .trailingData(let n): throw .trailingData(n)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }
        for entry in entries {
            _ = try Entry(certificateData: entry.certificateData, extensions: entry.extensions)
        }
        try self.init(
            certificateRequestContext: context,
            certificateList: entries
        )
    }
}

extension IETF.RFC.`9846`.Handshake.Certificate: IETF.RFC.`9846`.Handshake.Payload {
    public var message: IETF.RFC.`9846`.Handshake.Message {
        IETF.RFC.`9846`.Handshake.Message(self)
    }
}

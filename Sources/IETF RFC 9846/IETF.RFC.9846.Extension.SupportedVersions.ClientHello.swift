public import Binary

extension IETF.RFC.`9846`.Extension.SupportedVersions {

    @frozen public struct ClientHello: Hashable {

        public let versions: [IETF.RFC.`9846`.ProtocolVersion]

        public init(
            versions: [IETF.RFC.`9846`.ProtocolVersion]
        ) throws(IETF.RFC.`9846`.Extension.SupportedVersions.Error) {
            guard (1...127).contains(versions.count) else {
                throw .invalidVersionCount(versions.count)
            }
            self.versions = versions
        }
    }
}

extension IETF.RFC.`9846`.Extension.SupportedVersions.ClientHello: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        IETF.RFC.`9846`.Wire.appendLength8(value.versions.count * 2, into: &buffer)
        for version in value.versions {
            version.serialize(into: &buffer)
        }
    }

    public init<Bytes: Swift::Collection>(
        binary bytes: Bytes
    ) throws(IETF.RFC.`9846`.Extension.SupportedVersions.Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`9846`.Wire.Reader(Array(bytes))
        let versions: [IETF.RFC.`9846`.ProtocolVersion]
        do throws(IETF.RFC.`9846`.Wire.Error) {
            var sub = try reader.block8()
            versions = try sub.elements(minimumSize: 2) { cursor throws(IETF.RFC.`9846`.Wire.Error) in
                IETF.RFC.`9846`.ProtocolVersion(rawValue: try cursor.uint16())
            }
            try reader.expectEnd()
        } catch {
            switch error {
            case .trailingData(let n): throw .trailingData(n)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }
        try self.init(versions: versions)
    }
}

extension IETF.RFC.`9846`.Extension.SupportedVersions.ClientHello: IETF.RFC.`9846`.Extension.Payload {
    static var extensionType: IETF.RFC.`9846`.ExtensionType { IETF.RFC.`9846`.Extension.SupportedVersions.extensionType }

    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

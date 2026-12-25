public import Binary

extension IETF.RFC.`9846`.Extension.SupportedVersions {

    @frozen public struct ServerHello: Hashable {

        public let selectedVersion: IETF.RFC.`9846`.ProtocolVersion

        public init(selectedVersion: IETF.RFC.`9846`.ProtocolVersion) {
            self.selectedVersion = selectedVersion
        }
    }
}

extension IETF.RFC.`9846`.Extension.SupportedVersions.ServerHello: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.selectedVersion.serialize(into: &buffer)
    }

    public init<Bytes: Swift::Collection>(
        binary bytes: Bytes
    ) throws(IETF.RFC.`9846`.Extension.SupportedVersions.Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`9846`.Wire.Reader(Array(bytes))
        do throws(IETF.RFC.`9846`.Wire.Error) {
            let version = try reader.uint16()
            try reader.expectEnd()
            self.init(selectedVersion: IETF.RFC.`9846`.ProtocolVersion(rawValue: version))
        } catch {
            switch error {
            case .trailingData(let n): throw .trailingData(n)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }
    }
}

extension IETF.RFC.`9846`.Extension.SupportedVersions.ServerHello: IETF.RFC.`9846`.Extension.Payload {
    static var extensionType: IETF.RFC.`9846`.ExtensionType { IETF.RFC.`9846`.Extension.SupportedVersions.extensionType }

    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

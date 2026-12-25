public import Binary

extension IETF.RFC.`9846`.Extension.EarlyData {

    @frozen public struct Indication: Hashable {

        public init() {}
    }
}

extension IETF.RFC.`9846`.Extension.EarlyData.Indication: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

    }

    public init<Bytes: Swift::Collection>(
        binary bytes: Bytes
    ) throws(IETF.RFC.`9846`.Extension.EarlyData.Error)
    where Bytes.Element == Byte {
        guard bytes.isEmpty else { throw .trailingData(bytes.count) }
        self.init()
    }
}

extension IETF.RFC.`9846`.Extension.EarlyData.Indication: IETF.RFC.`9846`.Extension.Payload {
    static var extensionType: IETF.RFC.`9846`.ExtensionType { IETF.RFC.`9846`.Extension.EarlyData.extensionType }

    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

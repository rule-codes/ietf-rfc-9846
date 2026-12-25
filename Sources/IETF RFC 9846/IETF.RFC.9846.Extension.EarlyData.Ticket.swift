public import Binary

extension IETF.RFC.`9846`.Extension.EarlyData {

    @frozen public struct Ticket: Hashable {

        public let maxEarlyDataSize: UInt32

        public init(maxEarlyDataSize: UInt32) {
            self.maxEarlyDataSize = maxEarlyDataSize
        }
    }
}

extension IETF.RFC.`9846`.Extension.EarlyData.Ticket: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.maxEarlyDataSize.bytes(into: &buffer, endianness: .big)
    }

    public init<Bytes: Swift::Collection>(
        binary bytes: Bytes
    ) throws(IETF.RFC.`9846`.Extension.EarlyData.Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`9846`.Wire.Reader(Array(bytes))
        do throws(IETF.RFC.`9846`.Wire.Error) {
            let size = try reader.uint32()
            try reader.expectEnd()
            self.init(maxEarlyDataSize: size)
        } catch {
            switch error {
            case .trailingData(let n): throw .trailingData(n)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }
    }
}

extension IETF.RFC.`9846`.Extension.EarlyData.Ticket: IETF.RFC.`9846`.Extension.Payload {
    static var extensionType: IETF.RFC.`9846`.ExtensionType { IETF.RFC.`9846`.Extension.EarlyData.extensionType }

    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

public import Binary

extension IETF.RFC.`9846`.Extension {

    @frozen public struct SupportedGroups: Hashable {

        public let namedGroupList: [NamedGroup]

        public init(namedGroupList: [NamedGroup]) throws(Error) {
            guard (1...32766).contains(namedGroupList.count) else {
                throw Error.invalidGroupCount(namedGroupList.count)
            }
            let groups = namedGroupList.sorted(by: NamedGroup.precedes)
            for (group, next) in zip(groups, groups.dropFirst()) where group == next {
                throw Error.duplicateGroup(group)
            }
            self.namedGroupList = namedGroupList
        }

        init(__unchecked: Void, namedGroupList: [NamedGroup]) {
            self.namedGroupList = namedGroupList
        }
    }
}

extension IETF.RFC.`9846`.Extension.SupportedGroups {
    public static let extensionType: IETF.RFC.`9846`.ExtensionType = .supportedGroups
}

extension IETF.RFC.`9846`.Extension.SupportedGroups: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        IETF.RFC.`9846`.Wire.appendUInt16List(value.namedGroupList, into: &buffer)
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`9846`.Wire.Reader(Array(bytes))
        do throws(IETF.RFC.`9846`.Wire.Error) {
            let values = try reader.uint16List(IETF.RFC.`9846`.Extension.NamedGroup.init(rawValue:))
            try reader.expectEnd()
            self.init(__unchecked: (), namedGroupList: values)
        } catch {
            switch error {
            case .trailingData(let n): throw .trailingData(n)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }
        self = try Self(namedGroupList: namedGroupList)
    }
}

extension IETF.RFC.`9846`.Extension.SupportedGroups: IETF.RFC.`9846`.Extension.Payload {
    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

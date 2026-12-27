public import Binary

extension IETF.RFC.`9846`.Extension {

    @frozen public struct CertificateAuthorities: Hashable {

        public let authorities: [[Byte]]

        public init(authorities: [[Byte]]) throws(Error) {
            guard !authorities.isEmpty else { throw Error.truncated }
            for authority in authorities {
                guard (1...0xFFFF).contains(authority.count) else {
                    throw Error.invalidAuthorityLength(authority.count)
                }
            }
            let blockLength = Self.blockLength(authorities)
            guard blockLength <= 0xFFFD else {
                throw Error.authoritiesTooLong(blockLength)
            }
            self.authorities = authorities
        }

        init(__unchecked: Void, authorities: [[Byte]]) {
            self.authorities = authorities
        }
    }
}

extension IETF.RFC.`9846`.Extension.CertificateAuthorities {
    static func blockLength(_ authorities: [[Byte]]) -> Int {
        IETF.RFC.`9846`.Wire.length(of: authorities) { 2 + $0.count }
    }
}

extension IETF.RFC.`9846`.Extension.CertificateAuthorities {
    public static let extensionType: IETF.RFC.`9846`.ExtensionType = .certificateAuthorities
}

extension IETF.RFC.`9846`.Extension.CertificateAuthorities: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        IETF.RFC.`9846`.Wire.appendLength16(blockLength(value.authorities), into: &buffer)
        for authority in value.authorities {
            IETF.RFC.`9846`.Wire.appendVector16(authority, into: &buffer)
        }
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`9846`.Wire.Reader(Array(bytes))
        do throws(IETF.RFC.`9846`.Wire.Error) {
            var sub = try reader.block16()
            let authorities = try sub.elements(minimumSize: 2) { cursor throws(IETF.RFC.`9846`.Wire.Error) in
                try cursor.vector16()
            }
            try reader.expectEnd()
            self.init(__unchecked: (), authorities: authorities)
        } catch {
            switch error {
            case .trailingData(let n): throw .trailingData(n)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }
        self = try Self(authorities: authorities)
    }
}

extension IETF.RFC.`9846`.Extension.CertificateAuthorities: IETF.RFC.`9846`.Extension.Payload {
    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        IETF.RFC.`9846`.Extension.Data(self)
    }
}

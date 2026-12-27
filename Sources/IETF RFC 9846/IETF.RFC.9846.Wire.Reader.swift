public import Binary

extension IETF.RFC.`9846`.Wire {

    public struct Reader {

        private let bytes: [Byte]

        private(set) var position: Int

        private let end: Int

        public init(_ bytes: [Byte]) {
            self.init(bytes, from: 0, to: bytes.count)
        }

        private init(_ bytes: [Byte], from position: Int, to end: Int) {
            self.bytes = bytes
            self.position = position
            self.end = end
        }
    }
}

extension IETF.RFC.`9846`.Wire.Reader {
    init(_ bytes: [Byte], after count: Int) {
        self.init(bytes, from: count, to: bytes.count)
    }

    var remaining: Int { end &- position }

    var isAtEnd: Bool { position >= end }

    private mutating func advance(_ count: UInt32) throws(IETF.RFC.`9846`.Wire.Error) -> Int {
        guard remaining >= count else { throw .truncated }
        defer { position &+= Int(count) }
        return position
    }

    private mutating func slice(_ count: UInt32) throws(IETF.RFC.`9846`.Wire.Error) -> ArraySlice<Byte> {
        let start = try advance(count)
        return bytes[start..<position]
    }

    mutating func byte() throws(IETF.RFC.`9846`.Wire.Error) -> UInt8 {
        guard position < end else { throw .truncated }
        defer { position &+= 1 }
        return bytes[position].underlying
    }

    mutating func uint16() throws(IETF.RFC.`9846`.Wire.Error) -> UInt16 {
        guard remaining >= 2, let value = UInt16(bytes: try slice(2), endianness: .big) else {
            throw .truncated
        }
        return value
    }

    public mutating func uint24() throws(IETF.RFC.`9846`.Wire.Error) -> UInt32 {
        let a = try byte()
        let b = try byte()
        let c = try byte()
        return (UInt32(a) << 16) | (UInt32(b) << 8) | UInt32(c)
    }

    mutating func uint32() throws(IETF.RFC.`9846`.Wire.Error) -> UInt32 {
        guard remaining >= 4, let value = UInt32(bytes: try slice(4), endianness: .big) else {
            throw .truncated
        }
        return value
    }

    mutating func take(_ count: UInt32) throws(IETF.RFC.`9846`.Wire.Error) -> [Byte] {
        Array(try slice(count))
    }

    mutating func vector8() throws(IETF.RFC.`9846`.Wire.Error) -> [Byte] {
        let count = UInt32(try byte())
        return try take(count)
    }

    mutating func vector16() throws(IETF.RFC.`9846`.Wire.Error) -> [Byte] {
        let count = UInt32(try uint16())
        return try take(count)
    }

    mutating func vector24() throws(IETF.RFC.`9846`.Wire.Error) -> [Byte] {
        let count = try uint24()
        return try take(count)
    }

    mutating func block(_ count: UInt32) throws(IETF.RFC.`9846`.Wire.Error) -> Self {
        let start = try advance(count)
        return Self(bytes, from: start, to: position)
    }

    mutating func block8() throws(IETF.RFC.`9846`.Wire.Error) -> Self {
        try block(UInt32(try byte()))
    }

    mutating func block16() throws(IETF.RFC.`9846`.Wire.Error) -> Self {
        try block(UInt32(try uint16()))
    }

    mutating func block24() throws(IETF.RFC.`9846`.Wire.Error) -> Self {
        try block(try uint24())
    }

    mutating func uint16List<Value>(
        _ value: (UInt16) -> Value
    ) throws(IETF.RFC.`9846`.Wire.Error) -> [Value] {
        var sub = try block16()
        return try sub.elements(minimumSize: 2) { cursor throws(IETF.RFC.`9846`.Wire.Error) in
            value(try cursor.uint16())
        }
    }

    mutating func extensions() throws(IETF.RFC.`9846`.Wire.Error) -> [IETF.RFC.`9846`.Extension.Data] {
        var sub = try block16()
        return try sub.elements(minimumSize: 4) { cursor throws(IETF.RFC.`9846`.Wire.Error) in
            try IETF.RFC.`9846`.Extension.Data(reading: &cursor)
        }
    }

    mutating func elements<Element>(
        minimumSize: Int,
        _ read: (inout Self) throws(IETF.RFC.`9846`.Wire.Error) -> Element
    ) throws(IETF.RFC.`9846`.Wire.Error) -> [Element] {
        var result: [Element] = []
        result.reserveCapacity(remaining / minimumSize)
        while !isAtEnd {
            result.append(try read(&self))
        }
        return result
    }

    func expectEnd() throws(IETF.RFC.`9846`.Wire.Error) {
        guard isAtEnd else { throw .trailingData(remaining) }
    }
}

extension IETF.RFC.`9846`.Wire.Reader: Swift.Sendable {}
extension IETF.RFC.`9846`.Wire.Reader: Swift.Equatable {}
extension IETF.RFC.`9846`.Wire.Reader: Swift.Hashable {}

public import Binary

extension IETF.RFC.`9846`.Wire {

    public static func appendUInt24<Buffer: RangeReplaceableCollection>(
        _ value: UInt32,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8((value >> 16) & 0xFF)))
        buffer.append(Byte(UInt8((value >> 8) & 0xFF)))
        buffer.append(Byte(UInt8(value & 0xFF)))
    }

    static func sum(_ lhs: Int, _ rhs: Int) -> Int {
        let (sum, overflow) = lhs.addingReportingOverflow(rhs)
        return overflow ? .max : sum
    }

    static func length<Element>(of elements: [Element], _ length: (Element) -> Int) -> Int {
        elements.reduce(0) { sum($0, length($1)) }
    }

    static func appendLength8<Buffer: RangeReplaceableCollection>(
        _ length: Int,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: length)))
    }

    static func appendLength16<Buffer: RangeReplaceableCollection>(
        _ length: Int,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        UInt16(truncatingIfNeeded: length).bytes(into: &buffer, endianness: .big)
    }

    static func appendLength24<Buffer: RangeReplaceableCollection>(
        _ length: Int,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        appendUInt24(UInt32(truncatingIfNeeded: length), into: &buffer)
    }

    static func append<Buffer: RangeReplaceableCollection>(
        _ byte: Byte,
        count: Int,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        guard count > 0 else { return }
        for _ in 0..<count { buffer.append(byte) }
    }

    static func extensionsBlockLength(_ extensions: [IETF.RFC.`9846`.Extension.Data]) -> Int {
        length(of: extensions) { $0.encodedLength }
    }

    static func appendVector8<Buffer: RangeReplaceableCollection>(
        _ bytes: [Byte],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        appendLength8(bytes.count, into: &buffer)
        buffer.append(contentsOf: bytes)
    }

    static func appendVector16<Buffer: RangeReplaceableCollection>(
        _ bytes: [Byte],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        appendLength16(bytes.count, into: &buffer)
        buffer.append(contentsOf: bytes)
    }

    static func appendVector24<Buffer: RangeReplaceableCollection>(
        _ bytes: [Byte],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        appendLength24(bytes.count, into: &buffer)
        buffer.append(contentsOf: bytes)
    }

    static func appendUInt16List<Element, Buffer: RangeReplaceableCollection>(
        _ elements: [Element],
        into buffer: inout Buffer
    ) where Element: Binary.Serializable & RawRepresentable, Element.RawValue == UInt16, Buffer.Element == Byte {
        appendLength16(elements.count * 2, into: &buffer)
        for element in elements {
            Element.serialize(element, into: &buffer)
        }
    }

    static func appendExtensions<Buffer: RangeReplaceableCollection>(
        _ extensions: [IETF.RFC.`9846`.Extension.Data],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        appendLength16(extensionsBlockLength(extensions), into: &buffer)
        for ext in extensions {
            IETF.RFC.`9846`.Extension.Data.serialize(ext, into: &buffer)
        }
    }
}

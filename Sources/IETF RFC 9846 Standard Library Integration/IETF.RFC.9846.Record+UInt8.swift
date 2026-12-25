#if Byte
    internal import Byte
    public import IETF_RFC_9846

    extension IETF.RFC.`9846`.Record {

        @_disfavoredOverload
        public init(
            contentType: IETF.RFC.`9846`.ContentType,
            fragment: [UInt8]
        ) throws(IETF.RFC.`9846`.Record.Error) {
            try self.init(contentType: contentType, fragment: fragment.map(Byte.init(bitPattern:)))
        }
    }
#endif

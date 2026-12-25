#if Byte
    internal import Byte
    public import IETF_RFC_9846

    extension IETF.RFC.`9846`.Extension.Data {

        @_disfavoredOverload
        public init(type: IETF.RFC.`9846`.ExtensionType, data: [UInt8]) throws(Error) {
            try self.init(type: type, data: data.map(Byte.init(bitPattern:)))
        }
    }
#endif

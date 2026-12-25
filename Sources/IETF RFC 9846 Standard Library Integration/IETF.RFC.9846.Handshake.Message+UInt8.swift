#if Byte
    internal import Byte
    public import IETF_RFC_9846

    extension IETF.RFC.`9846`.Handshake.Message {

        @_disfavoredOverload
        public init(type: IETF.RFC.`9846`.Handshake.MessageType, body: [UInt8]) throws(Error) {
            try self.init(type: type, body: body.map(Byte.init(bitPattern:)))
        }
    }
#endif

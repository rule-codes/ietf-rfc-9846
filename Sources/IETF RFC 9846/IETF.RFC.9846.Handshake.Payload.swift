public import Binary

extension IETF.RFC.`9846`.Handshake {

    protocol Payload: Binary.Serializable {
        static var handshakeType: IETF.RFC.`9846`.Handshake.MessageType { get }
    }
}

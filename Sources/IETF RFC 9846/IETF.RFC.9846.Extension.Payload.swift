public import Binary

extension IETF.RFC.`9846`.Extension {

    protocol Payload: Binary.Serializable {
        static var extensionType: IETF.RFC.`9846`.ExtensionType { get }
    }
}

public import Binary
public import IETF_RFC_2104

extension IETF.RFC.`9846`.KeySchedule {

    @frozen public struct Transcript: Hashable {

        public private(set) var messages: [Byte]

        public init() {
            self.messages = []
        }

        public init(messages: [Byte]) {
            self.messages = messages
        }
    }
}

extension IETF.RFC.`9846`.KeySchedule.Transcript {
    public mutating func append(_ bytes: [Byte]) {
        messages.append(contentsOf: bytes)
    }

    public mutating func append(_ message: IETF.RFC.`9846`.Handshake.Message) {
        IETF.RFC.`9846`.Handshake.Message.serialize(message, into: &messages)
    }

    public func hash(using hash: IETF.RFC.`2104`.Hash) -> [Byte] {
        IETF.RFC.`9846`.KeySchedule.digest(hash, of: messages)
    }
}

public import Binary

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

    public func hash(using witness: IETF.RFC.`9846`.KeySchedule.Witness) -> [Byte] {
        witness.hash(messages)
    }
}

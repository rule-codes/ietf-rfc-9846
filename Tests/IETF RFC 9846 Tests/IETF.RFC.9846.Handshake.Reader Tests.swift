import Cardinal
import IETF_RFC_9846
import Testing

extension `IETF.RFC.9846.Handshake.Reader Tests` {
    @Suite struct Limit {
        @Test
        func `a body of exactly the maximum is read`() throws {
            var reader = IETF.RFC.`9846`.Handshake.Reader(maximumBodyLength: 2)
            reader.append(hex("14 00 00 02 aa bb"))
            #expect(try reader.next()?.body == hex("aa bb"))
            reader.append(hex("14 00 00 03"))
            #expect(throws: IETF.RFC.`9846`.Handshake.Message.Error.bodyTooLong(3)) { try reader.next() }
        }

        @Test
        func `a header cut short waits`() throws {
            var reader = IETF.RFC.`9846`.Handshake.Reader()
            reader.append(hex("14 00 00 00 14 00 00"))
            #expect(try reader.next()?.body == [])
            #expect(reader.pending == 3)
            #expect(try reader.next() == nil)
            reader.append(hex("01 aa"))
            #expect(try reader.next()?.body == hex("aa"))
            #expect(reader.pending == 0)
        }
    }
}

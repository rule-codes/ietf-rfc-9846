import Foundation
import IETF_RFC_9846
import IETF_RFC_9846_Standard_Library_Integration
import Testing

extension IETF.RFC.`9846`.Alert {
    @Suite
    struct `Codable` {

        @Test
        func `Alert round-trips through JSON`() throws {
            let alert = IETF.RFC.`9846`.Alert(level: .fatal, description: .handshakeFailure)
            let data = try JSONEncoder().encode(alert)
            let decoded = try JSONDecoder().decode(IETF.RFC.`9846`.Alert.self, from: data)
            #expect(decoded == alert)
        }

        @Test
        func `Protocol version round-trips through JSON`() throws {
            let version = IETF.RFC.`9846`.ProtocolVersion(major: 3, minor: 4)
            let data = try JSONEncoder().encode(version)
            let decoded = try JSONDecoder().decode(IETF.RFC.`9846`.ProtocolVersion.self, from: data)
            #expect(decoded == version)
        }
    }
}

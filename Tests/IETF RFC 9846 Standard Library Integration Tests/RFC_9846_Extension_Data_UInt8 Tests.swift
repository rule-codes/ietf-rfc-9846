#if Byte
    import IETF_RFC_9846
    import IETF_RFC_9846_Standard_Library_Integration
    import Testing

    enum `IETF.RFC.9846.Extension.Data Tests` {}

    extension `IETF.RFC.9846.Extension.Data Tests` {
        @Suite struct Integration {
            @Test
            func `forwarder agrees with primary byte-domain construction`() throws {
                let uint8Data: [UInt8] = [0x00, 0x05, 0x68, 0x65, 0x6C, 0x6C, 0x6F]
                let ext = try IETF.RFC.`9846`.Extension.Data(type: .serverName, data: uint8Data)
                #expect(ext.type == .serverName)
                #expect(ext.data.count == 7)

                let byteData: [Byte] = uint8Data.map(Byte.init(bitPattern:))
                let primaryExt = try IETF.RFC.`9846`.Extension.Data(type: .serverName, data: byteData)
                #expect(ext == primaryExt)
            }

            @Test
            func `forwarder serializes identically to byte-domain primary`() throws {
                let uint8Data: [UInt8] = [0x00, 0x05, 0x68, 0x65, 0x6C, 0x6C, 0x6F]
                let ext = try IETF.RFC.`9846`.Extension.Data(type: .serverName, data: uint8Data)

                var buffer: [Byte] = []
                IETF.RFC.`9846`.Extension.Data.serialize(ext, into: &buffer)

                #expect(buffer.count == 11)
                #expect(buffer[0] == Byte(bitPattern: 0))
                #expect(buffer[1] == Byte(bitPattern: 0))
            }
        }
    }
#endif

extension IETF.RFC.`9846`.Record {

    @frozen public enum Limits {}
}

extension IETF.RFC.`9846`.Record.Limits {
    public static let maxPlaintextLength = 16384

    public static let maxCiphertextLength = 16384 + 256

    public static let maxInnerPlaintextLength = 16384 + 1

    public static let headerSize = 5

    public static let maxRecordsPerKeyAESGCM: UInt64 = 23_726_566
}

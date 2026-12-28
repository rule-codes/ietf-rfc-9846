import IETF_RFC_2104
import Testing

@testable import IETF_RFC_9846

@Suite
struct `IETF.RFC.9846 ACVP Tests` {

    typealias KeySchedule = IETF.RFC.`9846`.KeySchedule

    @Test
    func `every sample case of NIST is present`() {
        #expect(ACVP.schedules.count == 250)
    }

    @Test(arguments: ACVP.schedules)
    func `the key schedule gives the secrets NIST states`(test: ACVP.Schedule) throws {
        let witness: KeySchedule.Witness =
            switch test.hash {
            case .sha256: .sha256
            case .sha384: .sha384
            }
        let clientHello = hex(test.clientHello)
        let serverHello = hex(test.serverHello)
        let helloHash = witness.hash(clientHello + serverHello)
        let finishedHash = witness.hash(clientHello + serverHello + hex(test.serverFinished))
        let resumptionHash = witness.hash(
            clientHello + serverHello + hex(test.serverFinished) + hex(test.clientFinished)
        )

        let early = KeySchedule.earlySecret(witness, psk: test.psk.map { hex($0) })
        let clientEarlyTraffic = try KeySchedule.clientEarlyTrafficSecret(
            witness,
            earlySecret: early,
            clientHello: clientHello
        )
        #expect(clientEarlyTraffic == hex(test.clientEarlyTraffic))
        let earlyExporter = try KeySchedule.earlyExporterSecret(
            witness,
            earlySecret: early,
            clientHello: clientHello
        )
        #expect(earlyExporter == hex(test.earlyExporter))

        let handshake = KeySchedule.handshakeSecret(
            witness,
            previousDerived: try KeySchedule.derivedSecret(witness, secret: early),
            sharedSecret: test.sharedSecret.map { hex($0) } ?? KeySchedule.zeros(witness)
        )
        let clientHandshakeTraffic = try KeySchedule.clientHandshakeTrafficSecret(
            witness,
            handshakeSecret: handshake,
            transcriptHash: helloHash
        )
        #expect(clientHandshakeTraffic == hex(test.clientHandshakeTraffic))
        let serverHandshakeTraffic = try KeySchedule.serverHandshakeTrafficSecret(
            witness,
            handshakeSecret: handshake,
            transcriptHash: helloHash
        )
        #expect(serverHandshakeTraffic == hex(test.serverHandshakeTraffic))

        let main = KeySchedule.mainSecret(
            witness,
            previousDerived: try KeySchedule.derivedSecret(witness, secret: handshake)
        )
        let clientApplicationTraffic = try KeySchedule.clientApplicationTrafficSecret0(
            witness,
            mainSecret: main,
            transcriptHash: finishedHash
        )
        #expect(clientApplicationTraffic == hex(test.clientApplicationTraffic))
        let serverApplicationTraffic = try KeySchedule.serverApplicationTrafficSecret0(
            witness,
            mainSecret: main,
            transcriptHash: finishedHash
        )
        #expect(serverApplicationTraffic == hex(test.serverApplicationTraffic))
        let exporter = try KeySchedule.exporterSecret(
            witness,
            mainSecret: main,
            transcriptHash: finishedHash
        )
        #expect(exporter == hex(test.exporter))
        let resumption = try KeySchedule.resumptionSecret(
            witness,
            mainSecret: main,
            transcriptHash: resumptionHash
        )
        #expect(resumption == hex(test.resumption))
    }
}

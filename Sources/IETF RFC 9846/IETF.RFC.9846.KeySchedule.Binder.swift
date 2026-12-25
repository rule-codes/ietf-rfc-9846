extension IETF.RFC.`9846`.KeySchedule {

    @frozen public enum Binder: Hashable {
        case external

        case resumption
    }
}

extension IETF.RFC.`9846`.KeySchedule.Binder {
    var label: String {
        switch self {
        case .external: IETF.RFC.`9846`.KeySchedule.Label.externalBinder
        case .resumption: IETF.RFC.`9846`.KeySchedule.Label.resumptionBinder
        }
    }
}

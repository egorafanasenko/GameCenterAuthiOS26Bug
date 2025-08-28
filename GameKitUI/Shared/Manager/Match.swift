import GameKit

public struct Match {
    public private(set) var gkMatch: GKMatch?
}

extension Match {
    public static var zero: Match {
        return Match()
    }
}

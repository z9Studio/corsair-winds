import Foundation

public enum ChronicleKind: Codable, Hashable, Sendable {
    case market(RegionalEventKind)
    case silverFleet
}

/// One fixed beat of the seed-determined world chronicle; identical in every loop.
public struct ChronicleEvent: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let week: Int
    public let portID: String
    public let kind: ChronicleKind
    public let duration: Int

    public init(week: Int, portID: String, kind: ChronicleKind, duration: Int) {
        let tag: String
        switch kind {
        case .market(let event): tag = event.rawValue
        case .silverFleet: tag = "silverFleet"
        }
        self.id = "w\(week)_\(portID)_\(tag)"
        self.week = week
        self.portID = portID
        self.kind = kind
        self.duration = duration
    }

    public func isActive(atWeek w: Int) -> Bool { w >= week && w < week + duration }

    public var summary: String {
        switch kind {
        case .market(let event): return "\(event.displayName) — \(event.marketImpactSummary)"
        case .silverFleet: return "Spanish Silver Fleet at anchor — a laden galleon and two brig escorts."
        }
    }
}

/// The captain's memory logbook. Only set in the Shattered Compass mode.
public struct CompassState: Codable, Sendable, Equatable {
    public var loop: Int = 1
    public var knownEventIDs: Set<String> = []
    public var lootedFleetIDs: Set<String> = []
    public var bestNetWorth: Int = 0
    public var deaths: Int = 0

    public init() {}
}

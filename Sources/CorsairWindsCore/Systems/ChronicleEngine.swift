import Foundation

/// Builds the fixed world chronicle for a seed. Pure: same seed, same history, every loop.
public enum ChronicleEngine {
    public static let loopWeeks = 96
    static let marketEvents: [RegionalEventKind] = [.hurricane, .blockade, .festival, .navalWar, .tradeBoom, .harvestSurplus]

    public static func schedule(seed: UInt64, activePortIDs: [String], pirateHeld: Set<String>) -> [ChronicleEvent] {
        var rng = SeededRandom(seed: seed ^ 0xC0FFEE)
        let tradePorts = activePortIDs.filter { !pirateHeld.contains($0) }
        var events: [ChronicleEvent] = []

        // Same odds as the free-roll in EconomyEngine: 8% per idle week, 2-4 weeks, then one calm week.
        for portID in tradePorts {
            var freeFrom = 0
            for week in 0..<loopWeeks where week >= freeFrom && rng.chance(0.08) {
                let kind = marketEvents[rng.nextInt(in: 0...(marketEvents.count - 1))]
                let duration = rng.nextInt(in: 2...4)
                events.append(ChronicleEvent(week: week, portID: portID, kind: .market(kind), duration: duration))
                freeFrom = week + duration + 1
            }
        }

        guard !tradePorts.isEmpty else { return events }
        var fleetWeeks: [Int] = []
        while fleetWeeks.count < 3 {
            let week = rng.nextInt(in: 10...90)
            guard fleetWeeks.allSatisfy({ abs($0 - week) >= 12 }) else { continue }
            fleetWeeks.append(week)
            let portID = tradePorts[rng.nextInt(in: 0...(tradePorts.count - 1))]
            events.append(ChronicleEvent(week: week, portID: portID, kind: .silverFleet, duration: 2))
        }
        return events.sorted { ($0.week, $0.portID) < ($1.week, $1.portID) }
    }

    /// Liberated ports were pirate-held at the start of the loop, so the schedule stays stable after a liberation.
    public static func schedule(for state: GameState) -> [ChronicleEvent] {
        let pirates = Set(state.ports.values.filter(\.isPirateHeld).map(\.id)).union(state.liberatedPortIDs)
        return schedule(seed: state.seed, activePortIDs: state.activePortIDs, pirateHeld: pirates)
    }

    /// Sets each port's market event from the chronicle instead of rolling dice.
    static func applyMarketEvents(state: inout GameState) {
        let marketByPort = Dictionary(grouping: schedule(for: state).filter { $0.isMarket && $0.isActive(atWeek: state.totalWeeks) }, by: \.portID)
        for portID in state.activePortIDs {
            guard var port = state.ports[portID] else { continue }
            if let event = marketByPort[portID]?.first, case .market(let kind) = event.kind {
                port.activeEvent = kind
                port.eventWeeksRemaining = event.week + event.duration - state.totalWeeks
            } else {
                port.activeEvent = .none
                port.eventWeeksRemaining = 0
            }
            state.ports[portID] = port
        }
    }
}

extension ChronicleEvent {
    public var isMarket: Bool { kind != .silverFleet }
}

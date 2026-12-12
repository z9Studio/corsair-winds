import Foundation

extension EconomyEngine {
    public static func runCustomsInspection(state: inout GameState, rng: inout SeededRandom) -> String? {
        guard let port = state.ports[state.currentPortID], !port.isPirateHeld else { return nil }
        let carriedContraband = Commodity.allCases.filter { good in
            state.ship.quantity(of: good) > 0 && (port.market[good]?.isContraband == true)
        }
        guard !carriedContraband.isEmpty else { return nil }

        let totalCrates = carriedContraband.reduce(0) { $0 + state.ship.quantity(of: $1) }
        var detectionChance = min(0.65, 0.24 + Double(totalCrates) * 0.004)
        if state.ownedItems.contains(.smugglersCrate) {
            detectionChance *= 0.40
        }
        detectionChance *= StoryEngine.customsRiskMultiplier(for: state)
        guard rng.chance(detectionChance) else { return nil }

        var confiscatedNames: [String] = []
        for good in carriedContraband {
            let qty = state.ship.quantity(of: good)
            state.ship.cargo.removeValue(forKey: good)
            confiscatedNames.append("\(qty) \(good.displayName)")
        }
        let fine = min(state.gold, max(250, totalCrates * 35))
        state.gold -= fine
        let summary = "Customs officers boarded your ship and seized \(confiscatedNames.joined(separator: ", ")) plus a \(fine)g fine!"
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Customs Raid", message: summary, category: .contraband), at: 0)
        return summary
    }
}

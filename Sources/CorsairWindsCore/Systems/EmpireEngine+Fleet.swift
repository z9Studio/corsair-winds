import Foundation

/// Hired merchant convoys: commission, reassign, sell back and the weekly route run.
extension EmpireEngine {
    public static let maxConvoys = 5
    public static let captainFee = 5_000

    public static func commissionConvoy(shipClass: ShipClass, buyPortID: String, sellPortID: String, commodity: Commodity, state: inout GameState) throws {
        guard isActive(state) else { throw EmpireError.unavailable }
        guard state.empire.convoys.count < maxConvoys else { throw EmpireError.fleetFull }
        try validateRoute(buyPortID: buyPortID, sellPortID: sellPortID, commodity: commodity, state: state)
        let cost = shipClass.basePrice + captainFee
        guard state.gold >= cost else { throw EmpireError.insufficientGold }
        state.gold -= cost
        state.empire.convoys.append(Convoy(shipClass: shipClass, buyPortID: buyPortID, sellPortID: sellPortID, commodity: commodity))
        logCharter("Convoy Commissioned", "A \(shipClass.displayName) now runs \(commodity.displayName) from \(portName(buyPortID)) to \(portName(sellPortID)).", state: &state)
    }

    public static func reassignConvoy(id: UUID, buyPortID: String, sellPortID: String, commodity: Commodity, state: inout GameState) throws {
        guard let idx = state.empire.convoys.firstIndex(where: { $0.id == id }) else { throw EmpireError.invalidRoute }
        try validateRoute(buyPortID: buyPortID, sellPortID: sellPortID, commodity: commodity, state: state)
        state.empire.convoys[idx].buyPortID = buyPortID
        state.empire.convoys[idx].sellPortID = sellPortID
        state.empire.convoys[idx].commodity = commodity
        state.empire.convoys[idx].lastStatus = "Rerouted"
    }

    public static func sellConvoy(id: UUID, state: inout GameState) {
        guard let idx = state.empire.convoys.firstIndex(where: { $0.id == id }) else { return }
        let convoy = state.empire.convoys.remove(at: idx)
        state.gold += convoy.shipClass.basePrice / 2
        logCharter("Convoy Sold", "Sold the \(convoy.shipClass.displayName) for \(convoy.shipClass.basePrice / 2)g.", state: &state)
    }

    static func validateRoute(buyPortID: String, sellPortID: String, commodity: Commodity, state: GameState) throws {
        let ports = charterPortIDs(state)
        guard buyPortID != sellPortID, ports.contains(buyPortID), ports.contains(sellPortID),
              state.unlockedCommodities.contains(commodity) else { throw EmpireError.invalidRoute }
    }

    /// Weekly raid odds: 8% base, +6% per entrenched rival on the route, -1% per ship tier, never under 2%.
    public static func raidChance(for convoy: Convoy, state: GameState) -> Double {
        let rivals = rivalsEntrenched(in: [convoy.buyPortID, convoy.sellPortID], state: state)
        return max(0.02, 0.08 + 0.06 * Double(rivals) - 0.01 * Double(convoy.shipClass.tierIndex))
    }

    /// Trades every convoy once and returns the fleet's net result after upkeep.
    static func runConvoys(state: inout GameState, rng: inout SeededRandom) -> Int {
        var net = 0
        for convoy in state.empire.convoys {
            var updated = convoy
            let upkeep = convoy.shipClass.monthlyBaseUpkeep / 4
            var profit = 0
            if rng.chance(raidChance(for: convoy, state: state)) {
                if rng.chance(0.15) {
                    state.empire.convoys.removeAll { $0.id == convoy.id }
                    logCharter("Convoy Lost", "Raiders sank your \(convoy.shipClass.displayName) on the \(portName(convoy.sellPortID)) run.", state: &state)
                    net -= upkeep
                    continue
                }
                updated.lastStatus = "Raided"
                logCharter("Convoy Raided", "Raiders plundered your \(convoy.shipClass.displayName) near \(portName(convoy.sellPortID)). Hunt them down!", state: &state)
            } else {
                profit = tradeRoute(convoy, state: &state)
                updated.lastStatus = profit > 0 ? "Sailing" : "Idle: no margin"
            }
            updated.lastProfit = profit - upkeep
            net += updated.lastProfit
            if let idx = state.empire.convoys.firstIndex(where: { $0.id == convoy.id }) { state.empire.convoys[idx] = updated }
        }
        if net >= 0 { state.gold += net } else { FinanceEngine.deductUpkeep(-net, state: &state) }
        return net
    }

    /// Moves up to one hold of goods from the buy port to the sell port at current prices.
    static func tradeRoute(_ convoy: Convoy, state: inout GameState) -> Int {
        guard let buy = state.ports[convoy.buyPortID]?.market[convoy.commodity],
              let sell = state.ports[convoy.sellPortID]?.market[convoy.commodity] else { return 0 }
        let margin = sell.price - buy.price
        // Also capped by buy-port stock so a market never goes negative.
        let quantity = min(convoy.shipClass.baseCargo, sell.maxStock - sell.stock, buy.stock)
        guard margin > 0, quantity > 0 else { return 0 }
        state.ports[convoy.buyPortID]?.market[convoy.commodity]?.stock -= quantity
        state.ports[convoy.sellPortID]?.market[convoy.commodity]?.stock += quantity
        return quantity * margin
    }
}

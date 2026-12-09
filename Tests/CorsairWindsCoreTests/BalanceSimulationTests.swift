import Testing
@testable import CorsairWindsCore

@Suite("Economic Balance Simulation")
struct BalanceSimulationTests {
    @Test("48-week trade loop grows steadily without unbounded runaway wealth")
    func fortyEightWeekSimulation() {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .amara, seed: 2026)
        state.ownedItems.insert(.seaMistTotem)
        state.ship.trait = .evasiveManeuvers
        var rng = SeededRandom(seed: 2027)

        let startWorth = state.netWorth
        var successfulTrades = 0

        for _ in 0..<48 {
            if state.isGameOver { break }
            if state.combat != nil {
                CombatEngine.initiateFlee(state: &state)
                for _ in 0..<40 where state.combat?.isResolved == false {
                    _ = CombatEngine.tick(dt: 0.2, state: &state, rng: &rng)
                }
                if state.combat?.isResolved == true {
                    _ = CombatEngine.finalizeResolvedCombat(state: &state, rng: &rng)
                }
                continue
            }

            for good in Commodity.allCases {
                let qty = state.ship.quantity(of: good)
                if qty > 0, (try? EconomyEngine.sell(commodity: good, quantity: qty, state: &state)) != nil {
                    successfulTrades += 1
                }
            }

            let candidates = state.activePortIDs.filter { $0 != state.currentPortID && state.ports[$0]?.isPirateHeld == false }
            var bestDest = candidates[0]
            var bestGood: Commodity?
            var bestSpread = 0

            for dest in candidates {
                for good in state.unlockedCommodities where !good.canBeContraband {
                    guard let buyEntry = state.currentPort?.market[good],
                          let sellEntry = state.ports[dest]?.market[good],
                          buyEntry.stock > 0 else { continue }
                    let spread = sellEntry.price - buyEntry.price
                    if spread > bestSpread && state.gold >= buyEntry.price {
                        bestSpread = spread
                        bestDest = dest
                        bestGood = good
                    }
                }
            }

            if let good = bestGood, let entry = state.currentPort?.market[good] {
                let unitCost = EconomyEngine.effectiveBuyPrice(state: state, commodity: good, basePrice: entry.price)
                let qty = min(state.ship.availableCargoSlots, min(entry.stock, state.gold / max(1, unitCost)))
                if qty > 0 {
                    _ = try? EconomyEngine.buy(commodity: good, quantity: qty, state: &state)
                }
            }
            _ = VoyageEngine.startVoyage(to: bestDest, state: &state, rng: &rng)
        }

        #expect(successfulTrades > 10)
        #expect(state.netWorth > startWorth)
        #expect(state.netWorth < 50_000_000)
    }
}

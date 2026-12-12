import Foundation
import Testing
@testable import CorsairWindsCore

@Suite("Trade Empire")
struct EmpireTests {
    private func freeGame(seed: UInt64 = 42) -> GameState {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: seed)
        state.gold = 50_000_000
        return state
    }

    private func totalHouseShares(_ state: GameState) -> Int {
        state.empire.charters.values.reduce(0) { $0 + $1.houseShares.values.reduce(0, +) }
    }

    @Test("Share price escalates, the 11th share is refused, majorities cannot be bought out")
    func sharesAndBuyouts() throws {
        var state = freeGame()
        let port = state.currentPortID
        let base = EmpireEngine.basePrice(for: port, state: state)
        #expect([150_000, 300_000, 500_000].contains(base))
        #expect(EmpireEngine.sharePrice(for: port, state: state) == base)
        try EmpireEngine.buyShare(state: &state)
        #expect(EmpireEngine.sharePrice(for: port, state: state) == Int((Double(base) * 1.12).rounded()))
        for _ in 0..<9 { try EmpireEngine.buyShare(state: &state) }
        #expect(state.empire.charter(for: port).playerShares == 10)
        #expect(throws: EmpireError.noFreeShares) { try EmpireEngine.buyShare(state: &state) }

        state.empire.charters[port] = PortCharter(playerShares: 4, houseShares: [.casaMedina: 6])
        #expect(throws: EmpireError.noBuyoutTarget) { try EmpireEngine.buyOutShare(state: &state) }

        state.empire.charters[port] = PortCharter(playerShares: 5, houseShares: [.casaMedina: 5])
        let treasury = state.empire.treasuries[.casaMedina, default: 0]
        let price = EmpireEngine.sharePrice(for: port, state: state)
        let gold = state.gold
        try EmpireEngine.buyOutShare(state: &state)
        #expect(state.empire.charter(for: port).playerShares == 6)
        #expect(state.empire.treasuries[.casaMedina] == treasury + 2 * price)
        #expect(state.gold == gold - 2 * price)

        let worthBefore = state.netWorth
        try EmpireEngine.sellShare(state: &state)
        #expect(state.netWorth < worthBefore)
    }

    @Test("Dividends are credited each week and skipped while the port is blockaded")
    func dividends() {
        var state = freeGame()
        var rng = SeededRandom(seed: 3)
        let port = state.currentPortID
        state.ports[port]?.activeEvent = .none
        state.empire.charters[port] = PortCharter(playerShares: 3)
        let expected = 3 * EmpireEngine.weeklyDividendPerShare(for: port, state: state)
        let gold = state.gold
        let report = EmpireEngine.tickWeek(state: &state, rng: &rng)
        #expect(report.dividends == expected && expected > 0)
        #expect(state.gold == gold + expected)

        state.ports[port]?.activeEvent = .blockade
        #expect(EmpireEngine.tickWeek(state: &state, rng: &rng).dividends == 0)
    }

    @Test("Rivals buy shares over the weeks and buy out a non-majority player share")
    func rivalsBuyAndBuyOut() {
        var state = freeGame()
        var rng = SeededRandom(seed: 7)
        for _ in 0..<12 { _ = EmpireEngine.tickWeek(state: &state, rng: &rng) }
        #expect(totalHouseShares(state) > 0)

        var contested = freeGame()
        let port = contested.currentPortID
        contested.empire.charters[port] = PortCharter(playerShares: 5, houseShares: [.vanDoorn: 5])
        contested.empire.treasuries = Dictionary(uniqueKeysWithValues: MerchantHouse.allCases.map { ($0, 50_000_000) })
        let gold = contested.gold
        let report = EmpireEngine.tickWeek(state: &contested, rng: &rng)
        #expect(contested.empire.charter(for: port).playerShares < 5)
        #expect(contested.gold > gold)
        #expect(report.rivalMoves.contains { $0.contains("bought out your share in \(PortCatalog.definition(for: port).name)") })
    }

    @Test("Convoy profit follows the formula and moves markets; a raid wipes the profit")
    func convoys() throws {
        var state = freeGame()
        let ports = EmpireEngine.charterPortIDs(state)
        let (buyPort, sellPort) = (ports[0], ports[1])
        try EmpireEngine.commissionConvoy(shipClass: .sloop, buyPortID: buyPort, sellPortID: sellPort, commodity: .sugar, state: &state)
        #expect(state.gold == 50_000_000 - ShipClass.sloop.basePrice - EmpireEngine.captainFee)
        state.ports[buyPort]?.market[.sugar]?.price = 10
        state.ports[buyPort]?.market[.sugar]?.stock = 200
        state.ports[sellPort]?.market[.sugar]?.price = 30
        let maxStock = try #require(state.ports[sellPort]?.market[.sugar]?.maxStock)
        state.ports[sellPort]?.market[.sugar]?.stock = maxStock - 50
        let upkeep = ShipClass.sloop.monthlyBaseUpkeep / 4

        var sawProfit = false
        var sawRaid = false
        for seed in UInt64(1)...400 where !(sawProfit && sawRaid) {
            var trial = state
            var rng = SeededRandom(seed: seed)
            let net = EmpireEngine.runConvoys(state: &trial, rng: &rng)
            guard let convoy = trial.empire.convoys.first else { continue }
            if convoy.lastStatus == "Sailing" {
                sawProfit = true
                #expect(net == 50 * 20 - upkeep && convoy.lastProfit == net)
                #expect(trial.ports[buyPort]?.market[.sugar]?.stock == 150)
                #expect(trial.ports[sellPort]?.market[.sugar]?.stock == maxStock)
            } else if convoy.lastStatus == "Raided" {
                sawRaid = true
                #expect(net == -upkeep)
                #expect(trial.ports[buyPort]?.market[.sugar]?.stock == 200)
            }
        }
        #expect(sawProfit && sawRaid)
        #expect(EmpireEngine.raidChance(for: state.empire.convoys[0], state: state) == 0.08)
    }

    @Test("Lord of the Caribbean triggers at the majority goal; the Compass breaks on 6 majorities")
    func victories() throws {
        var state = freeGame()
        let others = EmpireEngine.charterPortIDs(state).filter { $0 != state.currentPortID }
        for portID in others.prefix(EmpireEngine.lordMajorityGoal(state) - 1) {
            state.empire.charters[portID] = PortCharter(playerShares: 6)
        }
        state.empire.charters[state.currentPortID] = PortCharter(playerShares: 5)
        #expect(!state.isVictory)
        try EmpireEngine.buyShare(state: &state)
        #expect(state.isVictory && state.empire.lordDeclared)

        var rng = SeededRandom(seed: 5)
        var loop = GameEngine.newGame(mode: .freeTrade, difficulty: .compassLoop, captainID: .rowan, seed: 1665)
        let loopPorts = EmpireEngine.charterPortIDs(loop)
        for portID in loopPorts.prefix(5) { loop.empire.charters[portID] = PortCharter(playerShares: 6) }
        loop.totalWeeks = 20
        loop.debt = 100_000_000 // keep net worth under the 3M goal so only the charters count
        _ = VoyageEngine.completeArrival(at: loopPorts[6], state: &loop, rng: &rng)
        #expect(!loop.isVictory)
        loop.empire.charters[loopPorts[5]] = PortCharter(playerShares: 6)
        _ = VoyageEngine.completeArrival(at: loopPorts[6], state: &loop, rng: &rng)
        #expect(loop.isVictory && !loop.empire.lordDeclared)
    }

    @Test("A save without an empire key still decodes")
    func oldSaveDecodes() throws {
        var state = freeGame()
        state.empire.charters[state.currentPortID] = PortCharter(playerShares: 2)
        var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])
        json.removeValue(forKey: "empire")
        let loaded = try JSONDecoder().decode(GameState.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(loaded.empire == EmpireState())
        let roundTrip = try JSONDecoder().decode(GameState.self, from: JSONEncoder().encode(state))
        #expect(roundTrip.empire == state.empire)
    }

    @Test("Story mode never touches empire state")
    func storyUntouched() {
        var state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .rowan, seed: 11)
        state.gold = 50_000_000
        var rng = SeededRandom(seed: 12)
        let free = state.activePortIDs.filter { state.ports[$0]?.isPirateHeld == false }
        for idx in 0..<8 {
            state.combat = nil
            state.story.pendingScene = nil
            _ = VoyageEngine.startVoyage(to: free[(idx + 1) % free.count], state: &state, rng: &rng)
        }
        #expect(state.empire == EmpireState())
        #expect(throws: EmpireError.unavailable) { try EmpireEngine.buyShare(state: &state) }
    }

    @Test("Bank pays 4% a year at base")
    func bankRate() {
        var state = freeGame()
        state.ownedItems = []
        #expect(abs(FinanceEngine.annualBankRate(for: state) - 0.04) < 0.0001)
    }
}

import Foundation
import Testing
@testable import CorsairWindsCore

@Suite("Economy & Finance")
struct EconomyAndFinanceTests {
    @Test("Dynamic supply and demand shifts prices on buy and sell")
    func dynamicSupplyAndDemand() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 42)
        state.gold = 500_000
        let startPrice = try #require(state.currentPort?.market[.sugar]?.price)

        _ = try EconomyEngine.buy(commodity: .sugar, quantity: 40, state: &state)
        let afterBuyPrice = try #require(state.currentPort?.market[.sugar]?.price)
        #expect(afterBuyPrice >= startPrice)

        _ = try EconomyEngine.sell(commodity: .sugar, quantity: 40, state: &state)
        let afterSellPrice = try #require(state.currentPort?.market[.sugar]?.price)
        #expect(afterSellPrice <= afterBuyPrice)
    }

    @Test("Buying then selling at once never makes gold, even with the Compass bonus")
    func sameStopRoundTripLoses() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 42)
        state.gold = 500_000
        state.ownedItems.insert(.solisCompass)
        let start = state.gold
        for _ in 0..<5 {
            _ = try EconomyEngine.buy(commodity: .sugar, quantity: 10, state: &state)
            _ = try EconomyEngine.sell(commodity: .sugar, quantity: 10, state: &state)
        }
        #expect(state.gold < start)
    }

    @Test("A save missing newer top-level fields still loads")
    func oldSaveLoads() throws {
        let state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .rowan, seed: 5)
        var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])
        json.removeValue(forKey: "rumors")
        json.removeValue(forKey: "warehouse")
        let loaded = try JSONDecoder().decode(GameState.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(loaded.rumors.isEmpty)
        #expect(loaded.gold == state.gold)
    }

    @Test("Bank yield and moneylender rates respect captain relics and 2x net worth cap")
    func bankAndMoneylenderRatesWithRelics() throws {
        var clara = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .clara, seed: 7)
        clara.gold = 100_000
        try FinanceEngine.deposit(amount: 60_000, state: &clara)
        #expect(abs(FinanceEngine.annualBankRate(for: clara) - 0.048) < 0.001)
        clara.ownedItems.insert(.merchantsSeal)
        #expect(abs(FinanceEngine.annualBankRate(for: clara) - 0.072) < 0.001)

        var mateo = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .mateo, seed: 8)
        #expect(abs(FinanceEngine.monthlyLoanRate(for: mateo) - 0.05) < 0.001)
        let limit = FinanceEngine.maxAdditionalLoan(for: mateo)
        try FinanceEngine.borrow(amount: limit, state: &mateo)
        #expect(mateo.debt == limit)
        #expect(throws: FinanceError.loanLimitExceeded) {
            try FinanceEngine.borrow(amount: 100, state: &mateo)
        }
    }

    @Test("Monthly upkeep and warehouse storage fee deduct funds cleanly")
    func monthlyUpkeepAndWarehouse() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .amara, seed: 11)
        state.gold = 50_000
        state.debt = 0
        try FinanceEngine.buyWarehouse(state: &state)
        state.ship.cargo[.sugar] = 30
        try FinanceEngine.storeInWarehouse(commodity: .sugar, quantity: 30, state: &state)
        #expect(state.warehouse.quantity(of: .sugar, in: state.currentPortID) == 30)

        let beforeGold = state.gold
        var rng = SeededRandom(seed: 12)
        let notes = FinanceEngine.applyMonthlySettlement(state: &state, rng: &rng)
        #expect(!notes.isEmpty)
        #expect(state.gold < beforeGold)

        try FinanceEngine.retrieveFromWarehouse(commodity: .sugar, quantity: 10, state: &state)
        #expect(state.ship.quantity(of: .sugar) == 10)
    }

    @Test("Customs confiscates contraband at banned ports")
    func customsConfiscation() {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 99)
        state.ports[state.currentPortID]?.market[.wine]?.isContraband = true
        state.ship.cargo[.wine] = 20
        state.gold = 10_000

        var seizedCount = 0
        for trial in 1...80 {
            var copy = state
            var rng = SeededRandom(seed: UInt64(trial * 31))
            if EconomyEngine.runCustomsInspection(state: &copy, rng: &rng) != nil {
                seizedCount += 1
                #expect(copy.ship.quantity(of: .wine) == 0)
            }
        }
        #expect(seizedCount > 5)
    }

    @Test("Net worth counts goods stored in warehouses")
    func netWorthCountsWarehouseGoods() {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 42)
        let before = state.netWorth
        state.warehouse.goodsByPort["havana", default: [:]][.sugar] = 10
        #expect(state.netWorth == before + 10 * ((Commodity.sugar.minPrice + Commodity.sugar.maxPrice) / 2))
    }

    @Test("Market trades straight into and out of an owned warehouse, bypassing the hold")
    func warehouseMarketTrade() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 42)
        state.gold = 500_000
        #expect(throws: (any Error).self) { try EconomyEngine.buy(commodity: .sugar, quantity: 5, state: &state, warehouse: true) }
        state.ports[state.currentPortID]?.buildings.append(.warehouse)
        try FinanceEngine.buyWarehouse(state: &state)
        let hold = state.ship.cargo
        _ = try EconomyEngine.buy(commodity: .sugar, quantity: 5, state: &state, warehouse: true)
        #expect(state.warehouse.quantity(of: .sugar, in: state.currentPortID) == 5)
        #expect(state.ship.cargo == hold)
        _ = try EconomyEngine.sell(commodity: .sugar, quantity: 5, state: &state, warehouse: true)
        #expect(state.warehouse.quantity(of: .sugar, in: state.currentPortID) == 0)
        #expect(throws: (any Error).self) { try EconomyEngine.sell(commodity: .sugar, quantity: 1, state: &state, warehouse: true) }
        state.warehouse.goodsByPort[state.currentPortID, default: [:]][.cotton] = WarehouseState.capacityPerPort - 2
        #expect(throws: FinanceError.warehouseFull) { try EconomyEngine.buy(commodity: .sugar, quantity: 5, state: &state, warehouse: true) }
    }
}

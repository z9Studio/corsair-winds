import Foundation
import Testing
@testable import CorsairWindsCore

@Suite("Shipyard, Voyage & Persistence")
struct ShipyardAndVoyageTests {
    @Test("Each cannon takes 5 cargo slots and ship trade-in upgrades flagship")
    func cannonCargoTradeoffAndShipUpgrade() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 21)
        state.gold = 500_000
        let initialAvailable = state.ship.availableCargoSlots
        try ShipyardEngine.buyCannon(state: &state)
        #expect(state.ship.availableCargoSlots == initialAvailable - PlayerShip.cargoSlotsPerCannon)

        try ShipyardEngine.sellCannon(state: &state)
        #expect(state.ship.availableCargoSlots == initialAvailable)

        state.ports[state.currentPortID]?.shipyardOffer = ShipyardOffer(shipClass: .brigantine, trait: .storageHull, price: 110_000)
        _ = try ShipyardEngine.buyOfferedShip(state: &state)
        #expect(state.ship.shipClass == .brigantine)
        #expect(state.ship.trait == .storageHull)
        #expect(state.ship.totalCargoCapacity == 240)
    }

    @Test("Sea-Mist Totem and Evasive Maneuvers stack multiplicatively below 70% cap")
    func diminishingAvoidanceCap() {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 5)
        #expect(abs(VoyageEngine.evasionProbability(for: state) - 0.0) < 0.001)

        state.ownedItems.insert(.seaMistTotem)
        #expect(abs(VoyageEngine.evasionProbability(for: state) - 0.45) < 0.001)

        state.ship.trait = .evasiveManeuvers
        #expect(abs(VoyageEngine.evasionProbability(for: state) - 0.6425) < 0.001)
    }

    @Test("Sun-Idol Bombs respect max carry limit of 5")
    func specialAmmoCarryCap() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 3)
        state.gold = 500_000
        for _ in 0..<SpecialAmmo.idolBombs.maxCarry {
            try ShipyardEngine.buySpecialAmmo(.idolBombs, state: &state)
        }
        #expect(state.ship.ammoCount(of: .idolBombs) == 5)
        #expect(throws: ShipyardError.ammoLimitReached) {
            try ShipyardEngine.buySpecialAmmo(.idolBombs, state: &state)
        }
    }

    @Test("Save and load roundtrip preserves complete GameState and MetaProfile")
    func saveLoadRoundTrip() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("cw_test_\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tmp) }
        let manager = SaveManager(directoryURL: tmp)

        let state = GameEngine.newGame(mode: .story, difficulty: .ironman, captainID: .bastian, seed: 777)
        try manager.save(state, slotID: SaveManager.ironmanSlotID)
        let loaded = try manager.load(slotID: SaveManager.ironmanSlotID)
        #expect(loaded == state)
        #expect(manager.listSummaries().count == 1)

        manager.saveMetaProfile(PlayerMetaProfile(customCaptainUnlocked: true, completedCaptains: [.bastian]))
        #expect(manager.loadMetaProfile().customCaptainUnlocked == true)
    }
}

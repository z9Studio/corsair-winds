import Foundation
import Testing
@testable import CorsairWindsCore

@Suite("Shattered Compass Loop")
struct CompassLoopTests {
    private func loopGame(seed: UInt64 = 1665) -> GameState {
        GameEngine.newGame(mode: .freeTrade, difficulty: .compassLoop, captainID: .rowan, seed: seed)
    }

    @Test("Chronicle is seed-determined: 3 spaced silver fleets, no overlapping market events per port")
    func scheduleIsDeterministic() {
        let state = loopGame()
        let first = ChronicleEngine.schedule(for: state)
        #expect(first == ChronicleEngine.schedule(for: state))
        #expect(first != ChronicleEngine.schedule(for: loopGame(seed: 1666)))

        let fleets = first.filter { !$0.isMarket }.map(\.week).sorted()
        #expect(fleets.count == 3)
        #expect(zip(fleets, fleets.dropFirst()).allSatisfy { $1 - $0 >= 12 })
        #expect(fleets.allSatisfy { (10...90).contains($0) })

        let pirates = Set(state.ports.values.filter(\.isPirateHeld).map(\.id))
        #expect(first.allSatisfy { !pirates.contains($0.portID) && $0.week < ChronicleEngine.loopWeeks })
        for (_, events) in Dictionary(grouping: first.filter(\.isMarket), by: \.portID) {
            let sorted = events.sorted { $0.week < $1.week }
            #expect(zip(sorted, sorted.dropFirst()).allSatisfy { $0.week + $0.duration < $1.week })
            #expect(sorted.allSatisfy { (2...4).contains($0.duration) })
        }
    }

    @Test("Market events follow the chronicle whatever the player does")
    func marketsFollowChronicle() {
        let schedule = ChronicleEngine.schedule(for: loopGame())
        for rngSeed: UInt64 in [1, 99] {
            var state = loopGame()
            var rng = SeededRandom(seed: rngSeed)
            if rngSeed == 99 { state.gold = 999_999 }
            for _ in 0..<30 {
                state.totalWeeks += 1
                EconomyEngine.tickWeeklyMarkets(state: &state, rng: &rng)
                for portID in state.activePortIDs {
                    let expected = schedule.first { $0.isMarket && $0.portID == portID && $0.isActive(atWeek: state.totalWeeks) }
                    let kind: RegionalEventKind
                    if case .market(let k)? = expected?.kind { kind = k } else { kind = .none }
                    #expect(state.ports[portID]?.activeEvent == kind)
                }
            }
        }
    }

    @Test("Sailing on after breaking the loop rolls regional events again past the doom week")
    func brokenLoopRollsEvents() {
        var state = loopGame()
        state.compass = nil
        state.totalWeeks = ChronicleEngine.loopWeeks
        var rng = SeededRandom(seed: 7)
        var sawEvent = false
        for _ in 0..<60 {
            state.totalWeeks += 1
            EconomyEngine.tickWeeklyMarkets(state: &state, rng: &rng)
            sawEvent = sawEvent || state.ports.values.contains { $0.activeEvent != .none }
        }
        #expect(sawEvent)
    }

    @Test("Docking amid an event remembers it; a round of drinks reveals a future silver fleet")
    func memoryIsEarned() throws {
        var state = loopGame()
        var rng = SeededRandom(seed: 7)
        let event = try #require(ChronicleEngine.schedule(for: state).first { $0.isMarket && $0.week > 0 })
        state.totalWeeks = event.week
        ChronicleEngine.applyMarketEvents(state: &state)
        _ = VoyageEngine.completeArrival(at: event.portID, state: &state, rng: &rng)
        #expect(state.compass?.knownEventIDs.contains(event.id) == true)

        var tavern = loopGame()
        tavern.gold = 10_000
        let rumor = try #require(GameEngine.buyRoundOfDrinks(state: &tavern, rng: &rng))
        let known = try #require(tavern.compass?.knownEventIDs)
        #expect(known.count == 1)
        let revealed = try #require(ChronicleEngine.schedule(for: tavern).first { known.contains($0.id) })
        #expect(!revealed.isMarket && revealed.week > tavern.totalWeeks)
        #expect(rumor.text.contains("Spanish silver fleet"))
    }

    @Test("Death and doom rewind to 1665 keeping memory, resetting gold, ship and looted fleets")
    func rewindKeepsMemory() {
        let fresh = loopGame()
        var dead = fresh
        dead.gold = 123_456
        dead.ship.cannons = 6
        dead.totalWeeks = 40
        dead.compass?.knownEventIDs = ["a", "b"]
        dead.compass?.lootedFleetIDs = ["fleet"]
        dead.isGameOver = true
        let next = CompassEngine.rewind(state: dead, died: true)
        #expect(next.compass?.loop == 2 && next.compass?.deaths == 1)
        #expect(next.compass?.knownEventIDs == ["a", "b"])
        #expect(next.compass?.lootedFleetIDs.isEmpty == true)
        #expect(next.compass?.bestNetWorth == dead.netWorth)
        #expect(next.gold == fresh.gold && next.ship == fresh.ship && next.totalWeeks == 0 && !next.isGameOver)

        var doomed = fresh
        var rng = SeededRandom(seed: 3)
        doomed.totalWeeks = ChronicleEngine.loopWeeks
        _ = VoyageEngine.completeArrival(at: "havana", state: &doomed, rng: &rng)
        #expect(doomed.isGameOver && doomed.gameOverReason == CompassEngine.doomReason)
        let after = CompassEngine.rewind(state: doomed, died: false)
        #expect(after.compass?.loop == 2 && after.compass?.deaths == 0)
    }

    @Test("Docking in a silver fleet window starts the battle once; victory hauls gems")
    func silverFleetBattle() throws {
        var state = loopGame()
        var rng = SeededRandom(seed: 11)
        let fleet = try #require(ChronicleEngine.schedule(for: state).first { !$0.isMarket })
        let origin = try #require(state.activePortIDs.first {
            $0 != fleet.portID && state.ports[$0]?.isPirateHeld == false && PortCatalog.distance(from: $0, to: fleet.portID) <= 0.55
        })
        state.currentPortID = origin
        state.totalWeeks = fleet.week - 1
        _ = VoyageEngine.startVoyage(to: fleet.portID, state: &state, rng: &rng)
        var combat = try #require(state.combat)
        #expect(combat.title == "Spanish Silver Fleet" && combat.enemies.count == 3)
        #expect(combat.enemies[0].maxHull == 260 + state.ship.shipClass.tierIndex * 30)

        for idx in combat.enemies.indices { combat.enemies[idx].currentHull = 0 }
        combat.isResolved = true
        combat.playerWon = true
        state.combat = combat
        _ = CombatEngine.finalizeResolvedCombat(state: &state, rng: &rng)
        #expect((10...20).contains(state.ship.quantity(of: .gems)))
        #expect(state.currentPortID == fleet.portID)

        state.currentPortID = origin
        state.totalWeeks = fleet.week - 1
        _ = VoyageEngine.startVoyage(to: fleet.portID, state: &state, rng: &rng)
        #expect(state.combat?.title != "Spanish Silver Fleet")
    }

    @Test("Reaching the 3M net worth goal before the doom week breaks the loop")
    func wealthBreaksLoop() {
        var rng = SeededRandom(seed: 5)
        var state = loopGame()
        state.gold = CompassEngine.victoryNetWorth + state.debt
        state.totalWeeks = 20
        _ = VoyageEngine.completeArrival(at: "havana", state: &state, rng: &rng)
        #expect(state.isVictory && !state.isGameOver)

        var standard = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 1665)
        standard.gold = CompassEngine.victoryNetWorth + standard.debt
        _ = VoyageEngine.completeArrival(at: "havana", state: &standard, rng: &rng)
        #expect(!standard.isVictory && standard.compass == nil)
    }

    @Test("Saves without a compass key still decode; loop saves round-trip")
    func tolerantDecoding() throws {
        let old = GameEngine.newGame(mode: .freeTrade, difficulty: .ironman, captainID: .rowan, seed: 9)
        var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
        json.removeValue(forKey: "compass")
        let decoded = try JSONDecoder().decode(GameState.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.compass == nil && decoded.difficulty == .ironman)

        var loop = loopGame()
        loop.compass?.knownEventIDs = ["x"]
        let roundTrip = try JSONDecoder().decode(GameState.self, from: JSONEncoder().encode(loop))
        #expect(roundTrip.compass == loop.compass)
    }
}

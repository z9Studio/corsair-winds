import Testing
@testable import CorsairWindsCore

@Suite("Combat & Story Quests")
struct CombatAndQuestTests {
    @Test("Fort assault respects Sun-Idol Bomb cooldown and unlocks Gems on liberation")
    func fortAssaultAndLiberation() throws {
        var state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .mateo, seed: 101)
        state.ship = PlayerShip(name: "Test Galleon", shipClass: .galleon, trait: .heavyCannon, cannons: 18, ownedItems: state.ownedItems)
        state.ship.specialAmmo[.idolBombs] = 3
        state.ship.specialAmmo[.chainShot] = 2

        let piratePort = try #require(state.activePortIDs.first(where: { state.ports[$0]?.isPirateHeld == true }))
        var rng = SeededRandom(seed: 102)
        let outcome = VoyageEngine.startVoyage(to: piratePort, state: &state, rng: &rng)
        #expect(outcome?.triggeredCombat == true)
        #expect(state.combat?.isFortAssault == true)

        let firstBomb = CombatEngine.fireSpecialAmmo(.idolBombs, state: &state, rng: &rng)
        #expect(!firstBomb.isEmpty)
        let blockedSpam = CombatEngine.fireSpecialAmmo(.idolBombs, state: &state, rng: &rng)
        #expect(blockedSpam.isEmpty)

        for _ in 0..<320 where state.combat?.isResolved == false {
            if state.combat?.selectedEnemyID == nil, let nextTarget = state.combat?.aliveEnemies.first?.id {
                CombatEngine.selectEnemy(nextTarget, state: &state)
            }
            _ = CombatEngine.tick(dt: 0.2, state: &state, rng: &rng)
        }
        #expect(state.combat?.playerWon == true)
        _ = CombatEngine.finalizeResolvedCombat(state: &state, rng: &rng)
        #expect(state.ports[piratePort]?.isPirateHeld == false)
        #expect(state.unlockedCommodities.contains(.gems))
        #expect(state.currentPortID == piratePort)
    }

    @Test("Fleeing takes time under enemy fire and exits combat safely")
    func fleeTakesTime() {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .rowan, seed: 55)
        state.ship = PlayerShip(name: "Tank", shipClass: .barque, trait: .reinforcedOak, cannons: 2, ownedItems: state.ownedItems)
        var rng = SeededRandom(seed: 56)
        state.combat = CombatEngine.generatePirateAmbush(state: state, rng: &rng)

        CombatEngine.initiateFlee(state: &state)
        _ = CombatEngine.tick(dt: 0.25, state: &state, rng: &rng)
        #expect(state.combat?.isResolved == false)

        for _ in 0..<40 where state.combat?.isResolved == false {
            _ = CombatEngine.tick(dt: 0.2, state: &state, rng: &rng)
        }
        #expect(state.combat?.playerEscaped == true)
        _ = CombatEngine.finalizeResolvedCombat(state: &state, rng: &rng)
        #expect(state.combat == nil)
        #expect(!state.isGameOver)
    }

    @Test("Cannons hold fire until player designates a target, then stagger-fire per gun")
    func manualTargetLockAndPerCannonReload() throws {
        var state = GameEngine.newGame(mode: .freeTrade, difficulty: .standard, captainID: .clara, seed: 707)
        state.ship = PlayerShip(name: "Corsair Hunter", shipClass: .brigantine, trait: .speedCannon, cannons: 6, ownedItems: state.ownedItems)
        var rng = SeededRandom(seed: 708)
        state.combat = CombatEngine.generatePirateAmbush(state: state, rng: &rng)

        #expect(state.combat?.selectedEnemyID == nil)
        #expect(state.combat?.cannonReloadTimers.count == 6)

        var firedWithoutTarget = false
        for _ in 0..<15 {
            let evts = CombatEngine.tick(dt: 0.2, state: &state, rng: &rng)
            if evts.contains(where: { $0.kind == .playerVolley || $0.kind == .playerMiss }) {
                firedWithoutTarget = true
            }
        }
        #expect(!firedWithoutTarget)

        let targetID = try #require(state.combat?.enemies.first?.id)
        CombatEngine.selectEnemy(targetID, state: &state)
        let evts = CombatEngine.tick(dt: 0.2, state: &state, rng: &rng)
        #expect(evts.contains(where: { ($0.kind == .playerVolley || $0.kind == .playerMiss) && $0.targetID == targetID }))
        #expect((state.combat?.cannonCooldownFraction(at: 0, reloadSeconds: state.ship.reloadSeconds) ?? 0) > 0.5)
    }

    @Test("SeaRoutePlanner computes curved non-linear routes across Caribbean passages")
    func curvedSeaLaneRouting() {
        let havanaToPortRoyale = SeaRoutePlanner.curvedRoute(from: "havana", to: "port_royale")
        #expect(havanaToPortRoyale.count >= 12)
        let straightDist = PortCatalog.distance(from: "havana", to: "port_royale")
        let seaDist = SeaRoutePlanner.totalNormalizedLength(of: havanaToPortRoyale)
        #expect(seaDist > straightDist * 1.15)

        let meridaToBelize = SeaRoutePlanner.curvedRoute(from: "merida", to: "belize")
        let meridaStraight = PortCatalog.distance(from: "merida", to: "belize")
        #expect(SeaRoutePlanner.totalNormalizedLength(of: meridaToBelize) > meridaStraight * 1.35)
    }

    @Test("Chain Shot slows targeted enemy reload timer and all captains provide rich Story prologues")
    func chainShotSlowsRiggingAndCaptainProloguesPresent() throws {
        var state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .clara, seed: 808)
        state.ship.specialAmmo[.chainShot] = 1
        var rng = SeededRandom(seed: 809)
        var combat = CombatEngine.generatePirateAmbush(state: state, rng: &rng)
        combat.enemies[0].currentHull = 200
        let initialTimer = combat.enemies[0].reloadTimer
        combat.selectedEnemyID = combat.enemies[0].id
        state.combat = combat

        let events = CombatEngine.fireSpecialAmmo(.chainShot, state: &state, rng: &rng)
        #expect(events.contains(where: { $0.kind == .chainShotStrike }))
        let updatedCombat = try #require(state.combat)
        #expect(updatedCombat.enemies[0].reloadTimer >= initialTimer + 2.15)

        for profile in CaptainProfile.catalog {
            #expect(profile.prologueNarrative(mode: .story, displayName: profile.name).count > 120)
            #expect(profile.prologueNarrative(mode: .freeTrade, displayName: profile.name).count > 100)
        }
    }
}

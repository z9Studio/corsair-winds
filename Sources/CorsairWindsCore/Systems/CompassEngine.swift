import Foundation

/// The Shattered Compass loop: memory, silver fleets, doom, rewind and the way out.
public enum CompassEngine {
    public static let victoryNetWorth = 3_000_000
    public static let victoryMajorities = 6
    public static let doomReason = "Port Royale falls. The Syndicate's powder vaults beneath the harbor tear the town apart."
    public static let galleonID = "silver_galleon"

    public static func weeksUntilDoom(_ state: GameState) -> Int { max(0, ChronicleEngine.loopWeeks - state.totalWeeks) }

    /// Remembers every chronicle event happening at the port the captain just reached.
    static func recordArrival(at portID: String, state: inout GameState) {
        guard state.compass != nil else { return }
        let seen = ChronicleEngine.schedule(for: state).filter { $0.portID == portID && $0.isActive(atWeek: state.totalWeeks) }
        state.compass?.knownEventIDs.formUnion(seen.map(\.id))
    }

    /// Tavern talk: learn one unknown future event, silver fleets first. Returns the rumor text.
    static func revealFutureEvent(state: inout GameState) -> (portID: String, text: String)? {
        guard let compass = state.compass else { return nil }
        let unknown = ChronicleEngine.schedule(for: state).filter { $0.week > state.totalWeeks && !compass.knownEventIDs.contains($0.id) }
        guard let event = unknown.first(where: { !$0.isMarket }) ?? unknown.first else { return nil }
        state.compass?.knownEventIDs.insert(event.id)
        let portName = PortCatalog.definition(for: event.portID).name
        let when = GameState.formatDate(week: event.week)
        let what: String
        switch event.kind {
        case .silverFleet: what = "a Spanish silver fleet will anchor at \(portName)"
        case .market(let kind): what = "a \(kind.displayName) will grip \(portName)"
        }
        return (event.portID, "An old salt swears \(what) around \(when).")
    }

    /// An unlooted silver fleet in the destination harbor this week, if any.
    static func silverFleet(at portID: String, state: GameState) -> ChronicleEvent? {
        guard let compass = state.compass else { return nil }
        return ChronicleEngine.schedule(for: state).first {
            !$0.isMarket && $0.portID == portID && $0.isActive(atWeek: state.totalWeeks) && !compass.lootedFleetIDs.contains($0.id)
        }
    }

    /// Ends the loop on arrival: the wealth or charter goal breaks it, the doom week shatters it.
    static func checkLoopEnd(state: inout GameState) {
        guard state.compass != nil, !state.isGameOver, !state.isVictory else { return }
        if state.totalWeeks < ChronicleEngine.loopWeeks
            && (state.netWorth >= victoryNetWorth || EmpireEngine.majorityPortIDs(state).count >= victoryMajorities) {
            state.isVictory = true
        } else if state.totalWeeks >= ChronicleEngine.loopWeeks {
            state.isGameOver = true
            state.gameOverReason = doomReason
        }
    }

    /// Same seed, same world; only the captain's memory crosses over.
    public static func rewind(state: GameState, died: Bool) -> GameState {
        var memory = state.compass ?? CompassState()
        memory.loop += 1
        if died { memory.deaths += 1 }
        memory.bestNetWorth = max(memory.bestNetWorth, state.netWorth)
        memory.lootedFleetIDs = []
        var next = GameEngine.newGame(
            mode: state.mode,
            difficulty: state.difficulty,
            captainID: state.captainID,
            customCaptainName: state.captainDisplayName,
            seed: state.seed
        )
        next.compass = memory
        next.eventLog.insert(GameLogEntry(
            week: 0,
            title: "The Compass Shatters",
            message: "Loop \(memory.loop) begins. You remember \(memory.knownEventIDs.count) visions of what is to come.",
            category: .voyage
        ), at: 0)
        return next
    }

    static func claimSilverFleetGems(from combat: CombatState, state: inout GameState, rng: inout SeededRandom) {
        guard combat.playerWon, combat.enemies.contains(where: { $0.id == galleonID }) else { return }
        let gems = min(state.ship.availableCargoSlots, rng.nextInt(in: 10...20))
        guard gems > 0 else { return }
        state.ship.cargo[.gems, default: 0] += gems
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Silver Fleet Plundered", message: "Hauled \(gems) crates of gems from the galleon's strongroom.", category: .combat), at: 0)
    }
}

extension CombatEngine {
    public static func generateSilverFleetBattle(for fleet: ChronicleEvent, state: GameState) -> CombatState {
        let tier = state.ship.shipClass.tierIndex
        var enemies = [EnemyVessel(
            id: CompassEngine.galleonID, name: "Nuestra Senora de la Plata", kind: .pirateGalleon,
            maxHull: 260 + tier * 30, guns: 16 + tier * 2, reloadSeconds: 2.9, bounty: 45_000 + tier * 15_000, slotIndex: 0
        )]
        for idx in 0..<2 {
            enemies.append(EnemyVessel(
                id: "silver_escort_\(idx)", name: idx == 0 ? "San Felipe" : "Santa Lucia", kind: .pirateBrig,
                maxHull: 75 + tier * 15, guns: 8 + tier, reloadSeconds: 3.2, bounty: 6_500 + tier * 2_000, slotIndex: idx + 1
            ))
        }
        return CombatState(title: "Spanish Silver Fleet", isFortAssault: false, targetPortID: fleet.portID, enemies: enemies, playerReloadSeconds: state.ship.reloadSeconds, playerCannonCount: state.ship.cannons)
    }
}

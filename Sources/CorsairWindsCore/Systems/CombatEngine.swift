import Foundation

public enum CombatEngine {
    public static func generatePirateAmbush(state: GameState, rng: inout SeededRandom) -> CombatState {
        let tier = state.ship.shipClass.tierIndex
        let count = min(4, max(1, 1 + rng.nextInt(in: 0...min(2, tier + 1))))
        let names = ["Red Cutlass", "Sea Jackal", "Black Iguana", "Bloody Reef", "Corsair Ghost", "Iron Fang"]
        var enemies: [EnemyVessel] = []
        for idx in 0..<count {
            let kind: EnemyVesselKind
            let hull: Int
            let guns: Int
            let reload: Double
            let bounty: Int
            if tier >= 4 && idx == 0 {
                kind = .pirateGalleon; hull = 160 + tier * 20; guns = 14 + tier * 2; reload = 2.9; bounty = 18_000 + tier * 4_000
            } else if tier >= 2 && idx == 0 {
                kind = .pirateBrig; hull = 75 + tier * 15; guns = 8 + tier; reload = 3.2; bounty = 6_500 + tier * 2_000
            } else {
                kind = .pirateSloop; hull = 24 + tier * 8; guns = max(3, 3 + tier); reload = 3.5; bounty = 2_200 + tier * 900
            }
            let name = names[(idx + rng.nextInt(in: 0...(names.count - 1))) % names.count]
            enemies.append(EnemyVessel(id: "enemy_\(idx)_\(rng.next() % 9999)", name: name, kind: kind, maxHull: hull, guns: guns, reloadSeconds: reload, bounty: bounty, slotIndex: idx))
        }
        return CombatState(title: "Pirate Ambush!", isFortAssault: false, targetPortID: state.pendingDestinationPortID, enemies: enemies, playerReloadSeconds: state.ship.reloadSeconds, playerCannonCount: state.ship.cannons)
    }

    public static func generateFortAssault(for portID: String, state: GameState, rng: inout SeededRandom) -> CombatState {
        let portName = PortCatalog.definition(for: portID).name
        let strength = state.ports[portID]?.fortStrength ?? 1
        let enemies: [EnemyVessel] = [
            EnemyVessel(id: "fort_bastion", name: "\(portName) Bastion", kind: .fortBastion, maxHull: 220 + strength * 90, guns: 14 + strength * 4, reloadSeconds: 2.8, bounty: 32_000 * strength, slotIndex: 0),
            EnemyVessel(id: "fort_tower_n", name: "North Battery", kind: .fortTower, maxHull: 110 + strength * 40, guns: 8 + strength * 2, reloadSeconds: 3.1, bounty: 12_000 * strength, slotIndex: 1),
            EnemyVessel(id: "fort_guard", name: "Corsair Guardship", kind: .pirateBrig, maxHull: 95 + strength * 35, guns: 9 + strength * 2, reloadSeconds: 3.0, bounty: 14_000 * strength, slotIndex: 2)
        ]
        return CombatState(title: "Assault on \(portName)", isFortAssault: true, targetPortID: portID, enemies: enemies, playerReloadSeconds: state.ship.reloadSeconds, playerCannonCount: state.ship.cannons)
    }

    public static func generateNemesisBattle(for quest: Quest, spec: NemesisEncounterSpec, destinationPortID: String, state: GameState, rng: inout SeededRandom) -> CombatState {
        var enemies: [EnemyVessel] = [
            EnemyVessel(id: "nemesis_boss", name: spec.flagshipName, kind: spec.flagshipKind, maxHull: spec.flagshipHull, guns: spec.flagshipGuns, reloadSeconds: spec.reloadSeconds, bounty: spec.bounty, slotIndex: 0)
        ]
        for idx in 0..<max(0, spec.escortCount) {
            enemies.append(EnemyVessel(id: "nemesis_escort_\(idx)", name: idx == 0 ? "Obsidian Escort" : "Syndicate Cutter", kind: idx == 0 ? .pirateBrig : .pirateSloop, maxHull: 85 + idx * 15, guns: 8 + idx, reloadSeconds: 3.2, bounty: 11_000, slotIndex: idx + 1))
        }
        return CombatState(title: "\(spec.commanderName) — \(spec.flagshipName)", isFortAssault: false, targetPortID: destinationPortID, linkedQuestID: quest.id, enemies: enemies, playerReloadSeconds: state.ship.reloadSeconds, playerCannonCount: state.ship.cannons)
    }

    public static func selectEnemy(_ enemyID: String, state: inout GameState) {
        guard var combat = state.combat,
              combat.enemies.contains(where: { $0.id == enemyID && $0.isAlive }) else { return }
        combat.selectedEnemyID = enemyID
        state.combat = combat
    }

    public static func initiateFlee(state: inout GameState) {
        guard var combat = state.combat, !combat.isResolved else { return }
        combat.isFleeing = true
        state.combat = combat
    }

    public static func fireSpecialAmmo(_ ammo: SpecialAmmo, state: inout GameState, rng: inout SeededRandom) -> [CombatVisualEvent] {
        guard var combat = state.combat, !combat.isResolved, !combat.isFleeing else { return [] }
        let count = state.ship.ammoCount(of: ammo)
        guard count > 0, (combat.ammoCooldowns[ammo] ?? 0) <= 0 else { return [] }
        if ammo == .chainShot && selectedTargetIndex(in: combat) == nil { return [] }

        state.ship.specialAmmo[ammo] = count - 1
        combat.ammoCooldowns[ammo] = ammo.cooldownSeconds
        var events: [CombatVisualEvent] = []
        switch ammo {
        case .firePots, .idolBombs:
            let range = ammo == .firePots ? 22...36 : 95...135
            let kind: CombatVisualEventKind = ammo == .firePots ? .firePotBarrage : .idolBombBlast
            for idx in combat.enemies.indices where combat.enemies[idx].isAlive {
                let dmg = rng.nextInt(in: range)
                combat.enemies[idx].currentHull = max(0, combat.enemies[idx].currentHull - dmg)
                events.append(CombatVisualEvent(kind: kind, targetID: combat.enemies[idx].id, damage: dmg))
                if !combat.enemies[idx].isAlive { events.append(CombatVisualEvent(kind: .enemySunk, targetID: combat.enemies[idx].id)) }
            }
        case .chainShot:
            if let idx = selectedTargetIndex(in: combat) {
                let dmg = rng.nextInt(in: 75...110)
                combat.enemies[idx].currentHull = max(0, combat.enemies[idx].currentHull - dmg)
                combat.enemies[idx].reloadTimer += 2.2
                events.append(CombatVisualEvent(kind: .chainShotStrike, targetID: combat.enemies[idx].id, damage: dmg))
                if !combat.enemies[idx].isAlive { events.append(CombatVisualEvent(kind: .enemySunk, targetID: combat.enemies[idx].id)) }
            }
        }
        retargetAndCheckResolution(combat: &combat, state: &state, rng: &rng)
        state.combat = combat
        return events
    }

    public static func tick(
        dt: Double,
        state: inout GameState,
        rng: inout SeededRandom
    ) -> [CombatVisualEvent] {
        guard var combat = state.combat, !combat.isResolved else { return [] }
        let step = min(max(dt, 0.0), 0.25)
        combat.elapsedSeconds += step

        if combat.cannonReloadTimers.count != state.ship.cannons {
            combat.cannonReloadTimers = Array(repeating: 0, count: max(0, state.ship.cannons))
        }

        for ammo in SpecialAmmo.allCases {
            if let cd = combat.ammoCooldowns[ammo], cd > 0 {
                combat.ammoCooldowns[ammo] = max(0, cd - step)
            }
        }

        var events: [CombatVisualEvent] = []
        if combat.isFleeing {
            combat.fleeProgress = min(1.0, combat.fleeProgress + step / 5.2)
            if combat.fleeProgress >= 1.0 {
                combat.isResolved = true
                combat.playerEscaped = true
                events.append(CombatVisualEvent(kind: .fleeCompleted))
                state.combat = combat
                return events
            }
        } else if !combat.cannonReloadTimers.isEmpty {
            // Always recharge every individual cannon down to 0 (ready)
            for i in combat.cannonReloadTimers.indices {
                if combat.cannonReloadTimers[i] > 0 {
                    combat.cannonReloadTimers[i] = max(0, combat.cannonReloadTimers[i] - step)
                }
            }
            combat.volleyStaggerTimer -= step

            // Hold fire until the player explicitly selects an enemy ship!
            if selectedTargetIndex(in: combat) != nil {
                let hitChance = state.ownedItems.contains(.masterSpyglass) ? 0.90 : 0.78
                let stagger = max(0.03, min(0.08, state.ship.reloadSeconds / Double(max(6, state.ship.cannons * 3))))
                while combat.volleyStaggerTimer <= 0,
                      let idx = selectedTargetIndex(in: combat),
                      let readyGun = combat.cannonReloadTimers.firstIndex(where: { $0 <= 0 }) {
                    combat.cannonReloadTimers[readyGun] = state.ship.reloadSeconds
                    combat.volleyStaggerTimer += stagger
                    if rng.chance(hitChance) {
                        let dmg = max(2, Int((1.95 + rng.nextDouble() * 0.95).rounded()))
                        combat.enemies[idx].currentHull = max(0, combat.enemies[idx].currentHull - dmg)
                        events.append(CombatVisualEvent(kind: .playerVolley, targetID: combat.enemies[idx].id, damage: dmg, cannonIndex: readyGun))
                        if !combat.enemies[idx].isAlive {
                            events.append(CombatVisualEvent(kind: .enemySunk, targetID: combat.enemies[idx].id))
                            break
                        }
                    } else {
                        events.append(CombatVisualEvent(kind: .playerMiss, targetID: combat.enemies[idx].id, cannonIndex: readyGun))
                    }
                }
            }
            combat.volleyStaggerTimer = max(0, combat.volleyStaggerTimer)
            combat.playerReloadTimer = combat.cannonReloadTimers.min() ?? 0
        }

        let enemyRateFactor = state.ownedItems.contains(.moreausSkull) ? 0.90 : 1.0
        for idx in combat.enemies.indices where combat.enemies[idx].isAlive {
            combat.enemies[idx].reloadTimer -= step * enemyRateFactor
            if combat.enemies[idx].reloadTimer <= 0 {
                combat.enemies[idx].reloadTimer = combat.enemies[idx].reloadSeconds
                let hitChance = combat.isFleeing ? 0.62 : 0.72
                if rng.chance(hitChance) {
                    let dmg = max(2, Int((Double(combat.enemies[idx].guns) * (0.95 + rng.nextDouble() * 0.55)).rounded()))
                    state.ship.currentHull = max(0, state.ship.currentHull - dmg)
                    events.append(CombatVisualEvent(kind: .enemyVolley, sourceID: combat.enemies[idx].id, damage: dmg))
                    events.append(CombatVisualEvent(kind: .playerHit, sourceID: combat.enemies[idx].id, damage: dmg))
                }
            }
        }

        retargetAndCheckResolution(combat: &combat, state: &state, rng: &rng)
        state.combat = combat
        return events
    }

    public static func finalizeResolvedCombat(state: inout GameState, rng: inout SeededRandom) -> String {
        guard let combat = state.combat, combat.isResolved else { return "" }
        state.combat = nil
        if combat.playerSunk {
            state.isGameOver = true
            state.gameOverReason = "Your flagship \(state.ship.name) was sent to Davy Jones' locker."
            return state.gameOverReason ?? "Defeat."
        }
        if combat.playerEscaped {
            state.pendingDestinationPortID = nil
            state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Narrow Escape", message: "You limped back toward safe harbor under enemy fire.", category: .combat), at: 0)
            return "You escaped the battle under fire and returned to port."
        }
        let skullBonus = state.ownedItems.contains(.moreausSkull) ? 1.25 : 1.0
        let bountyMultiplier = skullBonus * StoryEngine.combatBountyMultiplier(for: state)
        let reward = Int((Double(combat.totalBounty) * bountyMultiplier).rounded())
        state.gold += reward
        state.reputation += combat.isFortAssault ? 25 : (combat.linkedQuestID != nil ? 18 : 6)
        for (good, qty) in combat.lootCargo {
            let take = min(qty, state.ship.availableCargoSlots)
            if take > 0 { state.ship.cargo[good, default: 0] += take }
        }
        CompassEngine.claimSilverFleetGems(from: combat, state: &state, rng: &rng)
        EmpireEngine.claimPrivateerBounty(from: combat, state: &state)
        var message = "Victory! Claimed \(reward)g in bounties."
        if combat.isFortAssault, let portID = combat.targetPortID {
            state.ports[portID]?.isPirateHeld = false
            state.ports[portID]?.fortStrength = 0
            state.liberatedPortIDs.insert(portID)
            state.unlockedCommodities.insert(.gems)
            let portName = PortCatalog.definition(for: portID).name
            message = "\(portName) liberated! Claimed \(reward)g and unlocked Caribbean Gem markets."
            QuestEngine.recordPortLiberated(portID: portID, state: &state)
        } else if let qid = combat.linkedQuestID {
            QuestEngine.recordNemesisVictory(questID: qid, state: &state)
            QuestEngine.recordPirateVictory(state: &state)
        } else {
            QuestEngine.recordPirateVictory(state: &state)
        }
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Naval Victory", message: message, category: .combat), at: 0)
        if let dest = state.pendingDestinationPortID {
            _ = VoyageEngine.completeArrival(at: dest, fromCombat: true, state: &state, rng: &rng)
        }
        QuestEngine.autoCompleteCombatStoryChapterIfReady(state: &state, rng: &rng)
        return message
    }

    private static func selectedTargetIndex(in combat: CombatState) -> Int? {
        guard let selected = combat.selectedEnemyID else { return nil }
        return combat.enemies.firstIndex(where: { $0.id == selected && $0.isAlive })
    }

    private static func retargetAndCheckResolution(combat: inout CombatState, state: inout GameState, rng: inout SeededRandom) {
        if state.ship.currentHull <= 0 {
            combat.isResolved = true; combat.playerSunk = true; return
        }
        if combat.aliveEnemies.isEmpty {
            combat.isResolved = true; combat.playerWon = true
            let lootPool = Commodity.allCases.filter(state.unlockedCommodities.contains)
            if !lootPool.isEmpty && state.ship.availableCargoSlots > 0 {
                let good = lootPool[rng.nextInt(in: 0...(lootPool.count - 1))]
                combat.lootCargo[good] = min(state.ship.availableCargoSlots, rng.nextInt(in: 4...14))
            }
            return
        }
        // Clear target once sunk so the player designates the next enemy ship manually
        if let selected = combat.selectedEnemyID,
           !combat.enemies.contains(where: { $0.id == selected && $0.isAlive }) {
            combat.selectedEnemyID = nil
        }
    }
}

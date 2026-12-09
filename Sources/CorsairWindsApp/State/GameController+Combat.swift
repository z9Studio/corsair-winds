import Foundation
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
public extension GameController {
    func tickCombat(dt: Double) {
        guard var current = state, current.combat != nil else { return }
        let events = CombatEngine.tick(dt: dt, state: &current, rng: &rng)
        if !events.isEmpty {
            onCombatVisualEvents?(events)
            playCombatSound(for: events)
        }
        state = current
    }

    func selectCombatEnemy(_ enemyID: String) {
        guard var current = state else { return }
        let changed = current.combat?.selectedEnemyID != enemyID
        CombatEngine.selectEnemy(enemyID, state: &current)
        state = current
        if changed { SoundEngine.shared.play(.coinTrade) }
    }

    func fireSpecialAmmo(_ ammo: SpecialAmmo) {
        guard var current = state else { return }
        let events = CombatEngine.fireSpecialAmmo(ammo, state: &current, rng: &rng)
        if !events.isEmpty {
            onCombatVisualEvents?(events)
            SoundEngine.shared.play(.cannonFire)
            let impactDelay = ammo == .idolBombs ? 0.80 : (ammo == .firePots ? 0.62 : 0.52)
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(impactDelay * 1_000_000_000))
                SoundEngine.shared.play(ammo == .idolBombs ? .idolExplosion : .cannonImpact)
            }
        }
        state = current
    }

    func fleeCombat() {
        guard var current = state else { return }
        CombatEngine.initiateFlee(state: &current)
        state = current
    }

    func dismissResolvedCombat() {
        guard var current = state else { return }
        let summary = CombatEngine.finalizeResolvedCombat(state: &current, rng: &rng)
        state = current
        workspaceMode = .portHarbor
        activeBuildingModal = nil
        if !current.isGameOver {
            SoundEngine.shared.play(.shipBell)
        }
        if !(current.currentPort?.hasBuilding(selectedBuilding) ?? false) {
            selectedBuilding = current.currentPort?.buildings.first ?? .marketplace
        }
        syncMusicTrack()
        if current.isVictory { recordVictoryMeta(for: current) }
        if current.difficulty == .ironman { persistCurrentState() }
        if !summary.isEmpty {
            showToast(title: current.isGameOver ? "Defeat" : "Battle Report", message: summary, isWarning: current.isGameOver)
        }
    }

    func playCombatSound(for events: [CombatVisualEvent]) {
        if events.contains(where: { $0.kind == .playerVolley || $0.kind == .enemyVolley || $0.kind == .playerMiss }) {
            SoundEngine.shared.play(.cannonFire)
        }
        let hasSink = events.contains(where: { $0.kind == .enemySunk })
        let hasHit = events.contains(where: { $0.kind == .playerVolley || $0.kind == .enemyVolley })
        let hasMiss = events.contains(where: { $0.kind == .playerMiss })
        if hasSink || hasHit || hasMiss {
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 400_000_000)
                if hasSink {
                    SoundEngine.shared.play(.idolExplosion)
                } else if hasHit {
                    SoundEngine.shared.play(.cannonImpact)
                } else if hasMiss {
                    SoundEngine.shared.play(.waterSplash)
                }
            }
        }
    }
}

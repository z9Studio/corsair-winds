import Foundation
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
public extension GameController {
    /// Shattered Compass: death or doom sends the captain back to January 1665 with memories intact.
    func rewindCompassLoop() {
        guard let current = state, current.compass != nil, current.isGameOver else { return }
        let next = CompassEngine.rewind(state: current, died: current.gameOverReason != CompassEngine.doomReason)
        // Same rng seeding as startNewGame, so every loop replays the first one exactly.
        rng = SeededRandom(seed: next.seed &+ 17)
        state = next
        selectedBuilding = .marketplace
        activeBuildingModal = nil
        activeDrawerTab = nil
        pendingEncounter = nil
        sailingPlan = nil
        stagedVoyageState = nil
        stagedVoyageOutcome = nil
        isSailingAnimationActive = false
        workspaceMode = .portHarbor
        persistCurrentState()
        SoundEngine.shared.play(.shipBell)
        showToast(title: "Loop \(next.compass?.loop ?? 1)", message: "January 1665. The world repeats; your memory stays.")
    }
}

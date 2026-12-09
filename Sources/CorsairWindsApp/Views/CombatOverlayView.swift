import SpriteKit
import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

public struct CombatOverlayView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let combat: CombatState

    @State private var scene: NavalCombatScene = {
        let s = NavalCombatScene(size: CGSize(width: 1200, height: 740))
        s.scaleMode = .resizeFill
        return s
    }()
    @State private var showResolutionCard = false
    @State private var isSavoringReveal = false
    @State private var settleTask: Task<Void, Never>?
    @State private var resolvedAt: Date?

    private var needsTargetSelection: Bool {
        guard !combat.isResolved && !combat.isFleeing else { return false }
        guard let sel = combat.selectedEnemyID else { return true }
        return !combat.enemies.contains(where: { $0.id == sel && $0.isAlive })
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            SpriteView(scene: scene)
                .ignoresSafeArea()

            VerticalHullScrollView(
                currentHull: state.ship.currentHull,
                maxHull: state.ship.maxHull(with: state.ownedItems)
            )
            .padding(.trailing, 20)
            .padding(.bottom, 126)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .allowsHitTesting(false)

            FloatingSpecialAmmoRow(controller: controller, state: state, combat: combat)
                .padding(.bottom, 118)
                .zIndex(22)

            BottomLogDeckView(controller: controller, state: state)
                .zIndex(20)
        }
        .overlay(alignment: .topLeading) {
            LeftCannonColumnView(state: state, combat: combat)
                .padding(.leading, 14)
                .padding(.top, 14)
        }
        .overlay(alignment: .top) {
            topSkyDialog
        }
        .onAppear {
            scene.onTick = { [weak controller] dt in controller?.tickCombat(dt: dt) }
            scene.onSelectEnemy = { [weak controller] enemyID in controller?.selectCombatEnemy(enemyID) }
            scene.onAnimationsSettled = { scheduleResolutionRevealIfReady() }
            controller.onCombatVisualEvents = { events in scene.handleVisualEvents(events) }
            scene.sync(state: state, combat: combat)
            if combat.isResolved { scheduleResolutionRevealIfReady() }
        }
        .onDisappear {
            settleTask?.cancel()
            settleTask = nil
            isSavoringReveal = false
            scene.onAnimationsSettled = nil
            controller.onCombatVisualEvents = nil
        }
        .onChange(of: combat.id) { _, _ in
            settleTask?.cancel()
            settleTask = nil
            resolvedAt = nil
            isSavoringReveal = false
            showResolutionCard = false
        }
        .onChange(of: combat) { _, updated in
            scene.sync(state: state, combat: updated)
            if updated.isResolved {
                scheduleResolutionRevealIfReady()
            }
        }
    }

    @ViewBuilder
    private var topSkyDialog: some View {
        if combat.isResolved && showResolutionCard {
            resolutionCard
                .padding(.top, 16)
                .transition(.opacity.combined(with: .move(edge: .top)))
        } else if needsTargetSelection && !combat.isResolved {
            WoodParchmentBox(padding: 20, seed: 47) {
                TypewriterDialogueView(
                    "Click on a target to begin combat. Your ship will automatically fire on the selected enemy.",
                    fontSize: 15,
                    alignment: .leading,
                    playSound: false
                )
            }
            .frame(width: 470)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 16)
        }
    }

    private var resolutionCard: some View {
        WoodParchmentBox(padding: 20, seed: 77) {
            VStack(spacing: 12) {
                ScrollRibbonHeader(title: bannerTitle, fontSize: 17, minWidth: 150, arched: false)

                TypewriterDialogueView(resolutionMessage, fontSize: 14.5)

                Button {
                    controller.dismissResolvedCombat()
                } label: {
                    Text("OK!").frame(width: 96)
                }
                .buttonStyle(ScrollButtonStyle(.skyBlue))
                .keyboardShortcut(.return, modifiers: [])
                .padding(.top, 2)
            }
        }
        .frame(width: 485)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bannerTitle: String {
        if combat.playerWon {
            return combat.isFortAssault ? "Fortress Liberated!" : "Victory!"
        }
        return combat.playerEscaped ? "Escaped!" : "Defeated!"
    }

    private var resolutionMessage: String {
        let mult = (state.ownedItems.contains(.moreausSkull) ? 1.25 : 1.0) * StoryEngine.combatBountyMultiplier(for: state)
        let goldWon = Int((Double(combat.totalBounty) * mult).rounded())
        if combat.playerWon {
            var message = "Gunsmoke clears across the Caribbean swells as the enemy colors strike! \(state.captainDisplayName) claims \(goldWon.goldFormatted) gold in prize bounty."
            if !combat.lootCargo.isEmpty {
                let salvaged = combat.lootCargo
                    .sorted { $0.key.displayName < $1.key.displayName }
                    .map { "\($0.value) \($0.key.displayName)" }
                    .joined(separator: ", ")
                message += " Salvaged cargo: \(salvaged)."
            }
            if combat.isFortAssault {
                message += " Harbor freed—Gem trading is now open!"
            }
            return message
        }
        if combat.playerEscaped {
            return "With canvas straining and iron shot whistling past the quarterdeck, \(state.ship.name) breaks clear of the enemy line and slips back toward safe harbor."
        }
        return "Splintered oak timbers give way beneath relentless enemy broadsides as the dark Caribbean claims \(state.ship.name) and her final logbook."
    }

    private func scheduleResolutionRevealIfReady() {
        let activeCombat = controller.state?.combat ?? combat
        guard activeCombat.isResolved && !showResolutionCard && !isSavoringReveal else { return }

        let startTime = resolvedAt ?? Date()
        if resolvedAt == nil { resolvedAt = startTime }

        if activeCombat.playerEscaped {
            isSavoringReveal = true
            settleTask?.cancel()
            settleTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 150_000_000)
                guard !Task.isCancelled else { return }
                if activeCombat.playerWon {
                SoundEngine.shared.play(.victoryFanfare)
            }
            withAnimation(.easeOut(duration: 0.22)) { showResolutionCard = true }
            }
            return
        }

        if settleTask != nil && scene.isBusyAnimating { return }

        settleTask?.cancel()
        settleTask = Task { @MainActor in
            if Date().timeIntervalSince(startTime) < 0.04 {
                try? await Task.sleep(nanoseconds: 30_000_000)
                guard !Task.isCancelled else { return }
            }

            let deadline = startTime.addingTimeInterval(3.6)
            while scene.isBusyAnimating && Date() < deadline {
                try? await Task.sleep(nanoseconds: 50_000_000)
                guard !Task.isCancelled else { return }
            }

            isSavoringReveal = true
            if !scene.isBusyAnimating {
                try? await Task.sleep(nanoseconds: 400_000_000)
                guard !Task.isCancelled else { return }
            }

            if activeCombat.playerWon {
                SoundEngine.shared.play(.victoryFanfare)
            }
            withAnimation(.easeOut(duration: 0.22)) { showResolutionCard = true }
        }
    }
}

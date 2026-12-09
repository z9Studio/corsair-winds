import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box wood-and-parchment Governor's Palace scene ("Port Royale Residency", etc.).
public struct GovernorView: View {
    private enum GovernorScreen { case audience, strongholds }

    @ObservedObject var controller: GameController
    let state: GameState
    var onClose: (() -> Void)?

    @State private var screen: GovernorScreen = .audience
    @State private var charterIndex: Int = 0
    @State private var customDialogue: String?

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    private var persona: PortPersona { PortPersonaCatalog.persona(for: state.currentPortID) }
    private var readyQuests: [Quest] { state.activeQuests.filter { QuestEngine.canTurnIn($0, state: state) } }
    private var localTask: Quest? { state.availableSideTaskByPort[state.currentPortID] }
    private var hostilePorts: [String] { state.activePortIDs.filter { state.ports[$0]?.isPirateHeld == true } }

    private var focusedQuest: Quest? {
        if let ready = readyQuests.first { return ready }
        if let local = localTask { return local }
        guard !state.activeQuests.isEmpty else { return nil }
        return state.activeQuests[abs(charterIndex) % state.activeQuests.count]
    }

    private var activeDialogue: String {
        if let customDialogue { return customDialogue }
        if screen == .strongholds {
            return hostilePorts.isEmpty
                ? "Magnificent news, Captain \(state.captainDisplayName)! Every pirate bastion across the West Indies lies in ruins, and the gem vaults stand open."
                : "Corsair fortresses still choke our sea lanes and block the colonial gem trade. Sail with heavy guns and Sun-Idol Bombs to shatter their walls!"
        }
        if let ready = readyQuests.first {
            return "Splendid work, Captain \(state.captainDisplayName)! Word of your triumph on '\(ready.title)' has already reached the Residency ledger. Claim your gold!"
        }
        if QuestEngine.activeTavernIntelQuest(at: state.currentPortID, state: state) != nil {
            return "Keep your voice low, Captain \(state.captainDisplayName)—your covert informant is waiting down at \(persona.tavernName)! Visit the Alehouse to receive their cipher."
        }
        if let local = localTask {
            return local.briefing
        }
        if let quest = focusedQuest {
            return quest.briefing
        }
        return "Welcome to \(persona.governorHallName), Captain \(state.captainDisplayName). Your reputation stands at \(state.reputation). Check back next week for fresh royal dispatches."
    }

    public var body: some View {
        VStack(spacing: 14) {
            topGovernorBox
            bottomDecisionBox
        }
        .onChange(of: state.currentPortID) { _, _ in
            screen = .audience
            customDialogue = nil
        }
    }

    private var topGovernorBox: some View {
        WoodParchmentBox(padding: 20, seed: 83) {
            HStack(alignment: .top, spacing: 26) {
                OvalPortraitFrame(artKey: "npc_governor", width: 138, height: 162, showBottomScrolls: false)
                    .padding(.leading, 8)
                    .padding(.vertical, 6)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Spacer()
                        ScrollRibbonHeader(title: persona.governorHallName, fontSize: 18, minWidth: 225, arched: false)
                        Spacer()
                    }

                    TypewriterDialogueView(activeDialogue)

                    if screen == .audience, let quest = focusedQuest {
                        questSummaryBlock(quest)
                    } else if screen == .strongholds {
                        Text("Pirate Strongholds Remaining: \(hostilePorts.count) • Reputation: \(state.reputation)")
                            .font(MaritimeTheme.displayFont(14, weight: .bold))
                            .foregroundStyle(hostilePorts.isEmpty ? MaritimeTheme.inkEmerald : MaritimeTheme.inkCrimson)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .frame(minHeight: 196, alignment: .top)
        }
        .frame(width: 695)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func questSummaryBlock(_ quest: Quest) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Task:")
                .font(MaritimeTheme.bodyFont(12.5, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkDark)
            Text(quest.title)
                .font(MaritimeTheme.displayFont(15, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkCrimson)
                .padding(.leading, 8)

            HStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Reward:")
                        .font(MaritimeTheme.bodyFont(12.5, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkDark)
                    Text("\(quest.goldReward.goldFormatted) Gold")
                        .font(MaritimeTheme.displayFont(14.5, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkCrimson)
                        .padding(.leading, 8)
                }
                Text(statusDetail(for: quest))
                    .font(MaritimeTheme.bodyFont(12, weight: .semibold))
                    .foregroundStyle(MaritimeTheme.inkMuted)
            }
        }
        .padding(.top, 2)
    }

    private var bottomDecisionBox: some View {
        WoodParchmentBox(padding: 20, seed: 89) {
            VStack(spacing: 10) {
                if screen == .audience {
                    if let ready = readyQuests.first {
                        wideButton("Claim Reward (\(ready.goldReward.goldFormatted)g)") {
                            SoundEngine.shared.play(.coinTrade)
                            var spawnedScene = false
                            controller.mutateState { s, rng in
                                let res = QuestEngine.turnIn(questID: ready.id, state: &s, rng: &rng)
                                spawnedScene = (s.story.pendingScene != nil)
                                return res
                            }
                            if spawnedScene {
                                closeScene()
                            } else {
                                customDialogue = "The treasury clerk counts out \(ready.goldReward.goldFormatted) Gold for '\(ready.title)'. Safe winds, Captain!"
                            }
                        }
                    } else if let task = localTask {
                        wideButton("Accept This Task") {
                            var accepted = false
                            controller.mutateState { s, _ in
                                accepted = QuestEngine.acceptSideTask(at: s.currentPortID, state: &s)
                                return accepted ? "Accepted \(task.title)." : "Maximum 3 side contracts active at once."
                            }
                            SoundEngine.shared.play(accepted ? .coinTrade : .errorBuzz)
                            customDialogue = accepted
                                ? "Signed and sealed! Execute '\(task.title)' swiftly and return for your reward."
                                : "Your logbook already carries three active side charters, Captain. Complete one first."
                        }
                    }

                    if state.activeQuests.count > 1 && readyQuests.isEmpty && localTask == nil {
                        wideButton("Review Next Charter (\(state.activeQuests.count))") {
                            SoundEngine.shared.play(.coinTrade)
                            customDialogue = nil
                            charterIndex += 1
                        }
                    }

                    if !hostilePorts.isEmpty {
                        wideButton("Pirate Strongholds (\(hostilePorts.count))") {
                            SoundEngine.shared.play(.coinTrade)
                            customDialogue = nil
                            screen = .strongholds
                        }
                    }
                } else {
                    ForEach(hostilePorts.prefix(3), id: \.self) { pid in
                        wideButton("Assault \(PortCatalog.definition(for: pid).name)", variant: .crimson) {
                            closeScene()
                            controller.sail(to: pid)
                        }
                    }
                    wideButton("Back to Audience", variant: .skyBlue) {
                        SoundEngine.shared.play(.coinTrade)
                        customDialogue = nil
                        screen = .audience
                    }
                }

                Button(action: closeScene) {
                    Text("Leave")
                        .frame(width: 120)
                }
                .buttonStyle(ScrollButtonStyle(.gold))
                .keyboardShortcut(.escape, modifiers: [])
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: 530)
    }

    private func wideButton(_ title: String, variant: ScrollButtonStyle.Variant = .gold, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).frame(width: 280)
        }
        .buttonStyle(ScrollButtonStyle(variant))
    }

    private func statusDetail(for quest: Quest) -> String {
        if let targetID = quest.targetPortID {
            let suffix = quest.kind == .gatherIntel ? " (Tavern)" : (quest.kind == .huntNemesis ? " (Sea Patrol)" : "")
            return "Destination: \(PortCatalog.definition(for: targetID).name)\(suffix)"
        }
        if quest.kind == .amassWealth {
            return "Net Worth: \(state.netWorth.goldFormatted) / \(quest.requiredQuantity.goldFormatted)g"
        }
        return "Progress: \(quest.progressCount) / \(quest.requiredQuantity)"
    }

    private func closeScene() {
        if let onClose { onClose() } else { controller.closeBuildingModal() }
    }
}

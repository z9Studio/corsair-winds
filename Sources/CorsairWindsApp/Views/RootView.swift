import SwiftUI
import CorsairWindsCore

public struct RootView: View {
    @ObservedObject var controller: GameController

    public init(controller: GameController) {
        self.controller = controller
    }

    public var body: some View {
        ZStack {
            MaritimeTheme.mahoganyDeep.ignoresSafeArea()

            switch controller.screen {
            case .title:
                TitleView(controller: controller)
            case .newGame:
                NewGameView(controller: controller)
            case .playing:
                if let state = controller.state {
                    playingContent(state: state)
                }
            }

            if let toast = controller.toastBanner {
                VStack {
                    HStack {
                        Spacer()
                        EventBannerView(title: toast.title, message: toast.message, isWarning: toast.isWarning) {
                            controller.toastBanner = nil
                        }
                    }
                    .padding(.top, 14)
                    .padding(.trailing, 14)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.easeOut(duration: 0.25), value: toast.message)
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func playingContent(state: GameState) -> some View {
        ZStack {
            if let combat = state.combat {
                CombatOverlayView(controller: controller, state: state, combat: combat)
            } else {
                WorldWorkspaceView(controller: controller, state: state)
                    .allowsHitTesting(state.story.pendingScene == nil && !state.isVictory && !state.isGameOver)

                if let storyScene = state.story.pendingScene {
                    StorySceneOverlayView(controller: controller, state: state, scene: storyScene)
                        .zIndex(45)
                        .transition(.opacity)
                }
            }

            if state.isVictory && state.story.pendingScene == nil && state.combat == nil {
                let epilogue = StoryCatalog.epilogue(
                    for: state.captainID,
                    displayName: state.captainDisplayName,
                    alignment: state.currentAlignment
                )
                endgameOverlay(
                    title: state.compass != nil ? "The Compass Mends" : (state.empire.lordDeclared ? "Lord of the Caribbean" : epilogue.honorific),
                    subtitle: state.compass.map { "The compass mends. You broke the loop in \($0.loop) lives." }
                        ?? (state.empire.lordDeclared ? "Your charters command the harbors of the Caribbean. Rival houses bow, and every cargo pays you tribute." : epilogue.chronicle),
                    accent: MaritimeTheme.inkDark,
                    state: state,
                    canContinue: true
                )
            } else if state.isGameOver && state.combat == nil, let compass = state.compass {
                CompassRewindOverlay(controller: controller, state: state, compass: compass)
            } else if state.isGameOver && state.combat == nil {
                endgameOverlay(
                    title: "Voyage Lost at Sea",
                    subtitle: state.gameOverReason ?? "Your maritime empire has fallen.",
                    accent: MaritimeTheme.inkCrimson,
                    state: state,
                    canContinue: false
                )
            }
        }
    }

    private func endgameOverlay(
        title: String,
        subtitle: String,
        accent: Color,
        state: GameState,
        canContinue: Bool
    ) -> some View {
        let profile = CaptainProfile.profile(for: state.captainID)
        return ZStack {
            Color.black.opacity(0.76).ignoresSafeArea()
            WoodParchmentBox(padding: 26) {
                VStack(spacing: 16) {
                    if canContinue {
                        OvalPortraitFrame(artKey: profile.artKey, width: 118, height: 138, isSelected: true, showBottomScrolls: false)
                    }
                    ScrollRibbonHeader(title: title, fontSize: 20, minWidth: 320, arched: false)

                    TypewriterDialogueView(subtitle, fontSize: 14.5, alignment: .leading)
                        .foregroundStyle(accent)
                        .frame(width: 560)

                    HStack(spacing: 24) {
                        statBlock(label: "Alignment", value: state.currentAlignment.displayName)
                        statBlock(label: "Final Net Worth", value: "\(state.netWorth.goldFormatted)g")
                        statBlock(label: "Date Reached", value: state.formattedDate)
                        statBlock(label: "Ports Liberated", value: "\(state.liberatedPortIDs.count)")
                    }
                    .padding(.vertical, 6)

                    HStack(spacing: 14) {
                        if canContinue {
                            Button("Keep Sailing Free") {
                                controller.mutateState { s, rng in
                                    s.isVictory = false
                                    s.compass = nil
                                    s.mode = .freeTrade
                                    GameEngine.expandToFullCaribbean(state: &s, rng: &rng)
                                    return "All 20 Caribbean ports are now open in Free Trade mode!"
                                }
                            }
                            .buttonStyle(ScrollButtonStyle(.gold))
                        }
                        Button("Return to Title") {
                            controller.closeBuildingModal()
                            controller.screen = .title
                            controller.refreshSaves()
                        }
                        .buttonStyle(ScrollButtonStyle(.skyBlue))
                    }
                }
            }
        }
    }

    private func statBlock(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(MaritimeTheme.bodyFont(11, weight: .medium))
                .foregroundStyle(MaritimeTheme.inkMuted)
            Text(value)
                .font(MaritimeTheme.numberFont(18, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkDark)
        }
    }
}

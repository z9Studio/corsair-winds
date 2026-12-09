import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Two-box wood-and-parchment dramatic story theater for multi-speaker dialogue beats and 3-way alignment choices.
public struct StorySceneOverlayView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let scene: StoryScene

    @State private var beatIndex: Int = 0

    private var safeIndex: Int {
        guard !scene.beats.isEmpty else { return 0 }
        return min(max(0, beatIndex), scene.beats.count - 1)
    }

    private var currentBeat: StoryBeat {
        guard !scene.beats.isEmpty else {
            return StoryBeat(speakerName: state.captainDisplayName, speakerRole: "Captain", artKey: "captain_custom", dialogue: "")
        }
        return scene.beats[safeIndex]
    }

    private var isFinalBeat: Bool {
        safeIndex >= max(0, scene.beats.count - 1)
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                topTheaterBox
                bottomChoiceOrStepBox
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 54)
        }
        .onChange(of: scene.id) { _, _ in
            beatIndex = 0
        }
    }

    private var topTheaterBox: some View {
        WoodParchmentBox(padding: 22, seed: 91) {
            HStack(alignment: .top, spacing: 24) {
                VStack(spacing: 8) {
                    OvalPortraitFrame(
                        artKey: currentBeat.artKey,
                        width: 138,
                        height: 162,
                        isSelected: true,
                        showBottomScrolls: false
                    )
                    Text("\(safeIndex + 1) / \(max(1, scene.beats.count))")
                        .font(MaritimeTheme.numberFont(11.5, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkMuted)
                }
                .padding(.leading, 6)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(scene.actLabel)
                            .font(MaritimeTheme.displayFont(11.5, weight: .bold))
                            .foregroundStyle(MaritimeTheme.inkCrimson)
                            .tracking(1.1)
                        Spacer()
                        Text("\(state.currentAlignment.displayName)")
                            .font(MaritimeTheme.bodyFont(11.5, weight: .bold))
                            .foregroundStyle(MaritimeTheme.inkEmerald)
                    }

                    ScrollRibbonHeader(title: scene.title, fontSize: 18, minWidth: 260, arched: false)

                    HStack(spacing: 6) {
                        Text(currentBeat.speakerName)
                            .font(MaritimeTheme.displayFont(15, weight: .bold))
                            .foregroundStyle(MaritimeTheme.inkDark)
                        Text("• \(currentBeat.speakerRole)")
                            .font(MaritimeTheme.bodyFont(12.5, weight: .semibold))
                            .foregroundStyle(MaritimeTheme.inkMuted)
                    }

                    TypewriterDialogueView(currentBeat.dialogue, fontSize: 15, alignment: .leading)
                        .id("\(scene.id)_\(safeIndex)")
                        .frame(minHeight: 84, alignment: .topLeading)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
        .frame(width: 730)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bottomChoiceOrStepBox: some View {
        WoodParchmentBox(padding: 18, seed: 92) {
            VStack(spacing: 10) {
                if !isFinalBeat {
                    HStack(spacing: 16) {
                        if safeIndex > 0 {
                            Button {
                                SoundEngine.shared.play(.coinTrade)
                                beatIndex = max(0, safeIndex - 1)
                            } label: {
                                Text("Previous").frame(width: 110)
                            }
                            .buttonStyle(ScrollButtonStyle(.parchment))
                        }

                        Button {
                            SoundEngine.shared.play(.coinTrade)
                            beatIndex = min(scene.beats.count - 1, safeIndex + 1)
                        } label: {
                            Text("Continue").frame(width: 160)
                        }
                        .buttonStyle(ScrollButtonStyle(.gold))
                        .keyboardShortcut(.return, modifiers: [])
                    }
                } else if scene.choices.isEmpty {
                    HStack(spacing: 16) {
                        if safeIndex > 0 {
                            Button {
                                SoundEngine.shared.play(.coinTrade)
                                beatIndex = max(0, safeIndex - 1)
                            } label: {
                                Text("Previous").frame(width: 110)
                            }
                            .buttonStyle(ScrollButtonStyle(.parchment))
                        }

                        Button {
                            controller.resolveStoryScene(choiceID: nil)
                        } label: {
                            Text("Onward!").frame(width: 170)
                        }
                        .buttonStyle(ScrollButtonStyle(.gold))
                        .keyboardShortcut(.return, modifiers: [])
                    }
                } else {
                    Text("Choose Your Course — Shapes Alignment, Perks & Campaign Epilogue:")
                        .font(MaritimeTheme.displayFont(12.5, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkMuted)

                    ForEach(scene.choices) { choice in
                        choiceRow(choice)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: scene.choices.isEmpty || !isFinalBeat ? 520 : 690)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func choiceRow(_ choice: StoryChoice) -> some View {
        let variant: ScrollButtonStyle.Variant
        switch choice.effect.alignment {
        case .crown: variant = .skyBlue
        case .merchant: variant = .gold
        case .corsair: variant = .crimson
        }

        return HStack(spacing: 14) {
            Button {
                controller.resolveStoryScene(choiceID: choice.id)
            } label: {
                Text(choice.label)
                    .frame(width: 320)
            }
            .buttonStyle(ScrollButtonStyle(variant))

            Text(choice.consequenceHint)
                .font(MaritimeTheme.numberFont(12, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkDark)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

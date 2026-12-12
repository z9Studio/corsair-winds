import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

public struct NewGameView: View {
    @ObservedObject var controller: GameController
    @State private var selectedDifficulty: DifficultyRule = .standard
    @State private var hoveredCaptain: CaptainID?
    @State private var namingCustomCaptain: Bool = false
    @State private var customName: String = "Captain Morgan"
    @State private var prologueCaptain: CaptainID?

    private let topRowCaptains: [CaptainID] = [.rowan, .clara, .mateo, .amara]
    private var mode: GameMode { controller.preferredNewGameMode }

    public var body: some View {
        if let chosen = prologueCaptain {
            let prof = CaptainProfile.profile(for: chosen)
            let shownName = chosen == .custom
                ? (customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? prof.name : customName)
                : prof.name
            PrologueView(
                profile: prof,
                displayName: shownName,
                mode: mode,
                onBegin: { controller.startNewGame(mode: mode, difficulty: selectedDifficulty, captainID: chosen, customName: customName) },
                onBack: {
                    SoundEngine.shared.play(.coinTrade)
                    prologueCaptain = nil
                },
                overwriteWarning: selectedDifficulty.autosaves && controller.saveSummaries.contains { $0.slotID == SaveManager.ironmanSlotID }
                    ? "Ironman and Shattered Compass share one autosave. Starting now erases the voyage saved there." : nil
            )
        } else {
            characterSelectionScreen
        }
    }

    private var characterSelectionScreen: some View {
        ZStack {
            BoundedTextureImage("title_hero")
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.26).ignoresSafeArea())
                .allowsHitTesting(false)

            VStack(spacing: 14) {
                ZStack {
                    ScrollRibbonHeader(title: "Select your CHARACTER", fontSize: 18, minWidth: 330, arched: true)

                    HStack {
                        Spacer()
                        Button("Rules: \(selectedDifficulty.displayName)") {
                            // Shattered Compass is Free Trade only, so Story skips it.
                            let cycle: [DifficultyRule] = mode == .freeTrade ? [.standard, .ironman, .compassLoop] : [.standard, .ironman]
                            selectedDifficulty = cycle[((cycle.firstIndex(of: selectedDifficulty) ?? 0) + 1) % cycle.count]
                            SoundEngine.shared.play(.coinTrade)
                        }
                        .buttonStyle(ScrollButtonStyle(selectedDifficulty == .standard ? .parchment : .crimson))
                        .help(selectedDifficulty.summary)
                    }
                }
                .padding(.top, 6)

                HStack(spacing: 44) {
                    ForEach(topRowCaptains) { cid in
                        portraitButton(for: cid)
                    }
                }

                HStack(alignment: .center, spacing: 26) {
                    portraitButton(for: .custom)

                    WoodParchmentBox(padding: 22, seed: 24) {
                        VStack(spacing: 12) {
                            if namingCustomCaptain {
                                customCaptainPrompt
                            } else if let hovered = hoveredCaptain {
                                hoveredBiographyContent(CaptainProfile.profile(for: hovered))
                            } else {
                                defaultHoverInstruction
                            }

                            Spacer(minLength: 0)

                            Button {
                                if namingCustomCaptain {
                                    namingCustomCaptain = false
                                } else {
                                    controller.screen = .title
                                }
                            } label: {
                                Text("Back")
                                    .frame(width: 110)
                            }
                            .buttonStyle(ScrollButtonStyle(.gold))
                            .keyboardShortcut(.escape, modifiers: [])
                        }
                        .frame(minHeight: 245)
                    }
                    .frame(width: 650, height: 300)

                    portraitButton(for: .bastian)
                }

                Spacer(minLength: 10)
            }
            .padding(.horizontal, 28)
        }
    }

    private var defaultHoverInstruction: some View {
        VStack(alignment: .leading, spacing: 14) {
            TypewriterDialogueView(
                "Move your mouse over each portrait to learn more about the character. Click on a portrait to select that character.",
                fontSize: 16,
                alignment: .leading,
                playSound: false
            )
            Text("Selected Mode: \(mode.displayName) • \(selectedDifficulty.displayName)")
                .font(MaritimeTheme.bodyFont(13, weight: .semibold))
                .foregroundStyle(MaritimeTheme.inkMuted)
        }
        .padding(.top, 8)
    }

    private func hoveredBiographyContent(_ profile: CaptainProfile) -> some View {
        VStack(spacing: 10) {
            ScrollRibbonHeader(title: profile.name, fontSize: 17, minWidth: 215, arched: false)

            Text(profile.title)
                .font(MaritimeTheme.displayFont(13, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkCrimson)

            Text(profile.backstory)
                .font(MaritimeTheme.bodyFont(13.5))
                .foregroundStyle(MaritimeTheme.inkDark)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Divider().overlay(MaritimeTheme.inkMuted.opacity(0.35))

            HStack(spacing: 22) {
                VStack(alignment: .leading, spacing: 4) {
                    statLine("Cash:", "\(profile.startingGold.goldFormatted) Gold", MaritimeTheme.inkEmerald)
                    statLine("Debt:", "\(profile.startingDebt.goldFormatted) Gold", profile.startingDebt > 0 ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
                    statLine("Ship:", "Sloop '\(profile.startingShipName)'", MaritimeTheme.inkDark)
                    statLine("Nemesis:", "\(profile.nemesisName) (\(profile.nemesisShipName))", MaritimeTheme.inkCrimson)
                }
                VStack(alignment: .leading, spacing: 4) {
                    statLine("Ability:", profile.startingTrait.displayName, MaritimeTheme.inkDark)
                    statLine("Relic:", ItemCatalog.definition(for: profile.startingItem).name, MaritimeTheme.inkDark)
                    statLine("Perk:", profile.lateGamePerk, MaritimeTheme.inkEmerald)
                }
            }
        }
    }

    private var customCaptainPrompt: some View {
        VStack(spacing: 14) {
            ScrollRibbonHeader(title: "Custom Captain", fontSize: 17, minWidth: 210, arched: false)
            Text("Inscribe your captain's name into the harbor register before setting sail:")
                .font(MaritimeTheme.bodyFont(14))
                .foregroundStyle(MaritimeTheme.inkDark)
            TextField("Captain Name", text: $customName)
                .textFieldStyle(.roundedBorder)
                .colorScheme(.light)
                .frame(width: 260)
            Button {
                SoundEngine.shared.play(.coinTrade)
                namingCustomCaptain = false
                prologueCaptain = .custom
            } label: {
                Text("Confirm Captain")
                    .frame(width: 170)
            }
            .buttonStyle(ScrollButtonStyle(.gold))
        }
    }

    private func portraitButton(for id: CaptainID) -> some View {
        let profile = CaptainProfile.profile(for: id)
        let isLocked = id == .custom && mode == .story && !controller.metaProfile.customCaptainUnlocked
        let isHovered = hoveredCaptain == id

        return Button {
            guard !isLocked else {
                SoundEngine.shared.play(.errorBuzz)
                return
            }
            SoundEngine.shared.play(.coinTrade)
            if id == .custom {
                namingCustomCaptain = true
            } else {
                prologueCaptain = id
            }
        } label: {
            ZStack {
                if isLocked {
                    lockedMedallion
                } else {
                    OvalPortraitFrame(artKey: profile.artKey, width: 128, height: 148, isSelected: isHovered)
                }
            }
            .scaleEffect(isHovered ? 1.05 : 1.0)
            .animation(.easeOut(duration: 0.14), value: isHovered)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isLocked ? "Locked Custom Captain" : profile.name)
        .help(isLocked ? "Complete any Story Mode campaign to unlock the Custom Captain (always unlocked in Free Trade)." : profile.name)
        .onHover { hovering in
            guard !isLocked else { return }
            if hovering {
                hoveredCaptain = id
            } else if hoveredCaptain == id {
                hoveredCaptain = nil
            }
        }
    }

    private var lockedMedallion: some View {
        ZStack {
            BaroqueMirrorFrameShape()
                .fill(LinearGradient(colors: [Color(red: 0.54, green: 0.53, blue: 0.60), Color(red: 0.24, green: 0.23, blue: 0.30)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 158, height: 174)
                .overlay(BaroqueMirrorFrameShape().stroke(MaritimeTheme.inkDark, lineWidth: 2.2))
                .shadow(color: .black.opacity(0.6), radius: 6, y: 4)

            Ellipse()
                .fill(RadialGradient(colors: [Color(red: 0.42, green: 0.16, blue: 0.58), Color(red: 0.22, green: 0.08, blue: 0.34)], center: .center, startRadius: 10, endRadius: 84))
                .frame(width: 128, height: 148)
                .overlay(Ellipse().stroke(MaritimeTheme.inkDark, lineWidth: 2.2))

            OutlinedNauticalText("?", font: MaritimeTheme.displayFont(86, weight: .black), fill: LinearGradient(colors: [MaritimeTheme.crimsonAlert, MaritimeTheme.inkCrimson], startPoint: .top, endPoint: .bottom), outlineColor: MaritimeTheme.inkDark, outlineWidth: 2.4, tracking: 0)
        }
    }

    private func statLine(_ label: String, _ value: String, _ color: Color) -> some View {
        HStack(alignment: .top, spacing: 5) {
            Text(label).font(MaritimeTheme.displayFont(11.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted)
            Text(value).font(MaritimeTheme.bodyFont(11.5, weight: .semibold)).foregroundStyle(color).lineLimit(2)
        }
    }
}

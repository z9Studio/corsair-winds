import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

public struct BottomLogDeckView: View {
    @ObservedObject var controller: GameController
    let state: GameState

    @State private var logOffset: Int = 0
    @State private var isBowHovered: Bool = false

    private var visibleEntries: [GameLogEntry] {
        guard !state.eventLog.isEmpty else { return [] }
        let start = min(max(0, logOffset), max(0, state.eventLog.count - 1))
        let end = min(state.eventLog.count, start + 3)
        return Array(state.eventLog[start..<end])
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            // Gently arched hand-torn parchment log deck overlapping the lower harbor water
            archedParchmentSheet
                .frame(height: 118)
                .frame(maxWidth: .infinity)

            // Classic golden curled Date Ribbon overlapping top-left seam above the parchment arch
            HStack {
                dateScrollRibbon
                    .padding(.leading, 8)
                    .padding(.bottom, 90)
                Spacer()
            }
            .allowsHitTesting(false)

            // Iconic carved 3D oak ship bow button rising organically up into bottom-right water
            HStack {
                Spacer()
                carvedShipBowButton
            }
        }
        .frame(height: 158, alignment: .bottom)
        .onChange(of: state.eventLog.first?.id) { _, _ in
            logOffset = 0
        }
    }

    private var archedParchmentSheet: some View {
        ZStack(alignment: .topLeading) {
            ArchedLogParchmentShape(archLift: 16)
                .fill(MaritimeTheme.parchmentLight)
                .overlay(
                    BoundedTextureImage("ui_parchment_tex")
                        .opacity(0.92)
                        .clipShape(ArchedLogParchmentShape(archLift: 16))
                )
                .overlay(
                    LinearGradient(
                        colors: [.clear, MaritimeTheme.parchmentDark.opacity(0.32)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(ArchedLogParchmentShape(archLift: 16))
                )
                .overlay(
                    ArchedLogParchmentShape(archLift: 16)
                        .stroke(MaritimeTheme.inkDark, lineWidth: 2.0)
                )
                .shadow(color: .black.opacity(0.42), radius: 8, y: -3)
                .allowsHitTesting(false)

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    let maxHP = state.ship.maxHull(with: state.ownedItems)
                    Text("\(state.formattedDate)  •  \(state.ship.name) (\(state.ship.shipClass.displayName))  •  Hull \(state.ship.currentHull)/\(maxHP)  •  Cargo \(state.ship.usedCargoSlots)/\(state.ship.totalCargoCapacity - state.ship.cannonCargoFootprint)  •  \(state.ship.cannons) Guns")
                        .font(MaritimeTheme.numberFont(11.5, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkMuted)
                        .lineLimit(1)

                    ForEach(Array(visibleEntries.enumerated()), id: \.element.id) { idx, entry in
                        let sep = (entry.title.hasSuffix("!") || entry.title.hasSuffix("?")) ? "" : ":"
                        HStack(spacing: 6) {
                            Text("• \(entry.title)\(sep)")
                                .font(MaritimeTheme.bodyFont(12.5, weight: .bold))
                                .foregroundStyle(entry.category == .contraband ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                            if idx == 0 && logOffset == 0 {
                                TypewriterDialogueView(entry.message, fontSize: 12.5, lineLimit: 1, playSound: false)
                                    .id(entry.id)
                            } else {
                                Text(entry.message)
                                    .font(MaritimeTheme.bodyFont(12.5))
                                    .foregroundStyle(MaritimeTheme.inkDark)
                                    .lineLimit(1)
                            }
                        }
                    }
                }

                Spacer(minLength: 10)

                // Hand-drawn curled parchment vertical scroll arrows matching Corsair Winds
                VStack(spacing: 4) {
                    HandDrawnScrollArrowButton(pointsUp: true, enabled: logOffset > 0) {
                        SoundEngine.shared.playTypeTick()
                        logOffset = max(0, logOffset - 1)
                    }
                    HandDrawnScrollArrowButton(pointsUp: false, enabled: logOffset + 1 < state.eventLog.count) {
                        SoundEngine.shared.playTypeTick()
                        logOffset = min(max(0, state.eventLog.count - 1), logOffset + 1)
                    }
                }
            }
            .padding(.leading, 18)
            .padding(.trailing, 346)
            .padding(.top, 26)
            .padding(.bottom, 8)
        }
    }

    private var dateScrollRibbon: some View {
        ZStack(alignment: .trailing) {
            SlantedScrollRibbonShape(slant: 6)
                .fill(LinearGradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom], startPoint: .top, endPoint: .bottom))
                .overlay(
                    BoundedTextureImage("ui_parchment_tex")
                        .opacity(0.25)
                        .blendMode(.multiply)
                        .clipShape(SlantedScrollRibbonShape(slant: 6))
                )
                .overlay(SlantedScrollRibbonShape(slant: 6).stroke(MaritimeTheme.inkDark, lineWidth: 1.5))

            Text(state.formattedDate)
                .font(MaritimeTheme.displayFont(13, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkDark)
                .padding(.horizontal, 18)
                .padding(.vertical, 5)
        }
        .fixedSize()
        .shadow(color: .black.opacity(0.45), radius: 4, y: 2)
    }

    private var carvedShipBowButton: some View {
        let combat = state.combat
        let inCombat = combat != nil
        let isHarbor = controller.workspaceMode == .portHarbor
        let isDisabled = inCombat
            ? ((combat?.isFleeing ?? false) || (combat?.isResolved ?? false))
            : controller.isSailingAnimationActive

        return ZStack(alignment: .bottomTrailing) {
            ArtImageView("ui_ship_bow", fallbackSymbol: "sailboat.fill", contentMode: .fit)
                .frame(width: 306, height: 158, alignment: .bottomTrailing)
                .brightness(isBowHovered && !isDisabled ? 0.06 : 0.0)
                .shadow(color: .black.opacity(0.55), radius: 8, x: -3, y: 2)
                .scaleEffect(isBowHovered && !isDisabled ? 1.02 : 1.0, anchor: .bottomTrailing)
                .animation(.easeOut(duration: 0.14), value: isBowHovered)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            Button {
                if inCombat {
                    controller.fleeCombat()
                } else {
                    controller.activeBuildingModal = nil
                    controller.activeDrawerTab = nil
                    controller.workspaceMode = isHarbor ? .seaChart : .portHarbor
                }
            } label: {
                ZStack(alignment: .bottomTrailing) {
                    Color.white.opacity(0.001)
                        .frame(width: 232, height: 118)

                    if inCombat {
                        OutlinedNauticalText(
                            (combat?.isFleeing == true) ? "FLEEING" : "FLEE",
                            font: MaritimeTheme.displayFont((combat?.isFleeing == true) ? 20 : 28, weight: .black),
                            fill: bowTextGradient(isHarbor: true),
                            outlineColor: MaritimeTheme.inkDark,
                            outlineWidth: 2.2,
                            tracking: 1.8
                        )
                        .rotationEffect(.degrees(-4.0))
                        .padding(.trailing, (combat?.isFleeing == true) ? 34 : 46)
                        .padding(.bottom, 16)
                    } else {
                        VStack(spacing: -2) {
                            OutlinedNauticalText(
                                isHarbor ? "SET" : "RETURN",
                                font: MaritimeTheme.displayFont(isHarbor ? 24 : 18, weight: .black),
                                fill: bowTextGradient(isHarbor: isHarbor),
                                outlineColor: MaritimeTheme.inkDark,
                                outlineWidth: 2.0,
                                tracking: 1.4
                            )
                            OutlinedNauticalText(
                                isHarbor ? "SAIL" : "TO PORT",
                                font: MaritimeTheme.displayFont(isHarbor ? 24 : 18, weight: .black),
                                fill: bowTextGradient(isHarbor: isHarbor),
                                outlineColor: MaritimeTheme.inkDark,
                                outlineWidth: 2.0,
                                tracking: 1.4
                            )
                        }
                        .rotationEffect(.degrees(-2.5))
                        .padding(.trailing, isHarbor ? 52 : 30)
                        .padding(.bottom, 4)
                    }
                }
                .frame(width: 232, height: 118, alignment: .bottomTrailing)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(inCombat ? "Flee" : (isHarbor ? "Set Sail" : "Return to Port"))
            .onHover { isBowHovered = $0 }
            .disabled(isDisabled)
        }
    }

    private func bowTextGradient(isHarbor: Bool) -> LinearGradient {
        isHarbor
            ? LinearGradient(colors: [MaritimeTheme.scrollBlueTop, Color(red: 0.22, green: 0.48, blue: 0.88)], startPoint: .top, endPoint: .bottom)
            : LinearGradient(colors: [MaritimeTheme.scrollBlueTop, Color(red: 0.28, green: 0.62, blue: 0.96)], startPoint: .top, endPoint: .bottom)
    }
}

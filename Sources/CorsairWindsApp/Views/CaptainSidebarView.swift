import SwiftUI
import CorsairWindsCore

public struct CaptainSidebarView: View {
    @ObservedObject var controller: GameController
    let state: GameState

    private var hasReadyQuest: Bool {
        state.activeQuests.contains { QuestEngine.canTurnIn($0, state: state) }
    }

    public var body: some View {
        VStack(spacing: 10) {
            // Torn parchment top nameplate matching Corsair Winds left header strip
            ZStack(alignment: .leading) {
                TornParchmentShape(seed: 19, notchDepth: 3.5, tornEdges: [.top, .bottom, .trailing])
                    .fill(MaritimeTheme.parchmentLight)
                    .overlay(
                        BoundedTextureImage("ui_parchment_tex")
                            .opacity(0.65)
                            .clipShape(TornParchmentShape(seed: 19, notchDepth: 3.5, tornEdges: [.top, .bottom, .trailing]))
                    )
                    .overlay(
                        TornParchmentShape(seed: 19, notchDepth: 3.5, tornEdges: [.top, .bottom, .trailing])
                            .stroke(MaritimeTheme.inkDark, lineWidth: 1.5)
                    )
                Text(state.captainDisplayName)
                    .font(MaritimeTheme.displayFont(14, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkDark)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
            }
            .frame(height: 34)
            .padding(.trailing, 4)
            .shadow(color: .black.opacity(0.45), radius: 4, y: 2)

            // Scalloped Baroque pewter oval captain portrait with curled golden scrolls
            OvalPortraitFrame(
                artKey: CaptainProfile.profile(for: state.captainID).artKey,
                width: 122,
                height: 142,
                isSelected: false
            )
            .padding(.top, 2)

            // Hand-torn deckled parchment sheet for CASH / BANK / DEBT + 5 rolled scroll actions
            VStack(spacing: 6) {
                VStack(spacing: 3) {
                    ledgerRow(label: "CASH:", value: state.gold.goldFormatted, color: MaritimeTheme.inkDark)
                    ledgerRow(label: "BANK:", value: state.bankBalance.goldFormatted, color: MaritimeTheme.inkEmerald)
                    ledgerRow(label: "DEBT:", value: state.debt.goldFormatted, color: state.debt > 0 ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
                }
                .padding(.bottom, 3)

                Rectangle()
                    .fill(MaritimeTheme.inkDark.opacity(0.35))
                    .frame(height: 1)
                    .padding(.horizontal, 4)

                sidebarScrollRow(tab: .tasks, title: "TASKS", iconArt: "item_mariner_astrolabe", highlight: hasReadyQuest)
                sidebarScrollRow(tab: .log, title: "LOG", iconArt: "ui_scroll_banner")
                sidebarScrollRow(tab: .items, title: "ITEMS", iconArt: "item_relic")
                sidebarScrollRow(tab: .cargo, title: "CARGO", iconArt: "item_smuggler_crate")
                sidebarScrollRow(tab: .ship, title: "SHIP", iconArt: state.ship.shipClass.artKey)
                if EmpireEngine.isActive(state) {
                    sidebarScrollRow(tab: .empire, title: "EMPIRE", iconArt: "item_merchants_seal")
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 12)
            .background(
                ZStack {
                    BoundedTextureImage("ui_parchment_tex")
                    LinearGradient(
                        colors: [MaritimeTheme.parchmentLight.opacity(0.32), MaritimeTheme.parchmentMid.opacity(0.18)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .clipShape(TornParchmentShape(seed: 42, notchDepth: 5.5))
                .overlay(TornParchmentShape(seed: 42, notchDepth: 5.5).stroke(MaritimeTheme.inkDark, lineWidth: 1.6))
                .shadow(color: .black.opacity(0.55), radius: 6, y: 3)
            )
            .padding(.horizontal, 10)
            .padding(.top, 4)

            if let compass = state.compass {
                CompassDoomClock(state: state, compass: compass)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 6).fill(MaritimeTheme.parchmentLight.opacity(0.85)))
                    .padding(.horizontal, 10)
            }

            Spacer(minLength: 4)

            // Classic bold cobalt-blue hand-outlined MENU lettering above the arched date ribbon
            Button {
                controller.openDrawer(.menu)
            } label: {
                OutlinedNauticalText(
                    "MENU",
                    font: MaritimeTheme.displayFont(27, weight: .black),
                    fill: LinearGradient(
                        colors: [MaritimeTheme.scrollBlueTop, Color(red: 0.25, green: 0.52, blue: 0.88)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    outlineColor: MaritimeTheme.inkDark,
                    outlineWidth: 2.0,
                    tracking: 2.2
                )
            }
            .buttonStyle(.plain)
            .padding(.bottom, 124)
        }
        .padding(.top, 8)
        .frame(width: 214)
        .frame(maxHeight: .infinity)
        .background(
            PaintedWoodPlankBackground(darken: 0.24)
                .overlay(alignment: .trailing) {
                    Rectangle().fill(MaritimeTheme.inkDark).frame(width: 2.5)
                }
        )
    }

    private func ledgerRow(label: String, value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(MaritimeTheme.displayFont(12, weight: .heavy))
                .foregroundStyle(MaritimeTheme.inkDark)
            Spacer()
            Text(value)
                .font(MaritimeTheme.numberFont(13, weight: .bold))
                .foregroundStyle(color)
        }
    }

    private func sidebarScrollRow(tab: CaptainDrawerTab, title: String, iconArt: String, highlight: Bool = false) -> some View {
        let isActive = controller.activeDrawerTab == tab
        return Button {
            controller.openDrawer(tab)
        } label: {
            ZStack(alignment: .leading) {
                SlantedScrollRibbonShape(slant: 5)
                    .fill(
                        isActive
                            ? LinearGradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [MaritimeTheme.parchmentLight.opacity(0.85), MaritimeTheme.parchmentDark.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                    )
                    .overlay(SlantedScrollRibbonShape(slant: 5).stroke(MaritimeTheme.inkDark.opacity(0.85), lineWidth: 1.3))
                    .padding(.leading, 10)
                    .frame(height: 27)

                HStack(spacing: 6) {
                    ArtImageView(iconArt, fallbackSymbol: "sparkles", contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

                    Text(title)
                        .font(MaritimeTheme.displayFont(13, weight: .heavy))
                        .tracking(1.1)
                        .foregroundStyle(MaritimeTheme.inkDark)

                    Spacer()

                    if highlight {
                        Circle()
                            .fill(MaritimeTheme.inkCrimson)
                            .frame(width: 8, height: 8)
                            .overlay(Circle().stroke(MaritimeTheme.parchmentLight, lineWidth: 1))
                            .padding(.trailing, 8)
                    }
                }
            }
            .frame(height: 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box Shipyard: Master Shipwright Hub, Two-Box Buy Ship Dialog, and Two-Box Guns & Ammunition Ledger.
public struct ShipyardView: View {
    private enum Screen { case hub, buyShip, gunsAndAmmo }

    @ObservedObject var controller: GameController
    let state: GameState
    var onClose: (() -> Void)?

    @State private var screen: Screen = .hub
    @State private var dialogue: String = ""

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    private var portName: String { PortCatalog.definition(for: state.currentPortID).name }

    public var body: some View {
        Group {
            switch screen {
            case .hub:
                hubTwoBox
            case .buyShip:
                buyShipTwoBox
            case .gunsAndAmmo:
                ShipyardOrdnanceView(controller: controller, state: state) {
                    screen = .hub
                }
            }
        }
        .onAppear { resetDialogue() }
        .onChange(of: state.currentPortID) { _, _ in
            screen = .hub
            resetDialogue()
        }
    }

    private var hubTwoBox: some View {
        let repairCost = ShipyardEngine.repairCost(for: state)
        let maxHP = state.ship.maxHull(with: state.ownedItems)
        return VStack(spacing: 14) {
            WoodParchmentBox(padding: 20, seed: 61) {
                HStack(alignment: .top, spacing: 24) {
                    OvalPortraitFrame(artKey: "npc_shipwright", width: 136, height: 160, showBottomScrolls: false)
                        .padding(.leading, 8)
                        .padding(.vertical, 6)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Spacer()
                            ScrollRibbonHeader(title: "\(portName) Shipyard", fontSize: 18, minWidth: 220, arched: false)
                            Spacer()
                        }
                        TypewriterDialogueView(dialogue)
                        Text("Flagship: \(state.ship.name) (\(state.ship.shipClass.displayName)) • Hull: \(state.ship.currentHull)/\(maxHP) • Guns: \(state.ship.cannons)/\(state.ship.shipClass.maxGuns)")
                            .font(MaritimeTheme.numberFont(12.5, weight: .bold))
                            .foregroundStyle(state.ship.currentHull < maxHP ? MaritimeTheme.inkCrimson : MaritimeTheme.inkEmerald)
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .frame(minHeight: 192, alignment: .top)
            }
            .frame(width: 690)
            .fixedSize(horizontal: false, vertical: true)

            WoodParchmentBox(padding: 20, seed: 63) {
                VStack(spacing: 10) {
                    Button {
                        controller.mutateState { s, _ in
                            let paid = try ShipyardEngine.repairHull(state: &s)
                            SoundEngine.shared.play(.coinTrade)
                            dialogue = "Fresh oak planking and hot pitch! Your hull stands good as new for \(paid.goldFormatted) Gold."
                            return nil
                        }
                    } label: {
                        Text(repairCost > 0 ? "Repair Ship (\(repairCost.goldFormatted)g)" : "Hull Fully Repaired")
                            .frame(width: 280)
                    }
                    .buttonStyle(ScrollButtonStyle(.gold))
                    .disabled(repairCost == 0 || state.gold < repairCost)

                    if let offer = state.currentPort?.shipyardOffer {
                        Button {
                            SoundEngine.shared.play(.coinTrade)
                            screen = .buyShip
                        } label: {
                            Text("Inspect New \(offer.shipClass.displayName)")
                                .frame(width: 280)
                        }
                        .buttonStyle(ScrollButtonStyle(.gold))
                    }

                    Button {
                        SoundEngine.shared.play(.coinTrade)
                        screen = .gunsAndAmmo
                    } label: {
                        Text("Guns and Ammunition")
                            .frame(width: 280)
                    }
                    .buttonStyle(ScrollButtonStyle(.gold))

                    Button(action: closeScene) {
                        Text("Leave").frame(width: 120)
                    }
                    .buttonStyle(ScrollButtonStyle(.gold))
                    .keyboardShortcut(.escape, modifiers: [])
                }
                .frame(maxWidth: .infinity)
            }
            .frame(width: 530)
        }
    }

    private var buyShipTwoBox: some View {
        let offer = state.currentPort?.shipyardOffer
        let excessCannons = offer.map { max(0, state.ship.cannons - $0.shipClass.maxGuns) } ?? 0
        let tradeIn = ShipyardEngine.tradeInValue(for: state.ship) + excessCannons * PlayerShip.cannonSellPrice
        let netCost = max(0, (offer?.price ?? 0) - tradeIn)

        return VStack(spacing: 14) {
            WoodParchmentBox(padding: 20, seed: 65) {
                if let offer {
                    VStack(spacing: 12) {
                        ScrollRibbonHeader(title: offer.shipClass.displayName, fontSize: 18, minWidth: 200, arched: false)
                        HStack(spacing: 28) {
                            ArtImageView(offer.shipClass.artKey, fallbackSymbol: "sailboat.fill", contentMode: .fit)
                                .frame(width: 200, height: 165)
                                .allowsHitTesting(false)

                            VStack(alignment: .leading, spacing: 6) {
                                specRow("Type:", offer.shipClass.displayName)
                                specRow("Hull Strength:", "\(offer.shipClass.baseHull)")
                                specRow("Max Guns:", "\(offer.shipClass.maxGuns)")
                                specRow("Reload Speed:", String(format: "%.1fs", offer.shipClass.baseReloadSeconds))
                                specRow("Cargo Space:", "\(offer.shipClass.baseCargo)")
                                specRow("Special Ability:", offer.trait.displayName)
                                specRow("Price (after trade-in):", "\(netCost.goldFormatted) Gold")
                            }
                            Spacer(minLength: 0)
                        }
                    }
                } else {
                    Text("This vessel has already sailed out of drydock.")
                        .font(MaritimeTheme.bodyFont(14)).foregroundStyle(MaritimeTheme.inkDark)
                }
            }
            .frame(width: 690)
            .fixedSize(horizontal: false, vertical: true)

            WoodParchmentBox(padding: 20, seed: 67) {
                VStack(spacing: 12) {
                    if let offer {
                        Button {
                            controller.mutateState { s, _ in
                                let paid = try ShipyardEngine.buyOfferedShip(state: &s)
                                SoundEngine.shared.play(.coinTrade)
                                screen = .hub
                                dialogue = "She's yours, Captain! May your new \(offer.shipClass.displayName) rule the trade winds (\(paid.goldFormatted)g paid)."
                                return nil
                            }
                        } label: {
                            Text("Buy This Ship").frame(width: 220)
                        }
                        .buttonStyle(ScrollButtonStyle(.gold))
                        .disabled(state.gold < netCost)
                    }

                    Button {
                        SoundEngine.shared.play(.coinTrade)
                        screen = .hub
                    } label: {
                        Text("Don't Buy").frame(width: 160)
                    }
                    .buttonStyle(ScrollButtonStyle(.skyBlue))
                }
                .frame(maxWidth: .infinity)
            }
            .frame(width: 470)
        }
    }

    private func specRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(MaritimeTheme.bodyFont(13, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark).frame(width: 155, alignment: .leading)
            Text(value).font(MaritimeTheme.displayFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
        }
    }

    private func resetDialogue() {
        let maxHP = state.ship.maxHull(with: state.ownedItems)
        if state.ship.currentHull < maxHP {
            dialogue = "Ahoy, Captain! Those splintered strakes on \(state.ship.name) took a pounding. Shall my carpenters patch her hull or fit fresh brass guns?"
        } else if let offer = state.currentPort?.shipyardOffer {
            dialogue = "Welcome to \(portName) Drydock! We have a freshly caulked \(offer.shipClass.displayName) waiting on the slipway alongside heavy naval ordnance."
        } else {
            dialogue = "Welcome to \(portName) Shipyard, Captain! Inspect our brass cannon foundry and munitions magazine before putting out to sea."
        }
    }

    private func closeScene() { if let onClose { onClose() } else { controller.closeBuildingModal() } }
}

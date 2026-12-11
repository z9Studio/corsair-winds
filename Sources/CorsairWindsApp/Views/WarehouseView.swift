import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box Warehouse: Quartermaster dialog + scroll-stepper cargo transfer ledger.
public struct WarehouseView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    var onClose: (() -> Void)?

    @State private var quantities: [Commodity: Int] = [:]
    @State private var speech: String = ""

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    private var portName: String { PortCatalog.definition(for: state.currentPortID).name }
    private var ownsHere: Bool { state.warehouse.ownedPortIDs.contains(state.currentPortID) }

    public var body: some View {
        VStack(spacing: 12) {
            topQuartermasterBox
            bottomVaultBox
        }
        .onAppear { resetSpeech() }
        .onChange(of: state.currentPortID) { _, _ in
            quantities = [:]
            resetSpeech()
        }
    }

    private var topQuartermasterBox: some View {
        let used = state.warehouse.usedCapacity(in: state.currentPortID)
        let heat = state.warehouse.contrabandWeeksByPort[state.currentPortID] ?? 0

        return WoodParchmentBox(padding: 18, seed: 57) {
            HStack(alignment: .center, spacing: 22) {
                OvalPortraitFrame(artKey: "npc_merchant", width: 104, height: 122, showBottomScrolls: false)
                    .padding(.leading, 6)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Spacer()
                        ScrollRibbonHeader(title: "\(portName) Warehouse", fontSize: 17, minWidth: 225, arched: false)
                        Spacer()
                    }
                    TypewriterDialogueView(speech, fontSize: 13.5)
                    if ownsHere {
                        Text("Vault Capacity: \(used) / \(WarehouseState.capacityPerPort) crates • Upkeep: 1.5%/mo\(heat > 0 ? " • Contraband Heat: \(heat)w" : "")")
                            .font(MaritimeTheme.numberFont(12, weight: .bold))
                            .foregroundStyle(heat > 3 ? MaritimeTheme.inkCrimson : MaritimeTheme.inkEmerald)
                    } else {
                        Text("Deed Price: \(WarehouseState.purchasePrice.goldFormatted) Gold • Capacity: \(WarehouseState.capacityPerPort) crates")
                            .font(MaritimeTheme.displayFont(13.5, weight: .bold))
                            .foregroundStyle(MaritimeTheme.inkCrimson)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
        .frame(width: 710)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bottomVaultBox: some View {
        WoodParchmentBox(padding: 18, seed: 59) {
            if !ownsHere {
                VStack(spacing: 12) {
                    Button {
                        controller.mutateState { s, _ in
                            try FinanceEngine.buyWarehouse(state: &s)
                            SoundEngine.shared.play(.coinTrade)
                            speech = "Here are the iron keys to your new \(portName) Warehouse, Captain! Stack cheap goods here until prices soar."
                            return nil
                        }
                    } label: {
                        Text("Buy Warehouse (\(WarehouseState.purchasePrice.goldFormatted)g)").frame(width: 270)
                    }
                    .buttonStyle(ScrollButtonStyle(.gold))
                    .disabled(state.gold < WarehouseState.purchasePrice)

                    Button(action: closeScene) {
                        Text("Leave").frame(width: 120)
                    }
                    .buttonStyle(ScrollButtonStyle(.gold))
                    .keyboardShortcut(.escape, modifiers: [])
                }
                .frame(maxWidth: .infinity)
            } else {
                ownedTransferLedger
            }
        }
        .frame(width: ownsHere ? 710 : 520)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var ownedTransferLedger: some View {
        let freeVault = WarehouseState.capacityPerPort - state.warehouse.usedCapacity(in: state.currentPortID)
        let hasLoads = quantities.values.contains { $0 > 0 }
        let hasStores = quantities.values.contains { $0 < 0 }

        return VStack(spacing: 6) {
            HStack(spacing: 0) {
                Text("Commodity").frame(width: 185, alignment: .leading)
                Text("On Ship").frame(width: 85, alignment: .trailing)
                Text("In Vault").frame(width: 85, alignment: .trailing)
                Spacer()
                Text("← Ship  |  Vault →").frame(width: 148, alignment: .center)
            }
            .font(MaritimeTheme.bodyFont(11.5, weight: .bold))
            .foregroundStyle(MaritimeTheme.inkMuted)

            ForEach(Commodity.allCases) { good in
                let shipQty = state.ship.quantity(of: good)
                let vaultQty = state.warehouse.quantity(of: good, in: state.currentPortID)
                let maxLoad = min(vaultQty, state.ship.availableCargoSlots)
                let maxStore = min(shipQty, freeVault)
                HStack(spacing: 0) {
                    HStack(spacing: 8) {
                        ArtImageView(good.artKey, fallbackSymbol: "shippingbox.fill").frame(width: 24, height: 24).clipShape(RoundedRectangle(cornerRadius: 4)).allowsHitTesting(false)
                        Text(good.displayName).font(MaritimeTheme.displayFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
                    }
                    .frame(width: 185, alignment: .leading)
                    Text("\(shipQty)").font(MaritimeTheme.numberFont(13, weight: .bold)).foregroundStyle(shipQty > 0 ? MaritimeTheme.inkDark : MaritimeTheme.inkMuted).frame(width: 85, alignment: .trailing)
                    Text("\(vaultQty)").font(MaritimeTheme.numberFont(13, weight: .bold)).foregroundStyle(vaultQty > 0 ? MaritimeTheme.inkEmerald : MaritimeTheme.inkMuted).frame(width: 85, alignment: .trailing)
                    Spacer()
                    DirectionalTradeStepper(
                        delta: Binding(get: { quantities[good, default: 0] }, set: { quantities[good] = $0 }),
                        maxLeft: maxLoad,
                        maxRight: maxStore,
                        leftTag: "Load to Ship",
                        rightTag: "Store in Vault",
                        step: max(maxLoad, maxStore) >= 40 ? 5 : 1
                    )
                }
            }

            Divider().overlay(MaritimeTheme.inkDark.opacity(0.35)).padding(.vertical, 2)

            HStack(spacing: 10) {
                TwoColorCargoGauge(ship: state.ship, ownedItems: state.ownedItems)
                Spacer()
                Button("Store in Vault") { transferCargo(toVault: true) }.buttonStyle(ScrollButtonStyle(.gold)).disabled(!hasStores || freeVault == 0)
                Button("Load to Ship") { transferCargo(toVault: false) }.buttonStyle(ScrollButtonStyle(.skyBlue)).disabled(!hasLoads || state.ship.availableCargoSlots == 0)
                Button(action: closeScene) { Text("Leave").frame(width: 80) }.buttonStyle(ScrollButtonStyle(.gold)).keyboardShortcut(.escape, modifiers: [])
            }
        }
    }

    private func transferCargo(toVault: Bool) {
        controller.mutateState { s, _ in
            var moved = 0
            var cleared: [Commodity] = []
            for good in Commodity.allCases {
                let delta = quantities[good, default: 0]
                if toVault, delta < 0 {
                    let free = WarehouseState.capacityPerPort - s.warehouse.usedCapacity(in: s.currentPortID)
                    let qty = min(-delta, min(s.ship.quantity(of: good), free))
                    if qty > 0 { try FinanceEngine.storeInWarehouse(commodity: good, quantity: qty, state: &s); moved += qty }
                    cleared.append(good)
                } else if !toVault, delta > 0 {
                    let qty = min(delta, min(s.warehouse.quantity(of: good, in: s.currentPortID), s.ship.availableCargoSlots))
                    if qty > 0 { try FinanceEngine.retrieveFromWarehouse(commodity: good, quantity: qty, state: &s); moved += qty }
                    cleared.append(good)
                }
            }
            for good in cleared { quantities[good] = 0 }
            if moved > 0 {
                SoundEngine.shared.play(.coinTrade)
                speech = toVault ? "Locked \(moved) crates inside your stone vaults, Captain!" : "Hauled \(moved) crates aboard \(s.ship.name)!"
            }
            return nil
        }
    }

    private func resetSpeech() {
        speech = ownsHere
            ? "Your \(portName) vaults stand guarded day and night, Captain. Click any quantity box to stash or load cargo!"
            : "Looking for private stone vaults in \(portName), Captain? For 12,000 Gold you can stockpile 250 crates off your deck and wait for peak market surges."
    }

    private func closeScene() { if let onClose { onClose() } else { controller.closeBuildingModal() } }
}

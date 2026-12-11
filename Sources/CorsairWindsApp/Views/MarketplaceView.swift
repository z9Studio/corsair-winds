import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box Marketplace: Harbor Merchant greeting box + scroll-stepper commodity ledger & cargo bar.
public struct MarketplaceView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    var onClose: (() -> Void)?

    @State private var quantities: [Commodity: Int] = [:]
    @State private var merchantSpeech: String = ""

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    private var portDef: PortDefinition { PortCatalog.definition(for: state.currentPortID) }
    private var port: PortState? { state.currentPort }

    public var body: some View {
        VStack(spacing: 8) {
            topMerchantBox
            bottomMarketLedgerBox
        }
        .onAppear { resetSpeech() }
        .onChange(of: state.currentPortID) { _, _ in
            quantities = [:]
            resetSpeech()
        }
    }

    private var topMerchantBox: some View {
        WoodParchmentBox(padding: 12, seed: 41) {
            HStack(alignment: .center, spacing: 18) {
                OvalPortraitFrame(artKey: "npc_merchant", width: 82, height: 96, showBottomScrolls: false)
                    .padding(.leading, 6)

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Spacer()
                        ScrollRibbonHeader(title: "\(portDef.name) Market", fontSize: 16.5, minWidth: 210, arched: false)
                        Spacer()
                    }
                    TypewriterDialogueView(merchantSpeech, fontSize: 13)
                    Text("Click ← to Buy into Ship, → to Sell from Ship (only lit when owned), or click the box for Max.")
                        .font(MaritimeTheme.bodyFont(11, weight: .semibold))
                        .foregroundStyle(MaritimeTheme.inkMuted)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
        .frame(width: 735)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bottomMarketLedgerBox: some View {
        let hasBuys = quantities.values.contains { $0 > 0 }
        let hasSells = quantities.values.contains { $0 < 0 }
        let hasCargo = state.ship.usedCargoSlots > 0

        return WoodParchmentBox(padding: 12, seed: 43) {
            VStack(spacing: 3.5) {
                HStack(spacing: 0) {
                    Text("Commodity").frame(width: 175, alignment: .leading)
                    Text("Buy").frame(width: 74, alignment: .trailing)
                    Text("Sell").frame(width: 74, alignment: .trailing)
                    Text("Stock").frame(width: 58, alignment: .trailing)
                    Text("Ship").frame(width: 54, alignment: .trailing)
                    Spacer()
                    Text("← Buy  |  Sell →").frame(width: 148, alignment: .center)
                }
                .font(MaritimeTheme.bodyFont(11.5, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkMuted)

                ForEach(Commodity.allCases) { good in
                    if let entry = port?.market[good] {
                        commodityRow(good: good, entry: entry)
                    }
                }

                Divider().overlay(MaritimeTheme.inkDark.opacity(0.35)).padding(.vertical, 2)

                HStack(spacing: 10) {
                    TwoColorCargoGauge(ship: state.ship, ownedItems: state.ownedItems)
                    Spacer()

                    Button("Buy") { executeBatchTrade(buy: true) }
                        .buttonStyle(ScrollButtonStyle(.gold))
                        .disabled(!hasBuys)

                    Button("Sell") { executeBatchTrade(buy: false) }
                        .buttonStyle(ScrollButtonStyle(.gold))
                        .disabled(!hasSells)

                    Button("Sell All") { sellAllCargo() }
                        .buttonStyle(ScrollButtonStyle(.skyBlue))
                        .disabled(!hasCargo)

                    Button(action: closeScene) {
                        Text("Leave").frame(width: 74)
                    }
                    .buttonStyle(ScrollButtonStyle(.gold))
                    .keyboardShortcut(.escape, modifiers: [])
                }
            }
        }
        .frame(width: 740)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func commodityRow(good: Commodity, entry: PortMarketEntry) -> some View {
        let unlocked = state.unlockedCommodities.contains(good)
        let owned = state.ship.quantity(of: good)
        let buyUnit = EconomyEngine.effectiveBuyPrice(state: state, commodity: good, basePrice: entry.price)
        let sellUnit = EconomyEngine.effectiveSellPrice(state: state, commodity: good, basePrice: entry.price)
        let maxBuy = unlocked ? min(state.ship.availableCargoSlots, min(entry.stock, state.gold / max(1, buyUnit))) : 0
        let maxStep = max(owned, maxBuy)

        return HStack(spacing: 0) {
            HStack(spacing: 8) {
                ArtImageView(good.artKey, fallbackSymbol: "shippingbox.fill")
                    .frame(width: 26, height: 26)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(MaritimeTheme.inkDark.opacity(0.8), lineWidth: 1))
                    .allowsHitTesting(false)

                Text(good.displayName)
                    .font(MaritimeTheme.displayFont(13.5, weight: .bold))
                    .foregroundStyle(unlocked ? MaritimeTheme.inkDark : MaritimeTheme.inkMuted)

                if entry.isContraband {
                    Text("SMUGGLE")
                        .font(MaritimeTheme.bodyFont(8.5, weight: .heavy))
                        .foregroundStyle(MaritimeTheme.inkCrimson)
                }
            }
            .frame(width: 175, alignment: .leading)

            Text(unlocked ? "\(buyUnit.goldFormatted)" : "Locked")
                .font(MaritimeTheme.numberFont(13, weight: .bold))
                .foregroundStyle(unlocked ? priceColor(for: good, entry: entry) : MaritimeTheme.inkMuted)
                .frame(width: 74, alignment: .trailing)

            Text(unlocked ? "\(sellUnit.goldFormatted)" : "—")
                .font(MaritimeTheme.numberFont(13, weight: .semibold))
                .foregroundStyle(MaritimeTheme.inkDark)
                .frame(width: 74, alignment: .trailing)

            Text(unlocked ? "\(entry.stock)" : "—")
                .font(MaritimeTheme.numberFont(12.5))
                .foregroundStyle(MaritimeTheme.inkMuted)
                .frame(width: 58, alignment: .trailing)

            Text("\(owned)")
                .font(MaritimeTheme.numberFont(13, weight: .bold))
                .foregroundStyle(owned > 0 ? MaritimeTheme.inkEmerald : MaritimeTheme.inkMuted)
                .frame(width: 54, alignment: .trailing)

            Spacer()

            if unlocked {
                DirectionalTradeStepper(
                    delta: Binding(get: { quantities[good, default: 0] }, set: { quantities[good] = $0 }),
                    maxLeft: maxBuy,
                    maxRight: owned,
                    leftTag: "Buy",
                    rightTag: "Sell",
                    step: maxStep >= 40 ? 5 : 1
                )
            } else {
                Text("Royal Charter Required")
                    .font(MaritimeTheme.bodyFont(11, weight: .semibold))
                    .foregroundStyle(MaritimeTheme.inkMuted)
                    .frame(width: 148, alignment: .center)
            }
        }
        .padding(.vertical, 1.5)
    }

    private func executeBatchTrade(buy: Bool) {
        var moved = 0
        for good in Commodity.allCases {
            let delta = quantities[good, default: 0]
            guard let live = controller.state, let entry = live.currentPort?.market[good] else { continue }
            if buy, delta > 0 {
                let unit = EconomyEngine.effectiveBuyPrice(state: live, commodity: good, basePrice: entry.price)
                let cap = min(delta, min(live.ship.availableCargoSlots, min(entry.stock, live.gold / max(1, unit))))
                if cap > 0 {
                    let before = live.ship.quantity(of: good)
                    controller.performTrade(buy: true, commodity: good, quantity: cap)
                    moved += max(0, (controller.state?.ship.quantity(of: good) ?? before) - before)
                }
                quantities[good] = 0
            } else if !buy, delta < 0 {
                let before = live.ship.quantity(of: good)
                let cap = min(-delta, before)
                if cap > 0 {
                    controller.performTrade(buy: false, commodity: good, quantity: cap)
                    moved += max(0, before - (controller.state?.ship.quantity(of: good) ?? before))
                }
                quantities[good] = 0
            }
        }
        if moved > 0 {
            merchantSpeech = buy
                ? "Stowed \(moved) crates snugly into your hold, Captain! May fair winds double your margin."
                : "Pleasure doing business! \(moved) crates unloaded onto the \(portDef.name) wharf."
        }
    }

    private func sellAllCargo() {
        var totalCrates = 0
        for good in Commodity.allCases {
            let owned = state.ship.quantity(of: good)
            if owned > 0 {
                controller.performTrade(buy: false, commodity: good, quantity: owned)
                totalCrates += owned
            }
        }
        quantities = [:]
        if totalCrates > 0 {
            merchantSpeech = "Cleared your entire hold—\(totalCrates) crates weighed and paid in clinking gold!"
        }
    }

    private func resetSpeech() {
        if let event = port?.activeEvent, event != .none {
            merchantSpeech = "Big news on the \(portDef.name) exchange: \(event.displayName)! \(event.marketImpactSummary)"
        } else {
            let exp = portDef.exports.map(\.displayName).joined(separator: " and ")
            let imp = portDef.imports.map(\.displayName).joined(separator: " and ")
            merchantSpeech = "Welcome to \(portDef.name) Market, Captain! Our warehouses overflow with cheap \(exp), and buyers pay handsomely for \(imp)."
        }
    }

    private func priceColor(for good: Commodity, entry: PortMarketEntry) -> Color {
        let low = entry.isContraband ? (good.contrabandMinPrice ?? good.minPrice) : good.minPrice
        let high = entry.isContraband ? (good.contrabandMaxPrice ?? good.maxPrice) : good.maxPrice
        let ratio = Double(entry.price - low) / Double(max(1, high - low))
        return ratio <= 0.32 ? MaritimeTheme.inkEmerald : (ratio >= 0.72 ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
    }

    private func closeScene() { if let onClose { onClose() } else { controller.closeBuildingModal() } }
}

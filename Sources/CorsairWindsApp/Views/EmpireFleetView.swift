import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Empire tab fleet section: convoy rows (reroute / sell) and the "Commission convoy" form.
struct EmpireFleetView: View {
    @ObservedObject var controller: GameController
    let state: GameState

    @State private var shipClass: ShipClass = .schooner
    @State private var buyPortID = ""
    @State private var sellPortID = ""
    @State private var commodity: Commodity = .sugar

    private var ports: [String] { EmpireEngine.charterPortIDs(state) }
    private var goods: [Commodity] { Commodity.allCases.filter { state.unlockedCommodities.contains($0) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            EmpireDrawerView.sectionTitle("Merchant Fleet · \(state.empire.convoys.count) / \(EmpireEngine.maxConvoys) ships")
            if state.empire.convoys.isEmpty {
                EmpireDrawerView.note("No convoys yet. Commission one below to run a route every week.")
            }
            ForEach(state.empire.convoys) { convoy in
                convoyRow(convoy)
            }
            Divider().overlay(MaritimeTheme.inkDark.opacity(0.35))
            routeForm
        }
        .onAppear {
            if buyPortID.isEmpty { buyPortID = ports.first ?? "" }
            if sellPortID.isEmpty { sellPortID = ports.dropFirst().first ?? ports.first ?? "" }
            if !goods.contains(commodity), let first = goods.first { commodity = first }
        }
    }

    private func convoyRow(_ convoy: Convoy) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text("\(convoy.shipClass.displayName): \(convoy.commodity.displayName), \(name(convoy.buyPortID)) to \(name(convoy.sellPortID))")
                    .font(MaritimeTheme.displayFont(12.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
                Text("Last week \(convoy.lastProfit >= 0 ? "+" : "")\(convoy.lastProfit.goldFormatted)g · \(convoy.lastStatus) · raid risk \(Int((EmpireEngine.raidChance(for: convoy, state: state) * 100).rounded()))%")
                    .font(MaritimeTheme.numberFont(11.5, weight: .semibold))
                    .foregroundStyle(convoy.lastStatus == "Raided" ? MaritimeTheme.inkCrimson : MaritimeTheme.inkMuted)
            }
            Spacer()
            Button("Reroute") {
                act { try EmpireEngine.reassignConvoy(id: convoy.id, buyPortID: buyPortID, sellPortID: sellPortID, commodity: commodity, state: &$0) }
            }
            .buttonStyle(ScrollButtonStyle(.parchment, compact: true))
            .help("Send this ship on the route chosen in the form below.")
            Button("Sell \((convoy.shipClass.basePrice / 2).goldFormatted)g") {
                act { EmpireEngine.sellConvoy(id: convoy.id, state: &$0) }
            }
            .buttonStyle(ScrollButtonStyle(.crimson, compact: true))
        }
    }

    private var routeForm: some View {
        let cost = shipClass.basePrice + EmpireEngine.captainFee
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                parchmentMenu("Ship", "\(shipClass.displayName) (\(shipClass.baseCargo) crates)", ShipClass.allCases, { "\($0.displayName) (\($0.baseCargo) crates)" }) { shipClass = $0 }
                parchmentMenu("Goods", commodity.displayName, goods, { $0.displayName }) { commodity = $0 }
            }
            HStack(spacing: 10) {
                parchmentMenu("Buy at", name(buyPortID), ports, name) { buyPortID = $0 }
                parchmentMenu("Sell at", name(sellPortID), ports, name) { sellPortID = $0 }
            }
            Button("Commission convoy (\(cost.goldFormatted)g)") {
                act { try EmpireEngine.commissionConvoy(shipClass: shipClass, buyPortID: buyPortID, sellPortID: sellPortID, commodity: commodity, state: &$0) }
            }
            .buttonStyle(ScrollButtonStyle(.gold))
            .disabled(state.gold < cost || state.empire.convoys.count >= EmpireEngine.maxConvoys)
        }
    }

    /// Ink-on-parchment dropdown; the native menu Picker renders white text under the app's dark scheme.
    private func parchmentMenu<T: Hashable>(_ title: String, _ current: String, _ options: [T], _ label: @escaping (T) -> String, select: @escaping (T) -> Void) -> some View {
        HStack(spacing: 6) {
            Text(title).font(MaritimeTheme.bodyFont(12, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
            Menu {
                ForEach(options, id: \.self) { option in Button(label(option)) { select(option) } }
            } label: {
                HStack {
                    Text(current).font(MaritimeTheme.bodyFont(12, weight: .semibold)).foregroundStyle(MaritimeTheme.inkDark).lineLimit(1)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted)
                }
                .padding(.horizontal, 8).frame(height: 22)
                .background(RoundedRectangle(cornerRadius: 3).fill(MaritimeTheme.parchmentMid.opacity(0.65)))
                .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(MaritimeTheme.inkDark.opacity(0.6), lineWidth: 1))
                .contentShape(Rectangle())
            }
            .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden)
        }
    }

    private func name(_ portID: String) -> String { PortCatalog.definition(for: portID).name }

    private func act(_ change: @escaping (inout GameState) throws -> Void) {
        controller.mutateState { s, _ in
            try change(&s)
            SoundEngine.shared.play(.coinTrade)
            return nil
        }
    }
}

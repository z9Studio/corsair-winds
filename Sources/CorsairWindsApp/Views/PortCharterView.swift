import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

extension MerchantHouse {
    var inkColor: Color {
        switch self {
        case .vanDoorn: return MaritimeTheme.amberGlow
        case .casaMedina: return MaritimeTheme.inkCrimson
        case .whitcombe: return MaritimeTheme.oceanAccent
        }
    }
}

/// The current port's charter: 10 share pips by owner, price, dividend and buy / buy-out / sell.
struct PortCharterView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let onBack: () -> Void

    private var portID: String { state.currentPortID }
    private var charter: PortCharter { state.empire.charter(for: portID) }
    private var price: Int { EmpireEngine.sharePrice(for: portID, state: state) }

    var body: some View {
        WoodParchmentBox(padding: 16, seed: 47) {
            VStack(spacing: 12) {
                ScrollRibbonHeader(title: "\(PortCatalog.definition(for: portID).name) Charter", fontSize: 17, minWidth: 240, arched: false)
                pips
                legend
                VStack(spacing: 4) {
                    detail("Share price", "\(price.goldFormatted)g  (buy-out \((price * 2).goldFormatted)g, sells for \((price * 7 / 10).goldFormatted)g)")
                    detail("Your dividend", "\((charter.playerShares * EmpireEngine.weeklyDividendPerShare(for: portID, state: state)).goldFormatted)g a week\(EmpireEngine.isDisrupted(portID, state: state) ? " (suspended by \(state.currentPort?.activeEvent.displayName ?? "unrest"))" : "")")
                    detail("Perks", charter.playerShares >= 3 ? "Harbor dues waived; export goods restocked faster." : "Hold 3 shares to waive harbor dues and boost exports.")
                    detail("Lordship", "Majorities: \(EmpireEngine.majorityPortIDs(state).count) / \(EmpireEngine.lordMajorityGoal(state)) ports")
                }
                HStack(spacing: 12) {
                    action("Buy Share", .gold, enabled: charter.freeShares > 0 && state.gold >= price) { try EmpireEngine.buyShare(state: &$0) }
                    action("Buy Out", .crimson, enabled: charter.freeShares == 0 && charter.buyoutTarget != nil && state.gold >= price * 2) { try EmpireEngine.buyOutShare(state: &$0) }
                    action("Sell Share", .parchment, enabled: charter.playerShares > 0) { try EmpireEngine.sellShare(state: &$0) }
                    Button("Back to Market", action: onBack).buttonStyle(ScrollButtonStyle(.skyBlue)).keyboardShortcut(.escape, modifiers: [])
                }
            }
        }
        .frame(width: 640)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var pips: some View {
        let owners: [Color] = Array(repeating: MaritimeTheme.inkEmerald, count: charter.playerShares)
            + MerchantHouse.allCases.flatMap { Array(repeating: $0.inkColor, count: charter.shares(of: $0)) }
        return HStack(spacing: 8) {
            ForEach(0..<PortCharter.totalShares, id: \.self) { idx in
                Circle()
                    .fill(idx < owners.count ? owners[idx] : MaritimeTheme.parchmentDark.opacity(0.4))
                    .frame(width: 26, height: 26)
                    .overlay(Circle().strokeBorder(MaritimeTheme.inkDark, lineWidth: 1.3))
            }
        }
        .accessibilityLabel("\(charter.playerShares) of 10 shares yours, \(charter.freeShares) unsold")
    }

    private var legend: some View {
        HStack(spacing: 14) {
            legendItem("You", MaritimeTheme.inkEmerald, charter.playerShares)
            ForEach(MerchantHouse.allCases) { legendItem($0.displayName, $0.inkColor, charter.shares(of: $0)) }
            legendItem("Unsold", MaritimeTheme.parchmentDark, charter.freeShares)
        }
    }

    private func legendItem(_ name: String, _ color: Color, _ count: Int) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text("\(name) \(count)").font(MaritimeTheme.bodyFont(12, weight: .semibold)).foregroundStyle(MaritimeTheme.inkDark)
        }
    }

    private func detail(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label).font(MaritimeTheme.displayFont(13, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted).frame(width: 110, alignment: .leading)
            Text(value).font(MaritimeTheme.numberFont(13, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
            Spacer(minLength: 0)
        }
    }

    private func action(_ title: String, _ variant: ScrollButtonStyle.Variant, enabled: Bool, _ deal: @escaping (inout GameState) throws -> Void) -> some View {
        Button(title) {
            controller.mutateState { s, _ in
                try deal(&s)
                SoundEngine.shared.play(.coinTrade)
                return nil
            }
        }
        .buttonStyle(ScrollButtonStyle(variant))
        .disabled(!enabled)
    }
}

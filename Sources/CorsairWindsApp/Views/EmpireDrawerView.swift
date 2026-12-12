import SwiftUI
import CorsairWindsCore

/// Captain drawer Empire tab (Free Trade): charter holdings, rival houses and the hired fleet.
struct EmpireDrawerView: View {
    @ObservedObject var controller: GameController
    let state: GameState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                holdings
                rivals
                EmpireFleetView(controller: controller, state: state)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var holdings: some View {
        let held = state.empire.charters.filter { $0.value.playerShares > 0 }.sorted { $0.key < $1.key }
        let weekly = held.reduce(0) { $0 + $1.value.playerShares * EmpireEngine.weeklyDividendPerShare(for: $1.key, state: state) }
        return VStack(alignment: .leading, spacing: 4) {
            Self.sectionTitle("Holdings · \(EmpireEngine.majorityPortIDs(state).count) / \(EmpireEngine.lordMajorityGoal(state)) majorities for Lordship · +\(weekly.goldFormatted)g a week")
            if held.isEmpty {
                Self.note("No charter shares yet. Open Port Charter from any free harbor's Marketplace.")
            }
            ForEach(held, id: \.key) { portID, charter in
                HStack {
                    Text(PortCatalog.definition(for: portID).name).font(MaritimeTheme.displayFont(13, weight: .bold)).frame(width: 150, alignment: .leading)
                    Text("\(charter.playerShares)/\(PortCharter.totalShares) shares").font(MaritimeTheme.numberFont(12.5, weight: .bold)).frame(width: 100, alignment: .leading)
                    if charter.playerHasMajority {
                        Text("MAJORITY").font(MaritimeTheme.bodyFont(10, weight: .heavy)).foregroundStyle(MaritimeTheme.inkEmerald)
                    }
                    Spacer()
                    Text(EmpireEngine.isDisrupted(portID, state: state) ? "suspended" : "+\((charter.playerShares * EmpireEngine.weeklyDividendPerShare(for: portID, state: state)).goldFormatted)g/wk")
                        .font(MaritimeTheme.numberFont(12.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkEmerald)
                }
                .foregroundStyle(MaritimeTheme.inkDark)
            }
        }
    }

    private var rivals: some View {
        VStack(alignment: .leading, spacing: 4) {
            Self.sectionTitle("Rival Houses")
            ForEach(MerchantHouse.allCases) { house in
                let shares = state.empire.charters.values.reduce(0) { $0 + $1.shares(of: house) }
                let majorities = state.empire.charters.values.filter { $0.shares(of: house) >= PortCharter.majority }.count
                HStack {
                    Circle().fill(house.inkColor).frame(width: 10, height: 10)
                    Text(house.displayName).font(MaritimeTheme.displayFont(13, weight: .bold)).frame(width: 140, alignment: .leading)
                    Text("Treasury \(state.empire.treasuries[house, default: 0].goldFormatted)g").frame(width: 170, alignment: .leading)
                    Text("\(shares) shares · \(majorities) majorities")
                    Spacer()
                }
                .font(MaritimeTheme.numberFont(12.5, weight: .semibold))
                .foregroundStyle(MaritimeTheme.inkDark)
            }
        }
    }

    static func sectionTitle(_ text: String) -> some View {
        Text(text).font(MaritimeTheme.displayFont(14, weight: .bold)).foregroundStyle(MaritimeTheme.inkCrimson)
    }

    static func note(_ text: String) -> some View {
        Text(text).font(MaritimeTheme.bodyFont(12)).foregroundStyle(MaritimeTheme.inkMuted)
    }
}

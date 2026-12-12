import SwiftUI
import CorsairWindsCore

extension CaptainDrawerModalView {
    func questProgressText(_ quest: Quest) -> String {
        switch quest.kind {
        case .amassWealth: return "Net Worth: \(state.netWorth.goldFormatted) / \(quest.requiredQuantity.goldFormatted) Gold"
        case .huntPirates, .huntNemesis, .liberatePort: return "Progress: \(quest.progressCount) / \(quest.requiredQuantity)"
        case .deliverGoods, .deliverDispatch, .gatherIntel: return "Required: \(quest.requiredQuantity)"
        }
    }

    func statLine(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(MaritimeTheme.displayFont(13, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted).frame(width: 135, alignment: .leading)
            Text(value).font(MaritimeTheme.numberFont(14, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
        }
    }
}

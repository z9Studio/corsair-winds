import CoreGraphics
import Foundation
import SwiftUI
import CorsairWindsCore

struct HarborBadgeInfo {
    let text: String
    let tint: Color
    let isUrgent: Bool
}

enum HarborLayoutCatalog {
    static func hotspotSize(for building: BuildingType) -> CGSize {
        switch building {
        case .governor, .marketplace, .shipyard, .alehouse:
            return CGSize(width: 148, height: 96)
        case .bank, .moneylender, .warehouse:
            return CGSize(width: 128, height: 86)
        }
    }

    static func normalizedPoint(for building: BuildingType, artKey: String) -> CGPoint {
        switch artKey {
        case "harbor_british":
            switch building {
            case .governor: return CGPoint(x: 0.41, y: 0.23)
            case .bank: return CGPoint(x: 0.19, y: 0.34)
            case .moneylender: return CGPoint(x: 0.19, y: 0.70)
            case .marketplace: return CGPoint(x: 0.44, y: 0.54)
            case .shipyard: return CGPoint(x: 0.44, y: 0.77)
            case .alehouse: return CGPoint(x: 0.68, y: 0.56)
            case .warehouse: return CGPoint(x: 0.89, y: 0.61)
            }
        case "harbor_spanish":
            switch building {
            case .governor: return CGPoint(x: 0.48, y: 0.22)
            case .bank: return CGPoint(x: 0.13, y: 0.27)
            case .moneylender: return CGPoint(x: 0.13, y: 0.52)
            case .shipyard: return CGPoint(x: 0.30, y: 0.73)
            case .marketplace: return CGPoint(x: 0.55, y: 0.50)
            case .alehouse: return CGPoint(x: 0.74, y: 0.41)
            case .warehouse: return CGPoint(x: 0.83, y: 0.60)
            }
        case "harbor_french_dutch":
            switch building {
            case .governor: return CGPoint(x: 0.39, y: 0.22)
            case .bank: return CGPoint(x: 0.18, y: 0.38)
            case .moneylender: return CGPoint(x: 0.37, y: 0.47)
            case .shipyard: return CGPoint(x: 0.24, y: 0.68)
            case .marketplace: return CGPoint(x: 0.54, y: 0.61)
            case .alehouse: return CGPoint(x: 0.73, y: 0.61)
            case .warehouse: return CGPoint(x: 0.89, y: 0.53)
            }
        default: // harbor_frontier
            switch building {
            case .governor: return CGPoint(x: 0.46, y: 0.27)
            case .bank: return CGPoint(x: 0.17, y: 0.30)
            case .moneylender: return CGPoint(x: 0.27, y: 0.50)
            case .marketplace: return CGPoint(x: 0.50, y: 0.50)
            case .shipyard: return CGPoint(x: 0.34, y: 0.74)
            case .alehouse: return CGPoint(x: 0.71, y: 0.48)
            case .warehouse: return CGPoint(x: 0.84, y: 0.55)
            }
        }
    }

    static func symbolName(for building: BuildingType) -> String {
        switch building {
        case .marketplace: return "basket.fill"
        case .shipyard: return "hammer.fill"
        case .bank: return "building.columns.fill"
        case .moneylender: return "hourglass.bottomhalf.filled"
        case .warehouse: return "shippingbox.fill"
        case .alehouse: return "mug.fill"
        case .governor: return "crown.fill"
        }
    }

    static func badge(for building: BuildingType, state: GameState) -> HarborBadgeInfo? {
        guard let port = state.currentPort else { return nil }
        switch building {
        case .governor:
            let readyCount = state.activeQuests.filter { QuestEngine.canTurnIn($0, state: state) }.count
            if readyCount > 0 {
                return HarborBadgeInfo(text: "Claim Reward!", tint: MaritimeTheme.seaEmerald, isUrgent: true)
            }
            if state.availableSideTaskByPort[state.currentPortID] != nil {
                return HarborBadgeInfo(text: "New Contract", tint: MaritimeTheme.brassBright, isUrgent: false)
            }
            return nil
        case .marketplace:
            if port.activeEvent != .none {
                return HarborBadgeInfo(text: port.activeEvent.displayName, tint: MaritimeTheme.seaEmerald, isUrgent: true)
            }
            return HarborBadgeInfo(text: "Trade Goods", tint: MaritimeTheme.parchmentMuted, isUrgent: false)
        case .shipyard:
            let maxHP = state.ship.maxHull(with: state.ownedItems)
            if state.ship.currentHull < maxHP {
                return HarborBadgeInfo(text: "Needs Repair", tint: MaritimeTheme.crimsonAlert, isUrgent: true)
            }
            if let offer = port.shipyardOffer {
                return HarborBadgeInfo(text: "\(offer.shipClass.displayName) Sale", tint: MaritimeTheme.brassBright, isUrgent: false)
            }
            return nil
        case .alehouse:
            if QuestEngine.activeTavernIntelQuest(at: state.currentPortID, state: state) != nil {
                return HarborBadgeInfo(text: "Covert Contact!", tint: MaritimeTheme.crimsonAlert, isUrgent: true)
            }
            if let item = port.traderItemOffer, !state.ownedItems.contains(item) {
                return HarborBadgeInfo(text: "Relic Trader!", tint: MaritimeTheme.amberGlow, isUrgent: true)
            }
            return HarborBadgeInfo(text: "Rumors", tint: MaritimeTheme.parchmentMuted, isUrgent: false)
        case .bank:
            return state.bankBalance > 0
                ? HarborBadgeInfo(text: state.bankBalance.goldFormatted, tint: MaritimeTheme.seaEmerald, isUrgent: false)
                : nil
        case .moneylender:
            return state.debt > 0
                ? HarborBadgeInfo(text: "Debt \(state.debt.goldFormatted)", tint: MaritimeTheme.crimsonAlert, isUrgent: true)
                : nil
        case .warehouse:
            if state.warehouse.ownedPortIDs.contains(state.currentPortID) {
                let used = state.warehouse.usedCapacity(in: state.currentPortID)
                return HarborBadgeInfo(text: "\(used)/250 Stored", tint: MaritimeTheme.brassBright, isUrgent: false)
            }
            return HarborBadgeInfo(text: "Buy 12,000g", tint: MaritimeTheme.parchmentMuted, isUrgent: false)
        }
    }
}

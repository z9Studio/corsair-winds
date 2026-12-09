import Foundation

public enum BuildingType: String, CaseIterable, Codable, Sendable, Identifiable {
    case marketplace
    case shipyard
    case bank
    case moneylender
    case warehouse
    case alehouse
    case governor

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .marketplace: return "Marketplace"
        case .shipyard: return "Shipyard"
        case .bank: return "Bank"
        case .moneylender: return "Moneylender"
        case .warehouse: return "Warehouse"
        case .alehouse: return "Alehouse"
        case .governor: return "Governor's Palace"
        }
    }

    public var shortName: String {
        switch self {
        case .marketplace: return "Market"
        case .shipyard: return "Shipyard"
        case .bank: return "Bank"
        case .moneylender: return "Lender"
        case .warehouse: return "Warehouse"
        case .alehouse: return "Alehouse"
        case .governor: return "Governor"
        }
    }

    public var artKey: String { "port_\(rawValue)" }
}

public enum RegionalEventKind: String, CaseIterable, Codable, Sendable {
    case none
    case hurricane
    case blockade
    case festival
    case navalWar
    case tradeBoom
    case harvestSurplus

    public var displayName: String {
        switch self {
        case .none: return "Calm Seas"
        case .hurricane: return "Hurricane Aftermath"
        case .blockade: return "Naval Blockade"
        case .festival: return "Grand Carnival"
        case .navalWar: return "Colonial Skirmish"
        case .tradeBoom: return "Merchant Boom"
        case .harvestSurplus: return "Bumper Harvest"
        }
    }

    public var marketImpactSummary: String {
        switch self {
        case .none: return "Standard Caribbean trade flows."
        case .hurricane: return "Timber & Fish surge as the harbor rebuilds."
        case .blockade: return "Arms, Wine & Tobacco command desperate premiums."
        case .festival: return "Sugar, Cocoa, Wine & Textiles are in fierce demand."
        case .navalWar: return "Arms prices soar across the garrison."
        case .tradeBoom: return "Gems & luxury goods fetch record bids."
        case .harvestSurplus: return "Sugar, Cotton & Cocoa sell at steep discounts."
        }
    }
}

public struct PortDefinition: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let name: String
    public let region: String
    public let normalizedX: Double
    public let normalizedY: Double
    public let exports: [Commodity]
    public let imports: [Commodity]

    public init(
        id: String,
        name: String,
        region: String,
        normalizedX: Double,
        normalizedY: Double,
        exports: [Commodity],
        imports: [Commodity]
    ) {
        self.id = id
        self.name = name
        self.region = region
        self.normalizedX = normalizedX
        self.normalizedY = normalizedY
        self.exports = exports
        self.imports = imports
    }
}

public struct PortMarketEntry: Codable, Sendable, Equatable {
    public var price: Int
    public var previousPrice: Int
    public var stock: Int
    public var maxStock: Int
    public var isContraband: Bool

    public init(price: Int, previousPrice: Int, stock: Int, maxStock: Int, isContraband: Bool) {
        self.price = price
        self.previousPrice = previousPrice
        self.stock = stock
        self.maxStock = maxStock
        self.isContraband = isContraband
    }

    public var priceDelta: Int { price - previousPrice }
}

public struct ShipyardOffer: Codable, Sendable, Equatable {
    public var shipClass: ShipClass
    public var trait: ShipTrait
    public var price: Int

    public init(shipClass: ShipClass, trait: ShipTrait, price: Int) {
        self.shipClass = shipClass
        self.trait = trait
        self.price = price
    }
}

public struct PortState: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public var buildings: [BuildingType]
    public var isPirateHeld: Bool
    public var fortStrength: Int
    public var market: [Commodity: PortMarketEntry]
    public var activeEvent: RegionalEventKind
    public var eventWeeksRemaining: Int
    public var shipyardOffer: ShipyardOffer?
    public var traderItemOffer: SpecialItemID?
    public var dockingFee: Int

    public init(
        id: String,
        buildings: [BuildingType],
        isPirateHeld: Bool,
        fortStrength: Int,
        market: [Commodity: PortMarketEntry],
        activeEvent: RegionalEventKind = .none,
        eventWeeksRemaining: Int = 0,
        shipyardOffer: ShipyardOffer? = nil,
        traderItemOffer: SpecialItemID? = nil,
        dockingFee: Int = 40
    ) {
        self.id = id
        self.buildings = buildings
        self.isPirateHeld = isPirateHeld
        self.fortStrength = fortStrength
        self.market = market
        self.activeEvent = activeEvent
        self.eventWeeksRemaining = eventWeeksRemaining
        self.shipyardOffer = shipyardOffer
        self.traderItemOffer = traderItemOffer
        self.dockingFee = dockingFee
    }

    public func hasBuilding(_ building: BuildingType) -> Bool {
        buildings.contains(building)
    }
}

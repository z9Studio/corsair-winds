import Foundation

public enum ShipClass: String, CaseIterable, Codable, Sendable, Identifiable, Comparable {
    case sloop
    case schooner
    case brigantine
    case barque
    case galleon
    case frigate
    case manOWar

    public var id: String { rawValue }

    public var tierIndex: Int {
        switch self {
        case .sloop: return 0
        case .schooner: return 1
        case .brigantine: return 2
        case .barque: return 3
        case .galleon: return 4
        case .frigate: return 5
        case .manOWar: return 6
        }
    }

    public static func < (lhs: ShipClass, rhs: ShipClass) -> Bool {
        lhs.tierIndex < rhs.tierIndex
    }

    public var displayName: String {
        switch self {
        case .sloop: return "Sloop"
        case .schooner: return "Schooner"
        case .brigantine: return "Brigantine"
        case .barque: return "Barque"
        case .galleon: return "Galleon"
        case .frigate: return "Frigate"
        case .manOWar: return "Man-O-War"
        }
    }

    public var baseHull: Int {
        switch self {
        case .sloop: return 30
        case .schooner: return 60
        case .brigantine: return 100
        case .barque: return 200
        case .galleon: return 250
        case .frigate: return 300
        case .manOWar: return 350
        }
    }

    public var baseCargo: Int {
        switch self {
        case .sloop: return 75
        case .schooner: return 125
        case .brigantine: return 200
        case .barque: return 250
        case .galleon: return 300
        case .frigate: return 400
        case .manOWar: return 350
        }
    }

    public var maxGuns: Int {
        switch self {
        case .sloop: return 6
        case .schooner: return 10
        case .brigantine: return 15
        case .barque: return 20
        case .galleon: return 20
        case .frigate: return 25
        case .manOWar: return 30
        }
    }

    /// Real-time cannon reload cycle scaled from original attack speed (15..6).
    public var baseReloadSeconds: Double {
        switch self {
        case .sloop: return 3.6
        case .schooner: return 3.1
        case .brigantine: return 2.8
        case .barque: return 2.5
        case .galleon: return 2.2
        case .frigate: return 1.95
        case .manOWar: return 1.85
        }
    }

    public var basePrice: Int {
        switch self {
        case .sloop: return 30_000
        case .schooner: return 45_000
        case .brigantine: return 100_000
        case .barque: return 235_000
        case .galleon: return 1_000_000
        case .frigate: return 2_000_000
        case .manOWar: return 2_500_000
        }
    }

    /// Monthly crew wage baseline for Option B money sink.
    public var monthlyBaseUpkeep: Int {
        switch self {
        case .sloop: return 220
        case .schooner: return 480
        case .brigantine: return 1_100
        case .barque: return 2_400
        case .galleon: return 6_500
        case .frigate: return 12_500
        case .manOWar: return 18_000
        }
    }

    public var repairCostPerHullPoint: Int {
        switch self {
        case .sloop: return 45
        case .schooner: return 65
        case .brigantine: return 95
        case .barque: return 140
        case .galleon: return 240
        case .frigate: return 340
        case .manOWar: return 450
        }
    }

    public var artKey: String {
        self == .manOWar ? "ship_man_o_war" : "ship_\(rawValue)"
    }
}

public struct PlayerShip: Codable, Sendable, Equatable {
    public static let cargoSlotsPerCannon = 5
    public static let cannonBuyPrice = 1_200
    public static let cannonSellPrice = 750
    public static let upkeepPerCannon = 160

    public var name: String
    public var shipClass: ShipClass
    public var trait: ShipTrait
    public var currentHull: Int
    public var cannons: Int
    public var cargo: [Commodity: Int]
    public var specialAmmo: [SpecialAmmo: Int]

    public init(
        name: String,
        shipClass: ShipClass,
        trait: ShipTrait,
        cannons: Int = 2,
        ownedItems: Set<SpecialItemID> = []
    ) {
        self.name = name
        self.shipClass = shipClass
        self.trait = trait
        self.cannons = min(cannons, shipClass.maxGuns)
        self.cargo = [:]
        self.specialAmmo = [:]
        self.currentHull = 1
        self.currentHull = maxHull(with: ownedItems)
    }

    public func maxHull(with items: Set<SpecialItemID>) -> Int {
        var mult = 1.0
        if trait == .reinforcedOak { mult += 0.20 }
        if items.contains(.necklaceOfSwiftness) || items.contains(.mysteriousNecklace) {
            mult += 0.10
        }
        return Int((Double(shipClass.baseHull) * mult).rounded())
    }

    public var totalCargoCapacity: Int {
        switch trait {
        case .storageHull: return Int((Double(shipClass.baseCargo) * 1.20).rounded())
        case .massiveHull: return Int((Double(shipClass.baseCargo) * 1.40).rounded())
        default: return shipClass.baseCargo
        }
    }

    public var cannonCargoFootprint: Int {
        cannons * Self.cargoSlotsPerCannon
    }

    public var usedCargoSlots: Int {
        cargo.values.reduce(0, +)
    }

    public var availableCargoSlots: Int {
        max(0, totalCargoCapacity - cannonCargoFootprint - usedCargoSlots)
    }

    public var reloadSeconds: Double {
        var mult = 1.0
        if trait == .speedCannon { mult *= 0.80 }
        if trait == .heavyCannon { mult *= 0.70 }
        return max(0.85, shipClass.baseReloadSeconds * mult)
    }

    public func monthlyUpkeep(with items: Set<SpecialItemID>) -> Int {
        let raw = Double(shipClass.monthlyBaseUpkeep + cannons * Self.upkeepPerCannon)
        let discount = items.contains(.quartermasterLedger) ? 0.75 : 1.0
        return Int((raw * discount).rounded())
    }

    public func quantity(of commodity: Commodity) -> Int {
        cargo[commodity] ?? 0
    }

    public func ammoCount(of ammo: SpecialAmmo) -> Int {
        specialAmmo[ammo] ?? 0
    }
}

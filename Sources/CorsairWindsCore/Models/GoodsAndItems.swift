import Foundation

public enum Commodity: String, CaseIterable, Codable, Sendable, Identifiable {
    case fish
    case cotton
    case timber
    case cocoa
    case sugar
    case arms
    case textiles
    case tobacco
    case wine
    case gems

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .fish: return "Fish"
        case .cotton: return "Cotton"
        case .timber: return "Timber"
        case .cocoa: return "Cocoa"
        case .sugar: return "Sugar"
        case .arms: return "Arms"
        case .textiles: return "Textiles"
        case .tobacco: return "Tobacco"
        case .wine: return "Wine"
        case .gems: return "Gems"
        }
    }

    public var minPrice: Int {
        switch self {
        case .fish: return 10
        case .cotton: return 10
        case .timber: return 50
        case .cocoa: return 150
        case .sugar: return 300
        case .arms: return 1_025
        case .textiles: return 2_100
        case .tobacco: return 3_500
        case .wine: return 5_000
        case .gems: return 10_000
        }
    }

    public var maxPrice: Int {
        switch self {
        case .fish: return 90
        case .cotton: return 140
        case .timber: return 200
        case .cocoa: return 525
        case .sugar: return 1_125
        case .arms: return 3_200
        case .textiles: return 6_100
        case .tobacco: return 8_000
        case .wine: return 9_000
        case .gems: return 25_000
        }
    }

    public var contrabandMinPrice: Int? {
        switch self {
        case .tobacco: return 7_000
        case .wine: return 12_000
        default: return nil
        }
    }

    public var contrabandMaxPrice: Int? {
        switch self {
        case .tobacco: return 13_000
        case .wine: return 18_000
        default: return nil
        }
    }

    public var canBeContraband: Bool {
        self == .tobacco || self == .wine
    }

    public var baseStock: Int {
        switch self {
        case .fish, .cotton, .timber: return 180
        case .cocoa, .sugar: return 140
        case .arms, .textiles: return 95
        case .tobacco, .wine: return 75
        case .gems: return 45
        }
    }

    public var initiallyUnlockedInStory: Bool {
        switch self {
        case .fish, .cotton, .timber, .cocoa, .sugar: return true
        case .arms, .textiles, .tobacco, .wine, .gems: return false
        }
    }

    public var artKey: String { "good_\(rawValue)" }
}

public enum SpecialAmmo: String, CaseIterable, Codable, Sendable, Identifiable {
    case firePots
    case chainShot
    case idolBombs

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .firePots: return "Fire Pots"
        case .chainShot: return "Chain Shot"
        case .idolBombs: return "Sun-Idol Bombs"
        }
    }

    public var price: Int {
        switch self {
        case .firePots: return 2_800
        case .chainShot: return 6_500
        case .idolBombs: return 25_000
        }
    }

    public var maxCarry: Int {
        switch self {
        case .firePots: return 12
        case .chainShot: return 10
        case .idolBombs: return 5
        }
    }

    public var cooldownSeconds: Double {
        switch self {
        case .firePots: return 3.0
        case .chainShot: return 4.0
        case .idolBombs: return 8.0
        }
    }

    public var summary: String {
        switch self {
        case .firePots: return "Light incendiary AoE barrage across all enemy hulls."
        case .chainShot: return "Heavy single-target strike against the selected vessel or fort."
        case .idolBombs: return "Devastating AoE blast against all enemies (8s cooldown, max 5)."
        }
    }

    public var artKey: String { "ammo_\(rawValue)" }
}

public enum SpecialItemID: String, CaseIterable, Codable, Sendable, Identifiable {
    case necklaceOfSwiftness
    case ringOfGoodFortune
    case valdesSeal
    case solisCompass
    case moreausSkull
    case mysteriousNecklace
    case merchantsSeal
    case seaMistTotem
    case smugglersCrate
    case marinersAstrolabe
    case masterSpyglass
    case quartermasterLedger

    public var id: String { rawValue }
}

public struct SpecialItemDefinition: Codable, Sendable, Identifiable, Equatable {
    public let id: SpecialItemID
    public let name: String
    public let description: String
    public let price: Int
    public let isSoldByTrader: Bool
    public let artKey: String

    public init(
        id: SpecialItemID,
        name: String,
        description: String,
        price: Int,
        isSoldByTrader: Bool,
        artKey: String
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.isSoldByTrader = isSoldByTrader
        self.artKey = artKey
    }
}

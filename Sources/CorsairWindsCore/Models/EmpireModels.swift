import Foundation

/// The three AI merchant houses competing with the player for port charters.
public enum MerchantHouse: String, CaseIterable, Codable, Sendable, Identifiable {
    case vanDoorn
    case casaMedina
    case whitcombe

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .vanDoorn: return "House Van Doorn"
        case .casaMedina: return "Casa Medina"
        case .whitcombe: return "Whitcombe & Sons"
        }
    }
}

/// Who holds the 10 shares of one port's charter. Unsold shares are the remainder.
public struct PortCharter: Codable, Sendable, Equatable {
    public static let totalShares = 10
    public static let majority = 6

    public var playerShares: Int = 0
    public var houseShares: [MerchantHouse: Int] = [:]

    public init(playerShares: Int = 0, houseShares: [MerchantHouse: Int] = [:]) {
        self.playerShares = playerShares
        self.houseShares = houseShares
    }

    public var soldShares: Int { playerShares + houseShares.values.reduce(0, +) }
    public var freeShares: Int { Self.totalShares - soldShares }
    public var playerHasMajority: Bool { playerShares >= Self.majority }

    public func shares(of house: MerchantHouse) -> Int { houseShares[house] ?? 0 }

    /// The house a buyer takes a share from when none are free: the biggest holder without a majority.
    public var buyoutTarget: MerchantHouse? {
        MerchantHouse.allCases
            .filter { (1..<Self.majority).contains(shares(of: $0)) }
            .max { shares(of: $0) < shares(of: $1) }
    }
}

/// One hired merchant ship running a fixed trade route every week.
public struct Convoy: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public var shipClass: ShipClass
    public var buyPortID: String
    public var sellPortID: String
    public var commodity: Commodity
    public var lastProfit: Int = 0
    public var lastStatus: String = "Fitting out"

    public init(id: UUID = UUID(), shipClass: ShipClass, buyPortID: String, sellPortID: String, commodity: Commodity) {
        self.id = id
        self.shipClass = shipClass
        self.buyPortID = buyPortID
        self.sellPortID = sellPortID
        self.commodity = commodity
    }
}

/// Free Trade late game: port charters, rival houses and hired convoys.
public struct EmpireState: Codable, Sendable, Equatable {
    public static let startingTreasury = 150_000

    public var charters: [String: PortCharter] = [:]
    public var treasuries: [MerchantHouse: Int] = Dictionary(uniqueKeysWithValues: MerchantHouse.allCases.map { ($0, startingTreasury) })
    public var convoys: [Convoy] = []
    public var lordDeclared = false

    public init() {}

    public func charter(for portID: String) -> PortCharter { charters[portID] ?? PortCharter() }
}

public enum EmpireError: Error, LocalizedError, Equatable, Sendable {
    case unavailable
    case noFreeShares
    case noBuyoutTarget
    case noSharesOwned
    case insufficientGold
    case fleetFull
    case invalidRoute

    public var errorDescription: String? {
        switch self {
        case .unavailable: return "Port charters are only traded in free, non-pirate harbors."
        case .noFreeShares: return "Every share of this charter is already held."
        case .noBuyoutTarget: return "No shares here can be bought out."
        case .noSharesOwned: return "You hold no shares in this charter."
        case .insufficientGold: return "Not enough gold aboard for this deal."
        case .fleetFull: return "Your merchant fleet is at its limit of 5 ships."
        case .invalidRoute: return "Choose two different free ports and a chartered commodity."
        }
    }
}

import Foundation

public enum GameMode: String, CaseIterable, Codable, Sendable, Identifiable {
    case story
    case freeTrade

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .story: return "Story Mode"
        case .freeTrade: return "Free Trade"
        }
    }
}

public enum DifficultyRule: String, CaseIterable, Codable, Sendable, Identifiable {
    case standard
    case ironman

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .standard: return "Standard"
        case .ironman: return "Ironman"
        }
    }

    public var summary: String {
        switch self {
        case .standard: return "Manual save slots anytime in port."
        case .ironman: return "Auto-saves every voyage; every storm and raid counts."
        }
    }
}

public struct WarehouseState: Codable, Sendable, Equatable {
    public static let purchasePrice = 12_000
    public static let capacityPerPort = 250
    public static let monthlyStorageRate = 0.015

    public var ownedPortIDs: Set<String>
    public var goodsByPort: [String: [Commodity: Int]]
    public var contrabandWeeksByPort: [String: Int]

    public init(
        ownedPortIDs: Set<String> = [],
        goodsByPort: [String: [Commodity: Int]] = [:],
        contrabandWeeksByPort: [String: Int] = [:]
    ) {
        self.ownedPortIDs = ownedPortIDs
        self.goodsByPort = goodsByPort
        self.contrabandWeeksByPort = contrabandWeeksByPort
    }

    public func usedCapacity(in portID: String) -> Int {
        (goodsByPort[portID] ?? [:]).values.reduce(0, +)
    }

    public func quantity(of commodity: Commodity, in portID: String) -> Int {
        goodsByPort[portID]?[commodity] ?? 0
    }
}

public struct AlehouseRumor: Codable, Sendable, Identifiable, Equatable {
    public let id: UUID
    public let portID: String
    public let portName: String
    public let text: String
    public let weekCreated: Int

    public init(id: UUID = UUID(), portID: String, portName: String, text: String, weekCreated: Int) {
        self.id = id
        self.portID = portID
        self.portName = portName
        self.text = text
        self.weekCreated = weekCreated
    }
}

public enum LogCategory: String, Codable, Sendable {
    case trade
    case finance
    case combat
    case voyage
    case quest
    case contraband
}

public struct GameLogEntry: Codable, Sendable, Identifiable, Equatable {
    public let id: UUID
    public let week: Int
    public let title: String
    public let message: String
    public let category: LogCategory

    public init(id: UUID = UUID(), week: Int, title: String, message: String, category: LogCategory) {
        self.id = id
        self.week = week
        self.title = title
        self.message = message
        self.category = category
    }
}

public struct GameState: Codable, Sendable, Equatable {
    public var seed: UInt64
    public var mode: GameMode
    public var difficulty: DifficultyRule
    public var captainID: CaptainID
    public var captainDisplayName: String
    public var totalWeeks: Int
    public var gold: Int
    public var bankBalance: Int
    public var debt: Int
    public var reputation: Int
    public var currentPortID: String
    public var lastPortID: String?
    public var ship: PlayerShip
    public var activePortIDs: [String]
    public var ports: [String: PortState]
    public var unlockedCommodities: Set<Commodity>
    public var unlockedShipClasses: Set<ShipClass>
    public var ownedItems: Set<SpecialItemID>
    public var warehouse: WarehouseState
    public var activeQuests: [Quest]
    public var availableSideTaskByPort: [String: Quest]
    public var completedQuestIDs: Set<String>
    public var storyChapter: Int
    public var story: StoryProgressState = StoryProgressState()
    public var liberatedPortIDs: Set<String>
    public var rumors: [AlehouseRumor]
    public var combat: CombatState?
    public var pendingDestinationPortID: String?
    public var eventLog: [GameLogEntry]
    public var isVictory: Bool
    public var isGameOver: Bool
    public var gameOverReason: String?

    public var currentYear: Int { 1665 + (totalWeeks / 48) }
    public var currentMonth: Int { ((totalWeeks / 4) % 12) + 1 }
    public var currentWeekOfMonth: Int { (totalWeeks % 4) + 1 }

    public var formattedDate: String {
        let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        return "Wk \(currentWeekOfMonth), \(months[currentMonth - 1]) \(currentYear)"
    }

    public var netWorth: Int {
        let shipValue = ship.shipClass.basePrice / 2 + ship.cannons * PlayerShip.cannonSellPrice
        let cargoValue = ship.cargo.reduce(0) { acc, pair in
            let avgPrice = (pair.key.minPrice + pair.key.maxPrice) / 2
            return acc + pair.value * avgPrice
        }
        return gold + bankBalance + shipValue + cargoValue - debt
    }

    public var currentPort: PortState? {
        ports[currentPortID]
    }

    public var naturalAlignment: StoryAlignment {
        switch captainID {
        case .rowan, .mateo: return .crown
        case .clara, .amara: return .merchant
        case .bastian, .custom: return .corsair
        }
    }

    public var currentAlignment: StoryAlignment {
        story.dominantAlignment(default: naturalAlignment)
    }
}

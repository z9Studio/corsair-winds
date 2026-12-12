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
    case compassLoop

    public var id: String { rawValue }

    /// Ironman-style rules: one autosave slot, no manual saves.
    public var autosaves: Bool { self != .standard }

    public var displayName: String {
        switch self {
        case .standard: return "Standard"
        case .ironman: return "Ironman"
        case .compassLoop: return "Shattered Compass"
        }
    }

    public var summary: String {
        switch self {
        case .standard: return "Manual save slots anytime in port."
        case .ironman: return "Auto-saves every voyage; every storm and raid counts."
        case .compassLoop: return "2-year time loop. Death or doom rewinds you to 1665 — the world repeats, your memory stays."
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
    public var compass: CompassState?
    public var empire: EmpireState = EmpireState()

    public var currentYear: Int { 1665 + (totalWeeks / 48) }
    public var currentMonth: Int { ((totalWeeks / 4) % 12) + 1 }
    public var currentWeekOfMonth: Int { (totalWeeks % 4) + 1 }

    public var formattedDate: String { Self.formatDate(week: totalWeeks) }

    public static func formatDate(week: Int) -> String {
        let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        return "Wk \(week % 4 + 1), \(months[(week / 4) % 12]) \(1665 + week / 48)"
    }

    public var netWorth: Int {
        let shipValue = ship.shipClass.basePrice / 2 + ship.cannons * PlayerShip.cannonSellPrice
        let stored = warehouse.goodsByPort.values.flatMap { $0 }
        let cargoValue = (Array(ship.cargo) + stored).reduce(0) { acc, pair in
            let avgPrice = (pair.key.minPrice + pair.key.maxPrice) / 2
            return acc + pair.value * avgPrice
        }
        return gold + bankBalance + shipValue + cargoValue + EmpireEngine.assetValue(of: self) - debt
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

extension GameState {
    /// shortcut: only top-level fields are tolerant; a new field inside ship/port/quest types still needs its own default, add one when you add the field.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        seed = try c.decode(UInt64.self, forKey: .seed)
        mode = try c.decode(GameMode.self, forKey: .mode)
        difficulty = try c.decodeIfPresent(DifficultyRule.self, forKey: .difficulty) ?? .standard
        captainID = try c.decode(CaptainID.self, forKey: .captainID)
        captainDisplayName = try c.decode(String.self, forKey: .captainDisplayName)
        totalWeeks = try c.decodeIfPresent(Int.self, forKey: .totalWeeks) ?? 0
        gold = try c.decodeIfPresent(Int.self, forKey: .gold) ?? 0
        bankBalance = try c.decodeIfPresent(Int.self, forKey: .bankBalance) ?? 0
        debt = try c.decodeIfPresent(Int.self, forKey: .debt) ?? 0
        reputation = try c.decodeIfPresent(Int.self, forKey: .reputation) ?? 0
        currentPortID = try c.decode(String.self, forKey: .currentPortID)
        lastPortID = try c.decodeIfPresent(String.self, forKey: .lastPortID)
        ship = try c.decode(PlayerShip.self, forKey: .ship)
        activePortIDs = try c.decode([String].self, forKey: .activePortIDs)
        ports = try c.decode([String: PortState].self, forKey: .ports)
        unlockedCommodities = try c.decodeIfPresent(Set<Commodity>.self, forKey: .unlockedCommodities) ?? []
        unlockedShipClasses = try c.decodeIfPresent(Set<ShipClass>.self, forKey: .unlockedShipClasses) ?? [.sloop]
        ownedItems = try c.decodeIfPresent(Set<SpecialItemID>.self, forKey: .ownedItems) ?? []
        warehouse = try c.decodeIfPresent(WarehouseState.self, forKey: .warehouse) ?? WarehouseState()
        activeQuests = try c.decodeIfPresent([Quest].self, forKey: .activeQuests) ?? []
        availableSideTaskByPort = try c.decodeIfPresent([String: Quest].self, forKey: .availableSideTaskByPort) ?? [:]
        completedQuestIDs = try c.decodeIfPresent(Set<String>.self, forKey: .completedQuestIDs) ?? []
        storyChapter = try c.decodeIfPresent(Int.self, forKey: .storyChapter) ?? 1
        story = try c.decodeIfPresent(StoryProgressState.self, forKey: .story) ?? StoryProgressState()
        liberatedPortIDs = try c.decodeIfPresent(Set<String>.self, forKey: .liberatedPortIDs) ?? []
        rumors = try c.decodeIfPresent([AlehouseRumor].self, forKey: .rumors) ?? []
        combat = try c.decodeIfPresent(CombatState.self, forKey: .combat)
        pendingDestinationPortID = try c.decodeIfPresent(String.self, forKey: .pendingDestinationPortID)
        eventLog = try c.decodeIfPresent([GameLogEntry].self, forKey: .eventLog) ?? []
        isVictory = try c.decodeIfPresent(Bool.self, forKey: .isVictory) ?? false
        isGameOver = try c.decodeIfPresent(Bool.self, forKey: .isGameOver) ?? false
        gameOverReason = try c.decodeIfPresent(String.self, forKey: .gameOverReason)
        compass = try c.decodeIfPresent(CompassState.self, forKey: .compass)
        empire = try c.decodeIfPresent(EmpireState.self, forKey: .empire) ?? EmpireState()
    }
}

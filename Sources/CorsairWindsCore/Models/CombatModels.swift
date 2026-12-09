import Foundation

public enum EnemyVesselKind: String, Codable, Sendable {
    case pirateSloop
    case pirateBrig
    case pirateGalleon
    case fortTower
    case fortBastion

    public var artKey: String {
        switch self {
        case .fortTower, .fortBastion: return "fort_bastion"
        default: return "ship_pirate"
        }
    }

    public var isFort: Bool {
        self == .fortTower || self == .fortBastion
    }
}

public struct EnemyVessel: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let name: String
    public let kind: EnemyVesselKind
    public let maxHull: Int
    public var currentHull: Int
    public let guns: Int
    public let reloadSeconds: Double
    public var reloadTimer: Double
    public let bounty: Int
    public let slotIndex: Int

    public init(
        id: String,
        name: String,
        kind: EnemyVesselKind,
        maxHull: Int,
        guns: Int,
        reloadSeconds: Double,
        bounty: Int,
        slotIndex: Int
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.maxHull = maxHull
        self.currentHull = maxHull
        self.guns = guns
        self.reloadSeconds = reloadSeconds
        self.reloadTimer = reloadSeconds * (0.65 + Double(slotIndex % 3) * 0.22)
        self.bounty = bounty
        self.slotIndex = slotIndex
    }

    public var isAlive: Bool { currentHull > 0 }

    /// 0 = pristine (>75%), 1 = battered (51-75%), 2 = tattered (26-50%), 3 = wreck (<=25%).
    public var damageStage: Int {
        Self.damageStage(current: currentHull, maxHull: maxHull)
    }

    public static func damageStage(current: Int, maxHull: Int) -> Int {
        let ratio = Double(max(0, current)) / Double(max(1, maxHull))
        if ratio > 0.75 { return 0 }
        if ratio > 0.50 { return 1 }
        if ratio > 0.25 { return 2 }
        return 3
    }
}

public enum CombatVisualEventKind: String, Codable, Sendable {
    case playerVolley
    case enemyVolley
    case firePotBarrage
    case chainShotStrike
    case idolBombBlast
    case enemySunk
    case playerHit
    case playerMiss
    case fleeCompleted
}

public struct CombatVisualEvent: Codable, Sendable, Identifiable, Equatable {
    public let id: UUID
    public let kind: CombatVisualEventKind
    public let sourceID: String?
    public let targetID: String?
    public let damage: Int
    public let cannonIndex: Int?

    public init(
        id: UUID = UUID(),
        kind: CombatVisualEventKind,
        sourceID: String? = nil,
        targetID: String? = nil,
        damage: Int = 0,
        cannonIndex: Int? = nil
    ) {
        self.id = id
        self.kind = kind
        self.sourceID = sourceID
        self.targetID = targetID
        self.damage = damage
        self.cannonIndex = cannonIndex
    }
}

public struct CombatState: Codable, Sendable, Equatable {
    public let id: UUID
    public let title: String
    public let isFortAssault: Bool
    public let targetPortID: String?
    public let linkedQuestID: String?
    public var enemies: [EnemyVessel]
    public var selectedEnemyID: String?
    public var playerReloadTimer: Double
    /// Individual reload timer remaining (in seconds) for each mounted cannon (0 = ready to fire).
    public var cannonReloadTimers: [Double]
    public var volleyStaggerTimer: Double
    public var ammoCooldowns: [SpecialAmmo: Double]
    public var isFleeing: Bool
    public var fleeProgress: Double
    public var elapsedSeconds: Double
    public var totalBounty: Int
    public var lootCargo: [Commodity: Int]
    public var isResolved: Bool
    public var playerWon: Bool
    public var playerEscaped: Bool
    public var playerSunk: Bool

    public init(
        id: UUID = UUID(),
        title: String,
        isFortAssault: Bool,
        targetPortID: String? = nil,
        linkedQuestID: String? = nil,
        enemies: [EnemyVessel],
        playerReloadSeconds: Double,
        playerCannonCount: Int = 2
    ) {
        self.id = id
        self.title = title
        self.isFortAssault = isFortAssault
        self.targetPortID = targetPortID
        self.linkedQuestID = linkedQuestID
        self.enemies = enemies
        // Require explicit player target selection before cannons open fire
        self.selectedEnemyID = nil
        self.playerReloadTimer = 0
        self.cannonReloadTimers = (0..<max(0, playerCannonCount)).map { idx in
            min(0.45, Double(idx) * 0.04)
        }
        self.volleyStaggerTimer = 0
        self.ammoCooldowns = [:]
        self.isFleeing = false
        self.fleeProgress = 0
        self.elapsedSeconds = 0
        self.totalBounty = enemies.reduce(0) { $0 + $1.bounty }
        self.lootCargo = [:]
        self.isResolved = false
        self.playerWon = false
        self.playerEscaped = false
        self.playerSunk = false
    }

    public var aliveEnemies: [EnemyVessel] {
        enemies.filter(\.isAlive)
    }

    /// Returns remaining reload veil fraction (1.0 = just fired / full dark veil, 0.0 = loaded & ready).
    public func cannonCooldownFraction(at index: Int, reloadSeconds: Double) -> Double {
        guard index >= 0 && index < cannonReloadTimers.count else { return 0 }
        return min(1.0, max(0.0, cannonReloadTimers[index] / max(0.2, reloadSeconds)))
    }
}

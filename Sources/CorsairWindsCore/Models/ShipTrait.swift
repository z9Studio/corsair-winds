import Foundation

public enum ShipTrait: String, CaseIterable, Codable, Sendable, Identifiable {
    case none
    case reinforcedOak
    case storageHull
    case massiveHull
    case speedCannon
    case heavyCannon
    case evasiveManeuvers
    case featherLight

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .none: return "Standard Rigging"
        case .reinforcedOak: return "Reinforced Oak"
        case .storageHull: return "Storage Hull"
        case .massiveHull: return "Massive Hull"
        case .speedCannon: return "Speed Cannon"
        case .heavyCannon: return "Heavy Cannon"
        case .evasiveManeuvers: return "Evasive Maneuvers"
        case .featherLight: return "Feather Light"
        }
    }

    public var description: String {
        switch self {
        case .none: return "Balanced Caribbean timber with no special modifier."
        case .reinforcedOak: return "+20% maximum hull integrity."
        case .storageHull: return "+20% total cargo hold space."
        case .massiveHull: return "+40% total cargo hold space."
        case .speedCannon: return "20% faster cannon reload."
        case .heavyCannon: return "30% faster cannon reload."
        case .evasiveManeuvers: return "35% chance to evade random pirate ambushes."
        case .featherLight: return "25% ambush evasion, but higher storm drift risk."
        }
    }
}

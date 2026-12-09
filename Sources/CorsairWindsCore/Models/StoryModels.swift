import Foundation

public enum StoryAlignment: String, CaseIterable, Codable, Sendable, Identifiable {
    case crown
    case merchant
    case corsair

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .crown: return "Crown Envoy"
        case .merchant: return "Merchant Sovereign"
        case .corsair: return "Corsair Lord"
        }
    }

    public var perkSummary: String {
        switch self {
        case .crown: return "-25% harbor dues & +10% royal charter gold"
        case .merchant: return "+15% bank interest & +3% market sell prices"
        case .corsair: return "+15% combat bounties & -20% customs risk"
        }
    }
}

public struct StoryBeat: Codable, Sendable, Equatable {
    public let speakerName: String
    public let speakerRole: String
    public let artKey: String
    public let dialogue: String

    public init(speakerName: String, speakerRole: String, artKey: String, dialogue: String) {
        self.speakerName = speakerName
        self.speakerRole = speakerRole
        self.artKey = artKey
        self.dialogue = dialogue
    }
}

public struct StoryChoiceEffect: Codable, Sendable, Equatable {
    public let alignment: StoryAlignment
    public let goldDelta: Int
    public let bankDelta: Int
    public let debtDelta: Int
    public let reputationDelta: Int
    public let grantAmmo: SpecialAmmo?
    public let ammoCount: Int
    public let grantItem: SpecialItemID?
    public let grantCommodity: Commodity?
    public let commodityCount: Int

    public init(
        alignment: StoryAlignment,
        goldDelta: Int = 0,
        bankDelta: Int = 0,
        debtDelta: Int = 0,
        reputationDelta: Int = 0,
        grantAmmo: SpecialAmmo? = nil,
        ammoCount: Int = 0,
        grantItem: SpecialItemID? = nil,
        grantCommodity: Commodity? = nil,
        commodityCount: Int = 0
    ) {
        self.alignment = alignment
        self.goldDelta = goldDelta
        self.bankDelta = bankDelta
        self.debtDelta = debtDelta
        self.reputationDelta = reputationDelta
        self.grantAmmo = grantAmmo
        self.ammoCount = ammoCount
        self.grantItem = grantItem
        self.grantCommodity = grantCommodity
        self.commodityCount = commodityCount
    }
}

public struct StoryChoice: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let label: String
    public let consequenceHint: String
    public let outcomeText: String
    public let chronicleNote: String
    public let effect: StoryChoiceEffect

    public init(
        id: String,
        label: String,
        consequenceHint: String,
        outcomeText: String,
        chronicleNote: String,
        effect: StoryChoiceEffect
    ) {
        self.id = id
        self.label = label
        self.consequenceHint = consequenceHint
        self.outcomeText = outcomeText
        self.chronicleNote = chronicleNote
        self.effect = effect
    }
}

public struct StoryScene: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let actLabel: String
    public let title: String
    public let beats: [StoryBeat]
    public let choices: [StoryChoice]
    public let triggersVictoryOnClose: Bool

    public init(
        id: String,
        actLabel: String,
        title: String,
        beats: [StoryBeat],
        choices: [StoryChoice] = [],
        triggersVictoryOnClose: Bool = false
    ) {
        self.id = id
        self.actLabel = actLabel
        self.title = title
        self.beats = beats
        self.choices = choices
        self.triggersVictoryOnClose = triggersVictoryOnClose
    }
}

public struct NemesisEncounterSpec: Codable, Sendable, Equatable {
    public let commanderName: String
    public let flagshipName: String
    public let flagshipKind: EnemyVesselKind
    public let flagshipHull: Int
    public let flagshipGuns: Int
    public let reloadSeconds: Double
    public let bounty: Int
    public let escortCount: Int
    public let hailQuote: String

    public init(
        commanderName: String,
        flagshipName: String,
        flagshipKind: EnemyVesselKind,
        flagshipHull: Int,
        flagshipGuns: Int,
        reloadSeconds: Double,
        bounty: Int,
        escortCount: Int,
        hailQuote: String
    ) {
        self.commanderName = commanderName
        self.flagshipName = flagshipName
        self.flagshipKind = flagshipKind
        self.flagshipHull = flagshipHull
        self.flagshipGuns = flagshipGuns
        self.reloadSeconds = reloadSeconds
        self.bounty = bounty
        self.escortCount = escortCount
        self.hailQuote = hailQuote
    }
}

public struct StoryProgressState: Codable, Sendable, Equatable {
    public var crownScore: Int
    public var merchantScore: Int
    public var corsairScore: Int
    public var chosenOptionIDs: [String]
    public var chronicleEntries: [String]
    public var pendingScene: StoryScene?
    public var nemesisDefeats: Int
    public var seenEncounterIDs: Set<String>

    public init(
        crownScore: Int = 0,
        merchantScore: Int = 0,
        corsairScore: Int = 0,
        chosenOptionIDs: [String] = [],
        chronicleEntries: [String] = [],
        pendingScene: StoryScene? = nil,
        nemesisDefeats: Int = 0,
        seenEncounterIDs: Set<String> = []
    ) {
        self.crownScore = crownScore
        self.merchantScore = merchantScore
        self.corsairScore = corsairScore
        self.chosenOptionIDs = chosenOptionIDs
        self.chronicleEntries = chronicleEntries
        self.pendingScene = pendingScene
        self.nemesisDefeats = nemesisDefeats
        self.seenEncounterIDs = seenEncounterIDs
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        crownScore = try c.decodeIfPresent(Int.self, forKey: .crownScore) ?? 0
        merchantScore = try c.decodeIfPresent(Int.self, forKey: .merchantScore) ?? 0
        corsairScore = try c.decodeIfPresent(Int.self, forKey: .corsairScore) ?? 0
        chosenOptionIDs = try c.decodeIfPresent([String].self, forKey: .chosenOptionIDs) ?? []
        chronicleEntries = try c.decodeIfPresent([String].self, forKey: .chronicleEntries) ?? []
        pendingScene = try c.decodeIfPresent(StoryScene.self, forKey: .pendingScene)
        nemesisDefeats = try c.decodeIfPresent(Int.self, forKey: .nemesisDefeats) ?? 0
        seenEncounterIDs = try c.decodeIfPresent(Set<String>.self, forKey: .seenEncounterIDs) ?? []
    }

    public func dominantAlignment(default fallback: StoryAlignment = .merchant) -> StoryAlignment {
        let maxVal = max(crownScore, max(merchantScore, corsairScore))
        guard maxVal > 0 else { return fallback }
        if corsairScore == maxVal && fallback == .corsair { return .corsair }
        if crownScore == maxVal && fallback == .crown { return .crown }
        if merchantScore == maxVal && fallback == .merchant { return .merchant }
        if crownScore == maxVal { return .crown }
        if merchantScore == maxVal { return .merchant }
        return .corsair
    }

    public var hasActiveAlignmentPerk: Bool {
        max(crownScore, max(merchantScore, corsairScore)) >= 2
    }
}

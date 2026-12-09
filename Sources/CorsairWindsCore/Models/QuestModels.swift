import Foundation

public enum QuestKind: String, Codable, Sendable {
    case deliverGoods
    case deliverDispatch
    case gatherIntel
    case huntPirates
    case huntNemesis
    case liberatePort
    case amassWealth
}

public struct Quest: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let actNumber: Int
    public let title: String
    public let briefing: String
    public let completionText: String
    public let isMainStory: Bool
    public let chapterIndex: Int
    public let kind: QuestKind
    public let originPortID: String
    public let targetPortID: String?
    public let commodity: Commodity?
    public let requiredQuantity: Int
    public var progressCount: Int
    public let goldReward: Int
    public let reputationReward: Int
    public let unlocksCommodity: Commodity?
    public let unlocksShipClass: ShipClass?
    public let grantsItem: SpecialItemID?
    public let nemesisSpec: NemesisEncounterSpec?
    public var isCompleted: Bool

    public init(
        id: String,
        actNumber: Int = 1,
        title: String,
        briefing: String,
        completionText: String,
        isMainStory: Bool,
        chapterIndex: Int,
        kind: QuestKind,
        originPortID: String,
        targetPortID: String? = nil,
        commodity: Commodity? = nil,
        requiredQuantity: Int = 1,
        progressCount: Int = 0,
        goldReward: Int,
        reputationReward: Int,
        unlocksCommodity: Commodity? = nil,
        unlocksShipClass: ShipClass? = nil,
        grantsItem: SpecialItemID? = nil,
        nemesisSpec: NemesisEncounterSpec? = nil,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.actNumber = actNumber
        self.title = title
        self.briefing = briefing
        self.completionText = completionText
        self.isMainStory = isMainStory
        self.chapterIndex = chapterIndex
        self.kind = kind
        self.originPortID = originPortID
        self.targetPortID = targetPortID
        self.commodity = commodity
        self.requiredQuantity = requiredQuantity
        self.progressCount = progressCount
        self.goldReward = goldReward
        self.reputationReward = reputationReward
        self.unlocksCommodity = unlocksCommodity
        self.unlocksShipClass = unlocksShipClass
        self.grantsItem = grantsItem
        self.nemesisSpec = nemesisSpec
        self.isCompleted = isCompleted
    }
}

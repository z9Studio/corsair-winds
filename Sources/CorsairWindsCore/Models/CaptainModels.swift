import Foundation

public enum CaptainID: String, CaseIterable, Codable, Sendable, Identifiable {
    case rowan
    case clara
    case mateo
    case amara
    case bastian
    case custom

    public var id: String { rawValue }
}

public struct CaptainProfile: Codable, Sendable, Identifiable, Equatable {
    public let id: CaptainID
    public let name: String
    public let title: String
    public let backstory: String
    public let startingGold: Int
    public let startingDebt: Int
    public let startingItem: SpecialItemID
    public let startingTrait: ShipTrait
    public let startingShipName: String
    public let lateGamePerk: String
    public let artKey: String
    public let nemesisName: String
    public let nemesisShipName: String

    public init(
        id: CaptainID,
        name: String,
        title: String,
        backstory: String,
        startingGold: Int,
        startingDebt: Int,
        startingItem: SpecialItemID,
        startingTrait: ShipTrait,
        startingShipName: String,
        lateGamePerk: String,
        artKey: String,
        nemesisName: String,
        nemesisShipName: String
    ) {
        self.id = id
        self.name = name
        self.title = title
        self.backstory = backstory
        self.startingGold = startingGold
        self.startingDebt = startingDebt
        self.startingItem = startingItem
        self.startingTrait = startingTrait
        self.startingShipName = startingShipName
        self.lateGamePerk = lateGamePerk
        self.artKey = artKey
        self.nemesisName = nemesisName
        self.nemesisShipName = nemesisShipName
    }

    public static let catalog: [CaptainProfile] = [
        CaptainProfile(
            id: .rowan,
            name: "Rowan Vance",
            title: "Waterfront Prodigy",
            backstory: "Son of a murdered royal cartographer, Rowan rose from Kingston's drydocks to hunt down the Syndicate privateer who sank his mother's survey brig.",
            startingGold: 1_000,
            startingDebt: 0,
            startingItem: .necklaceOfSwiftness,
            startingTrait: .reinforcedOak,
            startingShipName: "HMS Resolve",
            lateGamePerk: "+10% hull endurance & 15% cheaper shipyard repairs.",
            artKey: "captain_rowan",
            nemesisName: "Garrick Thorne",
            nemesisShipName: "The Iron Vulture"
        ),
        CaptainProfile(
            id: .clara,
            name: "Clara MacLeod",
            title: "Heir of the Trade Ledger",
            backstory: "With her father framed by forged Obsidian Syndicate bonds, Clara pairs ruthless financial arbitrage with rapid-fire broadsides to reclaim her house.",
            startingGold: 1_000,
            startingDebt: 0,
            startingItem: .ringOfGoodFortune,
            startingTrait: .speedCannon,
            startingShipName: "Highland Star",
            lateGamePerk: "+20% bank deposit yield & 20% faster cannon reload.",
            artKey: "captain_clara",
            nemesisName: "Director Sterling Kane",
            nemesisShipName: "Sovereign Debt"
        ),
        CaptainProfile(
            id: .mateo,
            name: "Mateo Valdes",
            title: "Imperial Financier",
            backstory: "Exiled Seville plate-fleet auditor who uncovered corrupt admirals arming corsair forts—and now commands credit and heavy guns to expose them.",
            startingGold: 1_000,
            startingDebt: 0,
            startingItem: .valdesSeal,
            startingTrait: .heavyCannon,
            startingShipName: "El Dorado",
            lateGamePerk: "Moneylender interest halved to 5%/mo & 30% faster cannons.",
            artKey: "captain_mateo",
            nemesisName: "Don Rodrigo de Silva",
            nemesisShipName: "La Corona Negra"
        ),
        CaptainProfile(
            id: .amara,
            name: "Amara Solis",
            title: "Queen of the Exchange",
            backstory: "Architect of the Caribbean's sharpest tavern intelligence ring, Amara turns whispered rumors into market dominance to crush the Syndicate's Chain Fleet.",
            startingGold: 6_000,
            startingDebt: 2_000,
            startingItem: .solisCompass,
            startingTrait: .storageHull,
            startingShipName: "Azure Breeze",
            lateGamePerk: "Half-price tavern rounds, +20% cargo & 5% better trade margins.",
            artKey: "captain_amara",
            nemesisName: "Commodore Vane Blackwood",
            nemesisShipName: "Crimson Shackles"
        ),
        CaptainProfile(
            id: .bastian,
            name: "Bastian Moreau",
            title: "Scourge of the Main",
            backstory: "Betrayed and saddled with a 60,000-gold blood-bounty by his mutinous former quartermaster, Bastian sails for vengeance, plunder, and dominion.",
            startingGold: 20_000,
            startingDebt: 60_000,
            startingItem: .moreausSkull,
            startingTrait: .reinforcedOak,
            startingShipName: "Black Sovereign",
            lateGamePerk: "Enemy crews reload 10% slower & +25% naval combat bounties.",
            artKey: "captain_bastian",
            nemesisName: "Jean-Luc Duras",
            nemesisShipName: "Le Sang Royal"
        ),
        CaptainProfile(
            id: .custom,
            name: "Free Captain",
            title: "Master of Destiny",
            backstory: "Bearing half of a storm-washed brass astrolabe, you chart an independent course toward the legendary Sun-Idol Vaults of the Golden Main.",
            startingGold: 2_500,
            startingDebt: 0,
            startingItem: .mysteriousNecklace,
            startingTrait: .storageHull,
            startingShipName: "Golden Horizon",
            lateGamePerk: "+10% hull endurance & +20% starting cargo hold.",
            artKey: "captain_custom",
            nemesisName: "Grand Admiral Malakor Voss",
            nemesisShipName: "Leviathan's Wake"
        )
    ]

    public static func profile(for id: CaptainID) -> CaptainProfile {
        catalog.first { $0.id == id } ?? catalog[0]
    }

    public func prologueNarrative(mode: GameMode, displayName: String) -> String {
        if mode == .freeTrade {
            return "January 1st, 1665 — Morning mist lifts off Port Royale harbor as your newly provisioned Sloop '\(startingShipName)' tugs at her mooring lines. With \(startingGold.formatted()) Gold in your sea chest\(startingDebt > 0 ? " and a \(startingDebt.formatted())-Gold creditor note hanging over your mast" : ""), every market, shipyard, and corsair-haunted strait across the Caribbean lies open before you, \(displayName). Buy low where plantations overflow, arm your broadsides, and carve a merchant empire across twenty ports!"
        }
        switch id {
        case .rowan:
            return "January 1st, 1665 — Three winters have passed since your mother's survey brig vanished off the Windward Passage, yet the charred compass fragment around your neck still smells of black powder. Everyone on the Kingston wharves called it a hurricane. You know better—and last night, a dying boatswain whispered the name of the privateer who scuttled her: Garrick Thorne, hunter of the Obsidian Syndicate. Now you stand on the quarterdeck of your own Sloop, the \(startingShipName), as a courier from Port Royale Residency arrives pierside with an urgent royal summons."
        case .clara:
            return "January 1st, 1665 — Rain still drips from the wax seal of your father's final letter from debtors' prison. In a single night, forged bills of exchange bearing Director Sterling Kane's cipher wiped out three generations of House MacLeod's shipping fortune. All that escaped the bailiffs was a thousand gold coins, your signet ring, and the swift Sloop \(startingShipName). As dawn breaks over Port Royale, a breathless herald from the Residency steps up your gangplank—the Governor seeks a bold captain before the morning tide turns. Your reckoning begins today."
        case .mateo:
            return "January 1st, 1665 — In Seville, auditing the royal treasury too closely earns a dagger in the ribs. When you uncovered Don Rodrigo de Silva funneling Crown silver into corsair fortresses across the West Indies, his inquisitors burned your ledgers and branded you a fugitive. Yet your guild seal still commands quiet credit in every counting-house from Havana to Port Royale. As your crew primes the brass swivels of the \(startingShipName), an envoy from Port Royale Residency approaches the pier with a confidential charter."
        case .amara:
            return "January 1st, 1665 — Lanterns are barely snuffed at The Blue Anchor, yet half the waterfront came down to toast the maiden voyage of the \(startingShipName). True, the moneylender holds a \(startingDebt.formatted())-Gold note against your hull, but no captain in the Indies hears whispers faster than Amara Solis—and the latest whisper is chilling. Commodore Vane Blackwood's 'Chain Fleet' is secretly buying blockades across the outer islands. Before you cast off, a page from Port Royale Residency presses a wax-sealed summons into your palm."
        case .bastian:
            return "January 1st, 1665 — Twenty thousand gold doubloons gleam inside your cabin chest aboard the \(startingShipName), while sixty thousand more in blood-red bounty notes carry your name across every syndicate ledger in the Caribbean! Your mutinous ex-quartermaster Jean-Luc Duras thought leaving you marooned on a barren cay with his debts pinned to your coat would end Bastian Moreau. Instead, you took a Sloop at cutlass-point and sailed straight into Port Royale—where the Governor's courier dares knock on your gangway at sunrise."
        case .custom:
            return "January 1st, 1665 — Sea gulls wheel above Port Royale as \(displayName) steps onto the quarterdeck of the \(startingShipName). Stitched inside your coat rests half of an ancient brass astrolabe washed ashore after last autumn's great hurricane—an artifact whispered to unlock the lost Sun-Idol Vaults sought by Grand Admiral Malakor Voss. Before the harbor chain drops, a herald from Port Royale Residency arrives pierside with a sealed summons: the Governor requests an audience before you brave the Spanish Main."
        }
    }
}

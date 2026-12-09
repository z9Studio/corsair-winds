import Foundation

public enum ItemCatalog {
    public static let allItems: [SpecialItemDefinition] = [
        SpecialItemDefinition(
            id: .necklaceOfSwiftness,
            name: "Necklace of Swiftness",
            description: "Rowan's heirloom compass-charm: +10% maximum hull integrity and 15% cheaper shipyard repairs.",
            price: 0,
            isSoldByTrader: false,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .ringOfGoodFortune,
            name: "Ring of Good Fortune",
            description: "Clara's MacLeod house signet: +20% bonus interest on all colonial bank deposits.",
            price: 0,
            isSoldByTrader: false,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .valdesSeal,
            name: "Valdes Guild Seal",
            description: "Mateo's auditor seal: cuts moneylender interest in half to 5% per month.",
            price: 0,
            isSoldByTrader: false,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .solisCompass,
            name: "Solis Trade Compass",
            description: "Amara's exchange medallion: 50% off tavern rounds and +5% trade margin.",
            price: 0,
            isSoldByTrader: false,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .moreausSkull,
            name: "Moreau's Obsidian Skull",
            description: "Bastian's dread trophy: enemies reload 10% slower and naval bounties pay +25%.",
            price: 0,
            isSoldByTrader: false,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .mysteriousNecklace,
            name: "Mysterious Necklace",
            description: "An ancient storm-washed talisman granting +10% maximum hull integrity.",
            price: 0,
            isSoldByTrader: false,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .merchantsSeal,
            name: "Merchant's Wax Seal",
            description: "Grants +50% additional interest on Caribbean bank deposits.",
            price: 18_000,
            isSoldByTrader: true,
            artKey: "item_merchants_seal"
        ),
        SpecialItemDefinition(
            id: .seaMistTotem,
            name: "Sea-Mist Totem",
            description: "Shrouds your sails in sea fog: 45% chance to evade random pirate ambushes (up to 70% cap).",
            price: 32_000,
            isSoldByTrader: true,
            artKey: "item_sea_totem"
        ),
        SpecialItemDefinition(
            id: .smugglersCrate,
            name: "Smuggler's False Crate",
            description: "Hidden bulkhead compartments that reduce Customs contraband seizure risk by 60%.",
            price: 26_000,
            isSoldByTrader: true,
            artKey: "item_smuggler_crate"
        ),
        SpecialItemDefinition(
            id: .marinersAstrolabe,
            name: "Mariner's Astrolabe",
            description: "Master brass navigation astrolabe that prevents tropical storm hull damage forever.",
            price: 22_000,
            isSoldByTrader: true,
            artKey: "item_mariner_astrolabe"
        ),
        SpecialItemDefinition(
            id: .masterSpyglass,
            name: "Master Spyglass",
            description: "Improves cannon accuracy by +12% and spots distant syndicate sails early.",
            price: 28_000,
            isSoldByTrader: true,
            artKey: "item_relic"
        ),
        SpecialItemDefinition(
            id: .quartermasterLedger,
            name: "Quartermaster's Ledger",
            description: "Cuts monthly crew wages and shipyard upkeep by 25%.",
            price: 35_000,
            isSoldByTrader: true,
            artKey: "item_relic"
        )
    ]

    public static let byID: [SpecialItemID: SpecialItemDefinition] = Dictionary(
        uniqueKeysWithValues: allItems.map { ($0.id, $0) }
    )

    public static var traderItems: [SpecialItemDefinition] {
        allItems.filter(\.isSoldByTrader)
    }

    public static func definition(for id: SpecialItemID) -> SpecialItemDefinition {
        byID[id] ?? allItems[0]
    }
}

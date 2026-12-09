import Foundation

public enum StoryCatalog {
    public struct ChapterTemplate: Sendable {
        public let chapter: Int
        public let act: Int
        public let title: String
        public let briefing: String
        public let completionText: String
        public let kind: QuestKind
        public let commodity: Commodity?
        public let quantity: Int
        public let goldReward: Int
        public let repReward: Int
        public let unlocksCommodity: Commodity?
        public let unlocksShipClass: ShipClass?
        public let nemesisSpec: NemesisEncounterSpec?
        public let completionScene: StoryScene
    }

    public static func storyChapters(for captain: CaptainID) -> [ChapterTemplate] {
        switch captain {
        case .rowan: return StoryChaptersRowan.rowanChapters()
        case .clara: return StoryChaptersClara.claraChapters()
        case .mateo: return StoryChaptersMateo.mateoChapters()
        case .amara: return StoryChaptersAmara.amaraChapters()
        case .bastian: return StoryChaptersBastian.bastianChapters()
        case .custom: return StoryChaptersCustom.customChapters()
        }
    }

    public static func openingScene(for state: GameState, firstTargetPortName: String) -> StoryScene {
        let prof = CaptainProfile.profile(for: state.captainID)
        let govBeat: String
        let replyBeat: String
        switch state.captainID {
        case .rowan:
            govBeat = "Captain Vance, the Obsidian Syndicate burned two Crown survey cutters last night—using the exact reef charts lost on your mother's brig. Carry 12 crates of Sugar under royal seal to \(firstTargetPortName) and flush out Garrick Thorne's harbor spies."
            replyBeat = "If Garrick Thorne holds my mother's compass charts, no reef in the West Indies will hide The Iron Vulture from my guns."
        case .clara:
            govBeat = "Miss MacLeod, Director Sterling Kane petitioned this court at dawn to auction your late house's charter. Deliver 12 crates of Sugar to \(firstTargetPortName) before his clerks close the ledger, and I will keep your father's seat alive."
            replyBeat = "Let Sterling Kane count his forged bonds while he can. House MacLeod settles its accounts in compound gold and hot iron."
        case .mateo:
            govBeat = "Senor Valdes, Don Rodrigo de Silva sent inquisitors demanding your extradition. Prove your worth to this colony first: haul 12 crates of Sugar to \(firstTargetPortName) so we can trace where Seville's stolen silver is buying gunpowder."
            replyBeat = "Every missing ingot leaves an ink trail, Excellency. Once my broadsides speak, de Silva's ledger of treason will lie open."
        case .amara:
            govBeat = "Captain Solis, Commodore Blackwood's Chain Fleet has choked off grain and sugar to the outer cays. Slip 12 crates of Sugar into \(firstTargetPortName) and rally your tavern informants before panic breaks the markets."
            replyBeat = "Blackwood thinks iron chains rule the sea, Governor. Wait until he sees what a free waterfront network can do to his fleet."
        case .bastian:
            govBeat = "Bastian Moreau—sixty thousand gold in blood-warrants hang on your head, yet we share an enemy. Jean-Luc Duras has joined the Obsidian Syndicate. Run 12 crates of Sugar to \(firstTargetPortName) to prove you can keep a truce, and we talk pardons."
            replyBeat = "Keep your parchment pardon warm, Governor. I only want sea room, dry powder, and Jean-Luc Duras in my forward sights."
        case .custom:
            govBeat = "Captain \(state.captainDisplayName), Grand Admiral Malakor Voss is ransacking wrecks across the Main for the lost Sun-Idol Astrolabe—the very brass ring in your coat. Deliver 12 crates of Sugar to \(firstTargetPortName) to earn your colonial charter before his hunters close in."
            replyBeat = "Then let Malakor Voss crowd on all canvas. The \(state.ship.name) sails first, and we bow to no syndicate."
        }
        return StoryScene(
            id: "opening_\(state.captainID.rawValue)",
            actLabel: "ACT I • PORT ROYALE RESIDENCY",
            title: "The Shattered Compass Conspiracy",
            beats: [
                StoryBeat(speakerName: "Governor Fairfax", speakerRole: "Port Royale Residency", artKey: "npc_governor", dialogue: govBeat),
                StoryBeat(speakerName: state.captainDisplayName, speakerRole: prof.title, artKey: prof.artKey, dialogue: replyBeat),
                StoryBeat(speakerName: "Barnaby", speakerRole: "The Blue Anchor", artKey: "npc_bartender_barnaby", dialogue: "Psst—before you weigh anchor for \(firstTargetPortName), load your 12 Sugar crates at the Marketplace and watch your gunports. Obsidian sloops prowl the channel!")
            ]
        )
    }

    public static func epilogue(for captain: CaptainID, displayName: String, alignment: StoryAlignment) -> (honorific: String, chronicle: String) {
        switch (captain, alignment) {
        case (.rowan, .crown):
            return ("Lord Hydrographer of the Indies", "With Garrick Thorne's flagship shattered and Elena Vance's stolen reef charts restored to the Admiralty vault, \(displayName) is commissioned Lord Hydrographer of the Caribbean. Lighthouses rise along every treacherous shoal that once claimed innocent brigs, and no Syndicate sail ever darkens Kingston's horizon again.")
        case (.rowan, .merchant):
            return ("Grand Master of the Chart Guild", "Refusing to lock his mother's charts inside a dusty royal archive, \(displayName) publishes the Vance Sea Atlas for every free merchant captain in the New World. Trade flourishes across twenty peaceful harbors, turning a dockhand's promise into the richest navigation guild on earth.")
        case (.rowan, .corsair):
            return ("Phantom Navigator of the Reefs", "Keeping his mother's secret shoal charts for his own swift fleet, \(displayName) vanishes into the uncharted passages where neither Empire nor Syndicate dares follow—striking corrupt admirals out of the sea mist and ruling the hidden cays in fierce freedom.")
        case (.clara, .crown):
            return ("Royal Chancellor of the West Indies", "Director Sterling Kane stands in the very debtors' irons he forged for Clara's father. Restored by royal decree, \(displayName) takes command of the Colonial Exchequer, sweeping Syndicate bribery from every customs house across the archipelago.")
        case (.clara, .merchant):
            return ("Sovereign Lady of House MacLeod", "Having bought up Sterling Kane's collapsed debt notes at pennies on the crown and sunk his flagship in open water, \(displayName) welcomes her freed father aboard a fleet of gilded galleons. House MacLeod's emerald banner now sets the price of gold from Havana to Barbados.")
        case (.clara, .corsair):
            return ("The Iron-Ledger Privateer", "Why beg royal courts for justice when twenty broadside guns balance every ledger faster? \(displayName) seizes the Obsidian Syndicate's offshore bullion vaults for herself, freeing her father and founding an untouchable privateer banking republic.")
        case (.mateo, .crown):
            return ("Grand Viceroy of the Golden Main", "Don Rodrigo de Silva's ciphered ledgers are laid before the throne in Madrid, clearing \(displayName) of every false charge. Appointed Grand Viceroy, Mateo restores honor and steel discipline to the plate-fleet sea lanes.")
        case (.mateo, .merchant):
            return ("Architect of the Free Bullion Exchange", "Exposing both de Silva's treason and Madrid's reckless monopolies, \(displayName) establishes an independent Caribbean Clearing House where English, Spanish, French, and Dutch captains trade under neutral seal.")
        case (.mateo, .corsair):
            return ("Shadow Financier of the Brotherhood", "Having shattered La Corona Negra, \(displayName) turns de Silva's secret island arsenals into his own corsair empire—underwriting every bold privateer from Portobelo to Tortuga at five percent interest and fifty percent plunder.")
        case (.amara, .crown):
            return ("High Commissioner of Free Harbors", "With Commodore Blackwood's Chain Fleet broken forever, \(displayName) wins a binding Royal Emancipation Charter protecting every frontier harbor and waterfront guild across the West Indies.")
        case (.amara, .merchant):
            return ("Undisputed Queen of the Exchange", "From smoky harbor taverns to marble bourses, every rumor and price shift in the New World passes through \(displayName)'s desk first. Her Free Wind Coalition unites twenty ports in unprecedented prosperity.")
        case (.amara, .corsair):
            return ("Admiral of the Whispering Tide", "Burning Crimson Shackles to the waterline was only the beginning. \(displayName) arms every tavern cutter and smuggler sloop into the Liberator Fleet—a swift sea brotherhood before which tyrants tremble.")
        case (.bastian, .crown):
            return ("Lord Admiral Privateer", "Jean-Luc Duras feeds the sharks, the sixty-thousand-gold blood warrant lies torn in half, and \(displayName) shocking every tavern in Port Royale accepts the King's gold collar as Lord Admiral Privateer—paid handsomely to hunt his old rivals!")
        case (.bastian, .merchant):
            return ("The Debtless Syndicate Kingpin", "Not only did \(displayName) sink Jean-Luc Duras and erase every coin of his sixty-thousand-gold blood debt—he bought out the moneylenders who hunted him. Now captains across twenty ports pay tribute interest to House Moreau.")
        case (.bastian, .corsair):
            return ("Dread Sovereign of the Black Flag", "With Le Sang Royal resting on the sea floor and every syndicate ledger burned in cannon fire, \(displayName) raises the obsidian skull banner over the liberated islands—undisputed Pirate King of the Golden Caribbean!")
        case (.custom, .crown):
            return ("Knight-Commander of the Golden Main", "Sinking Grand Admiral Malakor Voss and sealing the Sun-Idol Vault under royal guard, \(displayName) is hailed across twenty colonies as the savior of the Caribbean sea lanes.")
        case (.custom, .merchant):
            return ("Merchant Prince of El Sol", "Unlocking the ancient Sun-Idol Vault with the completed brass astrolabe, \(displayName) uses its legendary treasure to endow a vast mercantile fleet whose white sails span every horizon.")
        case (.custom, .corsair):
            return ("Legend of the Shattered Astrolabe", "With Leviathan's Wake sunk beneath the waves and the Sun-Idol Vault's riches loaded aboard, \(displayName) sails beyond the map's edge—an immortal corsair legend whispered in every tavern for centuries.")
        }
    }

    static func standardTriadChoices(
        prefix: String,
        crown: (label: String, hint: String, out: String, note: String, gold: Int, rep: Int),
        merchant: (label: String, hint: String, out: String, note: String, gold: Int, bank: Int, good: Commodity?, qty: Int),
        corsair: (label: String, hint: String, out: String, note: String, gold: Int, debtDelta: Int, ammo: SpecialAmmo?, ammoQty: Int)
    ) -> [StoryChoice] {
        [
            StoryChoice(
                id: "\(prefix)_crown",
                label: crown.label,
                consequenceHint: crown.hint,
                outcomeText: crown.out,
                chronicleNote: crown.note,
                effect: StoryChoiceEffect(alignment: .crown, goldDelta: crown.gold, reputationDelta: crown.rep)
            ),
            StoryChoice(
                id: "\(prefix)_merchant",
                label: merchant.label,
                consequenceHint: merchant.hint,
                outcomeText: merchant.out,
                chronicleNote: merchant.note,
                effect: StoryChoiceEffect(alignment: .merchant, goldDelta: merchant.gold, bankDelta: merchant.bank, reputationDelta: 8, grantCommodity: merchant.good, commodityCount: merchant.qty)
            ),
            StoryChoice(
                id: "\(prefix)_corsair",
                label: corsair.label,
                consequenceHint: corsair.hint,
                outcomeText: corsair.out,
                chronicleNote: corsair.note,
                effect: StoryChoiceEffect(alignment: .corsair, goldDelta: corsair.gold, debtDelta: corsair.debtDelta, reputationDelta: -4, grantAmmo: corsair.ammo, ammoCount: corsair.ammoQty)
            )
        ]
    }
}

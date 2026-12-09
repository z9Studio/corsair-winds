import Foundation

enum StoryChaptersCustom {
    static func customChapters() -> [StoryCatalog.ChapterTemplate] {
        [
            .init(
                chapter: 1, act: 1, title: "Ring of Brass and Salt",
                briefing: "Deliver 12 crates of Sugar to {PORT} to secure your independent trading charter and consult the harbor antiquarian about your storm-washed astrolabe.",
                completionText: "Charter sealed! Arms licenses and Schooner hulls are now unlocked.",
                kind: .deliverGoods, commodity: .sugar, quantity: 12, goldReward: 10_000, repReward: 15,
                unlocksCommodity: .arms, unlocksShipClass: .schooner, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "custom_c1", actLabel: "ACT I • CHAPTER 1 COMPLETE", title: "Inscription of El Sol",
                    beats: [
                        StoryBeat(speakerName: "Curio Master Thorne", speakerRole: "{PORT} Antiquarian", artKey: "npc_trader", dialogue: "By the stars, Captain! That half-ring in your coat is forged from Sun-Gold—part of the ancient Astrolabe of El Sol! Grand Admiral Malakor Voss has burned three ports hunting its missing rings."),
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Master of Destiny", artKey: "captain_custom", dialogue: "Then we find the second ring before Voss's dreadnoughts learn we hold the first. Where does the trail lead?")
                    ]
                )
            ),
            .init(
                chapter: 2, act: 1, title: "The Navigator's Widow",
                briefing: "Sail to {PORT} and meet the old Spanish cartographer's contact inside the Waterfront Tavern to locate the second Astrolabe ring.",
                completionText: "Second ring located! Textiles trading charters are now authorized.",
                kind: .gatherIntel, commodity: nil, quantity: 1, goldReward: 15_500, repReward: 18,
                unlocksCommodity: .textiles, unlocksShipClass: nil, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "custom_c2", actLabel: "ACT I • TAVERN SECRET", title: "Riddles in Star-Brass",
                    beats: [
                        StoryBeat(speakerName: "Catalina", speakerRole: "Tavern Keeper", artKey: "npc_bartender_camille", dialogue: "My late husband hid the second brass ring beneath this hearthstone before Voss's Obsidian raiders struck. Take it, Captain—only swear Voss never lays hands on the Sun-Idol Vault!"),
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Master of Destiny", artKey: "captain_custom", dialogue: "Two rings locked together—already they reveal hidden currents across the Main. How shall we fund our expedition?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "custom_c2",
                        crown: ("Accept a Royal Expedition Grant", "Crown +1 • +9,000g • +22 Rep", "The Colonial Governor underwrites your expedition under royal protection.", "Accepted a Royal Expedition Charter.", 9_000, 22),
                        merchant: ("Form a Joint-Stock Treasure Venture", "Merchant +1 • +14,000g Bank • +7 Textiles", "Eager guild investors deposit 14,000g and 7 Textiles into your venture!", "Formed a Joint-Stock Astrolabe Venture.", 3_000, 14_000, .textiles, 7),
                        corsair: ("Raid an Obsidian Supply Cove Solo", "Corsair +1 • +14,500g • +3 Fire Pots", "You share secrets with nobody—taking 14,500g and Fire Pots from Voss's scouts!", "Looted an Obsidian scout cache to stay independent.", 14_500, 0, .firePots, 3)
                    )
                )
            ),
            .init(
                chapter: 3, act: 1, title: "Scouts of the Leviathan",
                briefing: "Malakor Voss's Obsidian scout sloops have picked up your trail. Destroy 2 pirate squadrons at sea to blind his search grid.",
                completionText: "Obsidian scouts sunk! Brigantine hulls are now available at shipyards.",
                kind: .huntPirates, commodity: nil, quantity: 2, goldReward: 27_000, repReward: 25,
                unlocksCommodity: nil, unlocksShipClass: .brigantine, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "custom_c3", actLabel: "ACT I FINALE", title: "Shadows Over the Archipelago",
                    beats: [
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Master of Destiny", artKey: "captain_custom", dialogue: "Their scout captain carried orders signed by Malakor Voss himself: he's extorting {PORT} unless they surrender an ancient stone star-chart."),
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "Harbor Envoy", artKey: "npc_governor", dialogue: "Bring 15 crates of Arms to {PORT}, Captain, and their vault-keepers will entrust that star-chart to you!")
                    ]
                )
            ),
            .init(
                chapter: 4, act: 2, title: "Shielding the Star-Vault",
                briefing: "Deliver 15 crates of Arms to {PORT} to defend its archive and earn the stone Star-Chart of El Sol.",
                completionText: "Star-Chart earned! Tobacco charters and Barque hulls unlocked.",
                kind: .deliverGoods, commodity: .arms, quantity: 15, goldReward: 50_000, repReward: 34,
                unlocksCommodity: .tobacco, unlocksShipClass: .barque, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "custom_c4", actLabel: "ACT II • CHAPTER 4", title: "The Double-Crossing Envoy",
                    beats: [
                        StoryBeat(speakerName: "Curio Master Thorne", speakerRole: "{PORT} Archive", artKey: "npc_trader", dialogue: "When we aligned your brass rings over the stone tablet, an Obsidian spy disguised as a clerk tried to snatch it! He begs for his life, offering Voss's vice-admiral coordinates."),
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Master of Destiny", artKey: "captain_custom", dialogue: "So Voss's third brass ring rides aboard his vice-admiral's warship. What fate for this spy?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "custom_c4",
                        crown: ("Imprison Him Under Admiralty Guard", "Crown +1 • +18,000g • +28 Rep", "The garrison pays full counter-espionage bounty and reinforces your charter.", "Delivered Voss's archive spy to Admiralty prison.", 18_000, 28),
                        merchant: ("Sell His Syndicate Cipher to Trade Guilds", "Merchant +1 • +25,000g Bank • +9 Tobacco", "Merchant convoys pay 25,000g into your bank plus 9 Tobacco to dodge Voss's raiders!", "Sold Obsidian fleet ciphers to the Merchant Guilds.", 4_000, 25_000, .tobacco, 9),
                        corsair: ("Turn Him Loose With a Booby-Trapped Chart", "Corsair +1 • +27,000g • +2 Chain Shot", "His false chart wrecks a Syndicate transport on the reef, netting you 27,000g and Chain Shot!", "Wrecked a Syndicate transport with a false reef chart.", 27_000, 0, .chainShot, 2)
                    )
                )
            ),
            .init(
                chapter: 5, act: 2, title: "Hunter of the Third Ring",
                briefing: "Voss's lieutenant commands 'Obsidian Spear' near {PORT}, carrying the third Astrolabe ring. Sail toward {PORT} and defeat her at sea!",
                completionText: "Third ring captured! Fine Wine trading opens across all ports.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 88_000, repReward: 46,
                unlocksCommodity: .wine, unlocksShipClass: nil,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Commander Kael", flagshipName: "Obsidian Spear", flagshipKind: .pirateBrig,
                    flagshipHull: 225, flagshipGuns: 15, reloadSeconds: 2.7, bounty: 36_000, escortCount: 1,
                    hailQuote: "Grand Admiral Voss claims the Astrolabe of El Sol by right of conquest—surrender the rings or sink!"
                ),
                completionScene: StoryScene(
                    id: "custom_c5", actLabel: "ACT II • SEA VICTORY", title: "The Astrolabe Locks Whole",
                    beats: [
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Flagship Quarterdeck", artKey: "captain_custom", dialogue: "All three brass rings snap into alignment! Look at the coordinates projected across the chart—the Sun-Idol Vault lies directly beneath the Obsidian Syndicate's island fortress!"),
                        StoryBeat(speakerName: "Master Shipwright", speakerRole: "Quarterdeck Counsel", artKey: "npc_shipwright", dialogue: "Load heavy guns and ordnance, Captain—cracking that fortress opens the richest vault in the New World!")
                    ]
                )
            ),
            .init(
                chapter: 6, act: 2, title: "Vault of the Sun-Idol",
                briefing: "Storm and liberate the Obsidian fortress at {PORT} to unseal the legendary Vault of El Sol!",
                completionText: "Sun-Idol Vault opened! Gems trading and Spanish Galleon hulls unlocked.",
                kind: .liberatePort, commodity: nil, quantity: 1, goldReward: 160_000, repReward: 68,
                unlocksCommodity: .gems, unlocksShipClass: .galleon, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "custom_c6", actLabel: "ACT II FINALE", title: "Gold Beneath the Mountain",
                    beats: [
                        StoryBeat(speakerName: "Curio Master Thorne", speakerRole: "Chamber of El Sol", artKey: "npc_trader", dialogue: "Magnificent! As your completed Astrolabe turns in the stone socket, bronze doors part before mountains of pre-colonial gold, emeralds, and ancient Sun-Idol powder charges!"),
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Master of Destiny", artKey: "captain_custom", dialogue: "Malakor Voss will bring his entire dreadnought squadron once word reaches him. How do we claim this legacy?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "custom_c6",
                        crown: ("Place the Sanctuary Under Royal Protection", "Crown +1 • +50,000g • +42 Rep", "Twenty colonies hail your honor and grant royal naval support.", "Placed the Vault of El Sol under Royal Sanctuary.", 50_000, 42),
                        merchant: ("Mint the Sun-Gold Into a Trade Reserve", "Merchant +1 • +72,000g Bank • +6 Gems", "You deposit 72,000g in minted bullion and load 6 crates of ancient Gems!", "Minted El Sol bullion into a Caribbean trade reserve.", 15_000, 72_000, .gems, 6),
                        corsair: ("Load the Ancient Sun-Idol Ordnance & Plunder", "Corsair +1 • +64,000g • +2 Sun-Idol Bombs", "You haul 64,000g coin and two devastating Sun-Idol Bombs aboard your flagship!", "Claimed ancient Sun-Idol Bombs and gold for your crew.", 64_000, 0, .idolBombs, 2)
                    )
                )
            ),
            .init(
                chapter: 7, act: 3, title: "Forging a Dreadnought",
                briefing: "Amass a Net Worth of 450,000 gold across your treasury, bank, and cargo to outfit a heavy warship worthy of facing Grand Admiral Voss.",
                completionText: "Flagship treasury ready! 25-gun Frigate blueprints unlocked.",
                kind: .amassWealth, commodity: nil, quantity: 450_000, goldReward: 220_000, repReward: 80,
                unlocksCommodity: nil, unlocksShipClass: .frigate, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "custom_c7", actLabel: "ACT III • STORM HORIZON", title: "Wake of the Leviathan",
                    beats: [
                        StoryBeat(speakerName: "Barnaby", speakerRole: "Harbor Watch", artKey: "npc_bartender_barnaby", dialogue: "Thunder on a clear horizon, Captain! Grand Admiral Malakor Voss himself has sailed 'Leviathan's Wake' into the straits off {PORT} to take the Astrolabe over your cold hull!"),
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Master of Destiny", artKey: "captain_custom", dialogue: "Hoist every inch of canvas and light the battle lanterns. Destiny waits off {PORT}!")
                    ]
                )
            ),
            .init(
                chapter: 8, act: 3, title: "Wrath of Leviathan's Wake",
                briefing: "Sail toward {PORT} and sink Grand Admiral Malakor Voss aboard his flagship 'Leviathan's Wake' to decide the fate of the Caribbean!",
                completionText: "Leviathan's Wake sinks! The Obsidian Syndicate is shattered; Man-O-War unlocked.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 500_000, repReward: 150,
                unlocksCommodity: nil, unlocksShipClass: .manOWar,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Grand Admiral Malakor Voss", flagshipName: "Leviathan's Wake", flagshipKind: .pirateGalleon,
                    flagshipHull: 410, flagshipGuns: 26, reloadSeconds: 2.45, bounty: 165_000, escortCount: 2,
                    hailQuote: "Five syndicates knelt to build my armada, nameless wanderer! Hand over the Astrolabe or vanish beneath Leviathan's Wake!"
                ),
                completionScene: StoryScene(
                    id: "custom_c8", actLabel: "ACT III FINALE • VICTORY", title: "Master of the Golden Main",
                    beats: [
                        StoryBeat(speakerName: "Grand Admiral Malakor Voss", speakerRole: "Sinking Dreadnought", artKey: "ship_pirate", dialogue: "My grand syndicate... broken by a single free flagship..."),
                        StoryBeat(speakerName: "Free Captain", speakerRole: "Sovereign of the Main", artKey: "captain_custom", dialogue: "Empires chained by fear always shatter against free wind and true aim. The Astrolabe shines across an open sea—what legend shall we write?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "custom_c8",
                        crown: ("Accept Knighthood as Guardian of the Main", "Crown Ending • +105,000g • +60 Rep", "Every colonial fort fires a twenty-one-gun salute as your flagship passes.", "Sworn in as Knight-Commander of the Golden Main.", 105_000, 60),
                        merchant: ("Found the Golden Horizon Trading Dynasty", "Merchant Ending • +135,000g Bank", "Your white-sailed merchant fleet spans every port from Havana to Barbados.", "Founded the Golden Horizon Trading Dynasty.", 25_000, 135_000, nil, 0),
                        corsair: ("Sail Beyond the Map as an Immortal Corsair", "Corsair Ending • +150,000g", "Tavern songs celebrate your untamed banner for three hundred years.", "Sailed into legend with the Astrolabe of El Sol.", 150_000, 0, nil, 0)
                    ),
                    triggersVictoryOnClose: true
                )
            )
        ]
    }
}

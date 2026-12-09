import Foundation

enum StoryChaptersBastian {
    static func bastianChapters() -> [StoryCatalog.ChapterTemplate] {
        [
            .init(
                chapter: 1, act: 1, title: "Blood-Note Truce",
                briefing: "Prove to the wary Governor that Bastian Moreau can keep a bargain: deliver 12 crates of Sugar to {PORT} before bounty sharks sniff your wake.",
                completionText: "Temporary safe-conduct signed! Arms charters and Schooner yards unlocked.",
                kind: .deliverGoods, commodity: .sugar, quantity: 12, goldReward: 11_000, repReward: 15,
                unlocksCommodity: .arms, unlocksShipClass: .schooner, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "bastian_c1", actLabel: "ACT I • CHAPTER 1 COMPLETE", title: "The Mutineer's Forgery",
                    beats: [
                        StoryBeat(speakerName: "Port Moneylender", speakerRole: "{PORT} Syndicate Desk", artKey: "npc_moneylender", dialogue: "Hold your cutlass, Moreau! That 60,000-gold debt on your head wasn't borrowed by you—Jean-Luc Duras forged your skull-mark to buy three Syndicate warships before marooning you!"),
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Scourge of the Main", artKey: "captain_bastian", dialogue: "So Duras drinks Bordeaux on my credit while sticking me with the bill. Point me to the tavern fence who brokered his loan—I have an adjustment to make.")
                    ]
                )
            ),
            .init(
                chapter: 2, act: 1, title: "Shaking Down the Fence",
                briefing: "Sail to {PORT} and corner Jean-Luc Duras's syndicate debt-broker inside the Waterfront Tavern.",
                completionText: "Broker flipped! Textiles trading charters are now unlocked.",
                kind: .gatherIntel, commodity: nil, quantity: 1, goldReward: 16_000, repReward: 18,
                unlocksCommodity: .textiles, unlocksShipClass: nil, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "bastian_c2", actLabel: "ACT I • TAVERN SHAKE-DOWN", title: "Sixty Thousand Reasons",
                    beats: [
                        StoryBeat(speakerName: "Slick Gaspard", speakerRole: "Syndicate Fence", artKey: "npc_trader", dialogue: "Mercy, Captain Bastian! Jean-Luc swore the sharks ate you on Dead Man's Cay! He's serving Grand Admiral Voss now—and put a 15,000-gold bounty on your head!"),
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Scourge of the Main", artKey: "captain_bastian", dialogue: "Only fifteen thousand? Now I am insulted. Empty your pockets on the table, Gaspard, and choose how useful you want to be.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "bastian_c2",
                        crown: ("Sell Duras's Smuggling Routes for Royal Clemency", "Crown +1 • +10,000g • +24 Rep", "The Governor slashes your warrant list and pays 10,000g bounty silver.", "Traded Duras's smuggling routes for Crown clemency.", 10_000, 24),
                        merchant: ("Force Gaspard to Cancel 15,000g of Your Debt", "Merchant +1 • +12,000g Bank • +6 Textiles", "Threatened with audit, his syndicate deposits 12,000g in your bank and 6 Textiles!", "Forced Duras's fence to offset your blood-debt.", 4_000, 12_000, .textiles, 6),
                        corsair: ("Tear Up His Marker (-18,000g Debt) & Take Powder", "Corsair +1 • -18,000g Debt • +3 Fire Pots", "At pistol-point, Gaspard burns 18,000g of your debt ledger and hands over Fire Pots!", "Burned 18,000g of blood-debt at cutlass point.", 4_000, -18_000, .firePots, 3)
                    )
                )
            ),
            .init(
                chapter: 3, act: 1, title: "Dead Men Collect No Bounties",
                briefing: "Bounty hunters hired by Jean-Luc Duras are converging on your sea lanes. Sink 2 pirate squadrons to remind the Caribbean who Bastian Moreau is!",
                completionText: "Bounty hunters obliterated! Brigantine warships unlocked at shipyards.",
                kind: .huntPirates, commodity: nil, quantity: 2, goldReward: 28_000, repReward: 25,
                unlocksCommodity: nil, unlocksShipClass: .brigantine, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "bastian_c3", actLabel: "ACT I FINALE", title: "Fear Returns to the Main",
                    beats: [
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Scourge of the Main", artKey: "captain_bastian", dialogue: "Send their floating figureheads drifting into Duras's anchorage so he knows I am coming. Meanwhile, the garrison at {PORT} is paying triple margin for heavy Arms."),
                        StoryBeat(speakerName: "Master Shipwright", speakerRole: "Careening Wharf", artKey: "npc_shipwright", dialogue: "Gold clears debts and buys 20-gun broadsides, Captain. Haul 15 crates of Arms to {PORT}!")
                    ]
                )
            ),
            .init(
                chapter: 4, act: 2, title: "Gunrunning Under Royal Nose",
                briefing: "Deliver 15 crates of Arms to {PORT} to finance your war chest and pry Duras's allies away from the Obsidian Syndicate.",
                completionText: "Arms delivered! Tobacco trading and Barque hulls are now authorized.",
                kind: .deliverGoods, commodity: .arms, quantity: 15, goldReward: 52_000, repReward: 34,
                unlocksCommodity: .tobacco, unlocksShipClass: .barque, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "bastian_c4", actLabel: "ACT II • CHAPTER 4", title: "Mutineers on Their Knees",
                    beats: [
                        StoryBeat(speakerName: "Barnaby", speakerRole: "Harbor Lookout", artKey: "npc_bartender_barnaby", dialogue: "Captain Moreau! Two of your old boatswains who mutinied with Duras were drinking in my tavern—your crew has them trussed on the pier!"),
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Scourge of the Main", artKey: "captain_bastian", dialogue: "Well, lads—Dead Man's Cay agreed with me after all. Tell me where Duras keeps my old treasure chest, and perhaps you keep your ears.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "bastian_c4",
                        crown: ("Hand the Mutineers to Admiralty Gallows", "Crown +1 • +20,000g • +28 Rep", "The Admiralty pays full Crown head-money and praises your newfound order.", "Turned Duras's mutineers over for Crown bounty.", 20_000, 28),
                        merchant: ("Seize Their Hidden Tobacco Stash & Savings", "Merchant +1 • +24,000g Bank • +10 Tobacco", "Their hidden cove yields 24,000g in bankable coin and 10 crates of contraband Tobacco!", "Confiscated the mutineers' hidden merchant stash.", 5_000, 24_000, .tobacco, 10),
                        corsair: ("Erase 22,000g Debt From Their Syndicate Paymaster", "Corsair +1 • +12,000g • -22,000g Debt • +2 Chain", "You raid their syndicate paymaster—wiping 22,000g off your debt plus 12,000g and Chain Shot!", "Wiped 22,000g of debt by raiding Duras's paymaster.", 12_000, -22_000, .chainShot, 2)
                    )
                )
            ),
            .init(
                chapter: 5, act: 2, title: "The Traitor's First Mate",
                briefing: "Duras's ruthless Boatswain Rourke commands the stolen brig 'Red Mutiny' off {PORT}. Sail toward {PORT} and send her to the bottom!",
                completionText: "Red Mutiny crushed! Fine Wine charters unlock across the Main.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 90_000, repReward: 46,
                unlocksCommodity: .wine, unlocksShipClass: nil,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Boatswain Rourke", flagshipName: "Red Mutiny", flagshipKind: .pirateBrig,
                    flagshipHull: 230, flagshipGuns: 16, reloadSeconds: 2.7, bounty: 38_000, escortCount: 1,
                    hailQuote: "Ghost from Dead Man's Cay?! We marooned you once, Moreau—this time iron shot weights your boots!"
                ),
                completionScene: StoryScene(
                    id: "bastian_c5", actLabel: "ACT II • REVENGE AT SEA", title: "Map to the Traitor's Lair",
                    beats: [
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Smoking Quarterdeck", artKey: "captain_bastian", dialogue: "One traitor paid in full, one left to carve. Rourke's chart marks the fortified pirate haven where Duras stockpiled my stolen plunder."),
                        StoryBeat(speakerName: "Port Moneylender", speakerRole: "Creditor Envoy", artKey: "npc_moneylender", dialogue: "Crack that pirate fortress open, Moreau, and every syndicate banker in the Indies will kneel at your cabin door!")
                    ]
                )
            ),
            .init(
                chapter: 6, act: 2, title: "Plundering the Mutineer's Fort",
                briefing: "Storm and liberate Jean-Luc Duras's fortified pirate stronghold at {PORT} to reclaim your stolen war chest!",
                completionText: "Stronghold conquered! Gems trading and Spanish Galleon hulls unlocked.",
                kind: .liberatePort, commodity: nil, quantity: 1, goldReward: 160_000, repReward: 65,
                unlocksCommodity: .gems, unlocksShipClass: .galleon, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "bastian_c6", actLabel: "ACT II FINALE", title: "The Stolen Chest Reopened",
                    beats: [
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Conquered Citadel", artKey: "captain_bastian", dialogue: "My old sea-chest, still scarred from Cartagena—packed to the lid with Duras's blood-emeralds! Only Duras himself slipped out on the night tide."),
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "Admiralty Envoy", artKey: "npc_governor", dialogue: "The Crown offers a full pardon if you hoist royal colors over this port, Moreau—or will greed claim you again?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "bastian_c6",
                        crown: ("Hoist Royal Colors & Sign Privateer Pardon", "Crown +1 • +52,000g • +45 Rep", "Every colonial gun salutes Captain Moreau as an honored Privateer of the Realm.", "Signed a Royal Letter of Marque over the conquered fort.", 52_000, 45),
                        merchant: ("Buy Out the Port's Moneylenders & Vaults", "Merchant +1 • +72,000g Bank • +6 Gems", "You wipe the slate clean and bank 72,000g plus 6 crates of emeralds!", "Bought out the syndicate vaults to become creditor-in-chief.", 15_000, 72_000, .gems, 6),
                        corsair: ("Wipe Remaining Debt & Seize Sun-Idol Bombs", "Corsair +1 • +55,000g • -25,000g Debt • +2 Idol", "You torch the last debt ledgers (-25,000g debt), pocket 55,000g, and load 2 Sun-Idol Bombs!", "Torched the debt ledgers and seized Sun-Idol Bombs.", 55_000, -25_000, .idolBombs, 2)
                    )
                )
            ),
            .init(
                chapter: 7, act: 3, title: "King of the War Chest",
                briefing: "Clear your debts and build a Net Worth of at least 450,000 gold so your flagship outguns Jean-Luc Duras's dreadnought.",
                completionText: "Debt crushed & war chest overflowing! 25-gun Frigate hulls unlocked.",
                kind: .amassWealth, commodity: nil, quantity: 450_000, goldReward: 225_000, repReward: 80,
                unlocksCommodity: nil, unlocksShipClass: .frigate, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "bastian_c7", actLabel: "ACT III • BLOOD CHALLENGE", title: "Black Sails Off the Point",
                    beats: [
                        StoryBeat(speakerName: "Madame Camille", speakerRole: "Tavern Dispatch", artKey: "npc_bartender_camille", dialogue: "Bastian! Jean-Luc Duras sent a severed dagger nailed to my tavern door—he awaits you off {PORT} aboard your old dream flagship, 'Le Sang Royal'!"),
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Scourge of the Main", artKey: "captain_bastian", dialogue: "Tell the devil to stoke his furnace. Tonight Jean-Luc Duras pays principal and interest in lead.")
                    ]
                )
            ),
            .init(
                chapter: 8, act: 3, title: "Reckoning of Le Sang Royal",
                briefing: "Hunt down and sink traitor Jean-Luc Duras aboard 'Le Sang Royal' in the waters off {PORT}!",
                completionText: "Le Sang Royal sinks! Vengeance is yours and Man-O-War hulls unlock.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 520_000, repReward: 150,
                unlocksCommodity: nil, unlocksShipClass: .manOWar,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Jean-Luc Duras", flagshipName: "Le Sang Royal", flagshipKind: .pirateGalleon,
                    flagshipHull: 410, flagshipGuns: 26, reloadSeconds: 2.45, bounty: 165_000, escortCount: 2,
                    hailQuote: "You never knew when to stay dead, Bastian! Let Le Sang Royal's twenty-six guns finish what Dead Man's Cay started!"
                ),
                completionScene: StoryScene(
                    id: "bastian_c8", actLabel: "ACT III FINALE • VICTORY", title: "Sovereign of the Skull",
                    beats: [
                        StoryBeat(speakerName: "Jean-Luc Duras", speakerRole: "Capsizing Deck", artKey: "ship_pirate", dialogue: "Curse you, Moreau... the sea was supposed to be mine..."),
                        StoryBeat(speakerName: "Bastian Moreau", speakerRole: "Unconquered Scourge", artKey: "captain_bastian", dialogue: "The sea belongs to the captain who holds the weather gauge, Jean-Luc. Zero debt, half a million in gold, and twenty ports trembling at our topsails!")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "bastian_c8",
                        crown: ("Don the Gold Collar as Lord Admiral Privateer", "Crown Ending • +110,000g • +60 Rep", "The King pays you a fortune to police every corsair on the Main.", "Became Lord Admiral Privateer of the Crown.", 110_000, 60),
                        merchant: ("Rule Every Counting-House as Syndicate Kingpin", "Merchant Ending • +140,000g Bank", "From debtor to supreme maritime banker of the West Indies.", "Became the Debtless Syndicate Kingpin of twenty ports.", 25_000, 140_000, nil, 0),
                        corsair: ("Hoist the Black Flag Over the Golden Main", "Corsair Ending • +155,000g", "Every ship from Havana to Barbados salutes the Pirate King.", "Crowned Dread Sovereign of the Black Flag.", 155_000, 0, nil, 0)
                    ),
                    triggersVictoryOnClose: true
                )
            )
        ]
    }
}

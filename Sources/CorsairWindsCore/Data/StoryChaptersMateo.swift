import Foundation

enum StoryChaptersMateo {
    static func mateoChapters() -> [StoryCatalog.ChapterTemplate] {
        [
            .init(
                chapter: 1, act: 1, title: "The Fugitive Auditor",
                briefing: "Deliver 12 crates of Sugar to {PORT} to establish your colonial credit line while staying ahead of Don Rodrigo de Silva's inquisitor sloops.",
                completionText: "Credit line opened! Arms charters and Schooner shipyards are now authorized.",
                kind: .deliverGoods, commodity: .sugar, quantity: 12, goldReward: 10_000, repReward: 15,
                unlocksCommodity: .arms, unlocksShipClass: .schooner, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "mateo_c1", actLabel: "ACT I • CHAPTER 1 COMPLETE", title: "Silver Stamped With Skulls",
                    beats: [
                        StoryBeat(speakerName: "Port Moneylender", speakerRole: "{PORT} Counting-Desk", artKey: "npc_moneylender", dialogue: "Your Valdes Guild Seal still commands respect, Don Mateo. Look at the silver coins paid out by corsairs last night—stamped straight from the Seville Royal Mint!"),
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Imperial Financier", artKey: "captain_mateo", dialogue: "Batch Seven—the exact bullion chest Don Rodrigo accused me of stealing! An informant in the next port's tavern knows which transport hauled those chests west.")
                    ]
                )
            ),
            .init(
                chapter: 2, act: 1, title: "Ciphers in the Candlelight",
                briefing: "Sail to {PORT} and meet the exiled Seville mint-master hiding inside the Waterfront Tavern to trace de Silva's bullion laundry.",
                completionText: "Mint cipher decoded! Textiles trading charters are now unlocked.",
                kind: .gatherIntel, commodity: nil, quantity: 1, goldReward: 15_500, repReward: 18,
                unlocksCommodity: .textiles, unlocksShipClass: nil, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "mateo_c2", actLabel: "ACT I • TAVERN RENDEZVOUS", title: "The Double-Entry Conspiracy",
                    beats: [
                        StoryBeat(speakerName: "Mint-Master Vasco", speakerRole: "Covert Contact", artKey: "npc_trader", dialogue: "Don Mateo! De Silva is funneling King's silver to Grand Admiral Voss's Obsidian Syndicate in exchange for privateer protection over his personal mines!"),
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Imperial Financier", artKey: "captain_mateo", dialogue: "Two sets of royal books—and one signed pay-warrant right here in my hand. Let us put this warrant to immediate work.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "mateo_c2",
                        crown: ("Dispatch Notarized Copies to Loyal Viceroys", "Crown +1 • +9,000g • +22 Rep", "Loyal garrison commanders quietly open their arsenals to your flagship.", "Sent notarized mint audits to loyal Viceroys.", 9_000, 22),
                        merchant: ("Arbitrage De Silva's Silver Shipments", "Merchant +1 • +14,000g Bank • +7 Textiles", "Front-running de Silva's mint schedules nets 14,000g in clean bank profit!", "Front-ran Don Rodrigo's silver exchange rates.", 3_000, 14_000, .textiles, 7),
                        corsair: ("Hijack De Silva's Munitions Pay-Chest", "Corsair +1 • +14,500g • +3 Fire Pots", "Your boarding party intercepts his harbor launch for 14,500g and Fire Pots!", "Hijacked Don Rodrigo's harbor munitions chest.", 14_500, 0, .firePots, 3)
                    )
                )
            ),
            .init(
                chapter: 3, act: 1, title: "Hounds of the Inquisition",
                briefing: "De Silva hired red-sailed corsair hunters to burn your ledgers and your ship. Sink 2 pirate squadrons at sea to secure your wake.",
                completionText: "Hunters sunk! Brigantine hulls are now available at colonial shipyards.",
                kind: .huntPirates, commodity: nil, quantity: 2, goldReward: 27_000, repReward: 25,
                unlocksCommodity: nil, unlocksShipClass: .brigantine, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "mateo_c3", actLabel: "ACT I FINALE", title: "Contracts Written in Iron",
                    beats: [
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Imperial Financier", artKey: "captain_mateo", dialogue: "Cheap credit buys cannons, and heavy cannons protect credit. From the wreck of their lead sloop, we learned {PORT} desperately needs Arms to resist de Silva's extortion."),
                        StoryBeat(speakerName: "Master Shipwright", speakerRole: "Foundry Wharf", artKey: "npc_shipwright", dialogue: "Upgrade your hull and pack 15 crates of Arms, Don Mateo—that governor pays top sovereigns!")
                    ]
                )
            ),
            .init(
                chapter: 4, act: 2, title: "The Arsenal Charter",
                briefing: "Deliver 15 crates of Arms to {PORT} so its citadel can defy Don Rodrigo de Silva's corrupt tax fleet.",
                completionText: "Citadel fortified! Tobacco charters and Barque warships are now unlocked.",
                kind: .deliverGoods, commodity: .arms, quantity: 15, goldReward: 50_000, repReward: 34,
                unlocksCommodity: .tobacco, unlocksShipClass: .barque, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "mateo_c4", actLabel: "ACT II • CHAPTER 4", title: "The Captured Paymaster",
                    beats: [
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "{PORT} Citadel", artKey: "npc_governor", dialogue: "With your Arms mounted on our parapets, we arrested de Silva's visiting paymaster! His satchel holds promissory notes signed by half the Caribbean elite."),
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Imperial Financier", artKey: "captain_mateo", dialogue: "Every corrupt signature carries a price. Let us decide how to collect.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "mateo_c4",
                        crown: ("Cancel Coerced Debts of Loyal Officers", "Crown +1 • +18,000g • +28 Rep", "Freed naval captains pledge intelligence on de Silva's treasure flagship.", "Forgave coerced officer debts in the Crown's name.", 18_000, 28),
                        merchant: ("Call In the Notes Through Colonial Banks", "Merchant +1 • +25,000g Bank • +10 Tobacco", "Collecting principal at par deposits 25,000g and 10 crates of Tobacco into your holdings.", "Collected Don Rodrigo's promissory portfolio.", 4_000, 25_000, .tobacco, 10),
                        corsair: ("Squeeze Syndicate Debtors for War Tribute", "Corsair +1 • +28,000g • +2 Chain Shot", "Terrified conspirators pay 28,000g cash and two Chain Shot rigs to keep their names burned!", "Extracted war tribute from Syndicate conspirators.", 28_000, 0, .chainShot, 2)
                    )
                )
            ),
            .init(
                chapter: 5, act: 2, title: "Silver of the Shadow Galleon",
                briefing: "De Silva's vice-admiral commands 'El Martillo' off {PORT}, escorting stolen Seville bullion. Sail toward {PORT} and crush his flagship!",
                completionText: "El Martillo defeated! Fine Wine trading charters are now authorized.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 88_000, repReward: 46,
                unlocksCommodity: .wine, unlocksShipClass: nil,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Captain Salazar", flagshipName: "El Martillo", flagshipKind: .pirateBrig,
                    flagshipHull: 225, flagshipGuns: 15, reloadSeconds: 2.7, bounty: 36_000, escortCount: 1,
                    hailQuote: "Don Rodrigo sends his regards, fugitive accountant—your audit ends in shark-infested water!"
                ),
                completionScene: StoryScene(
                    id: "mateo_c5", actLabel: "ACT II • SEA VICTORY", title: "Vault of the False Inquisition",
                    beats: [
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Flagship Quarterdeck", artKey: "captain_mateo", dialogue: "Salazar's manifest confirms it all: three hundred chests of royal bullion sit hidden inside the pirate bastion at our next target, guarded under false pirate colors!"),
                        StoryBeat(speakerName: "Port Moneylender", speakerRole: "Guild Factor", artKey: "npc_moneylender", dialogue: "Take that fortress, Don Mateo, and de Silva loses his entire war treasury in a single afternoon.")
                    ]
                )
            ),
            .init(
                chapter: 6, act: 2, title: "Audit by Siege Fire",
                briefing: "Assault and liberate Don Rodrigo's covert Syndicate island bastion at {PORT} to seize his hidden bullion vault!",
                completionText: "Fortress seized! Gems trading and Spanish Galleons are now unlocked.",
                kind: .liberatePort, commodity: nil, quantity: 1, goldReward: 155_000, repReward: 65,
                unlocksCommodity: .gems, unlocksShipClass: .galleon, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "mateo_c6", actLabel: "ACT II FINALE", title: "The Seville Treasury Reclaimed",
                    beats: [
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Captured Treasury", artKey: "captain_mateo", dialogue: "Every missing silver bar accounted for to the last real—plus chests of uncut emeralds mined for the Obsidian Syndicate."),
                        StoryBeat(speakerName: "Colonial Banker", speakerRole: "Treasury Envoy", artKey: "npc_banker", dialogue: "With this evidence and treasure, you hold the financial fate of the Spanish Main in your ledger, Don Mateo.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "mateo_c6",
                        crown: ("Seal the Royal Bullion for Madrid's Audit", "Crown +1 • +48,000g • +42 Rep", "Royal envoys proclaim your innocence across every citadel on the Main.", "Restored the stolen Seville bullion under royal seal.", 48_000, 42),
                        merchant: ("Charter a Neutral Bullion Clearing Bank", "Merchant +1 • +70,000g Bank • +6 Gems", "Your new clearing bank credits you 70,000g and 6 crates of emeralds!", "Established a neutral Caribbean bullion reserve.", 14_000, 70_000, .gems, 6),
                        corsair: ("Fund Your Own Heavy Privateer Squadron", "Corsair +1 • +64,000g • +2 Sun-Idol Bombs", "You load 64,000g coin and two Sun-Idol Bombs to blow Don Rodrigo out of the water!", "Converted de Silva's vault into a privateer war chest.", 64_000, 0, .idolBombs, 2)
                    )
                )
            ),
            .init(
                chapter: 7, act: 3, title: "Sovereign Credit",
                briefing: "Build a total Net Worth of 450,000 gold so every colonial shipyard and foundry backs your flagship against Don Rodrigo's armada.",
                completionText: "Financial supremacy achieved! 25-gun Frigate hulls unlocked.",
                kind: .amassWealth, commodity: nil, quantity: 450_000, goldReward: 220_000, repReward: 80,
                unlocksCommodity: nil, unlocksShipClass: .frigate, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "mateo_c7", actLabel: "ACT III • FINAL SUMMONS", title: "The Black Crown Sails",
                    beats: [
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "Admiralty Dispatch", artKey: "npc_governor", dialogue: "Stripped of his hidden vaults, Don Rodrigo de Silva has gone rogue—sailing his 26-gun flagship 'La Corona Negra' toward {PORT} to burn the evidence and your ship with it!"),
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Imperial Financier", artKey: "captain_mateo", dialogue: "Good. Saving a trip to Seville will save five percent on powder. Weigh anchor!")
                    ]
                )
            ),
            .init(
                chapter: 8, act: 3, title: "Fall of La Corona Negra",
                briefing: "Intercept and sink Don Rodrigo de Silva aboard 'La Corona Negra' in open battle near {PORT}!",
                completionText: "La Corona Negra sinks! Your honor and dominion triumph; Man-O-War unlocked.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 500_000, repReward: 150,
                unlocksCommodity: nil, unlocksShipClass: .manOWar,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Don Rodrigo de Silva", flagshipName: "La Corona Negra", flagshipKind: .pirateGalleon,
                    flagshipHull: 395, flagshipGuns: 26, reloadSeconds: 2.5, bounty: 150_000, escortCount: 2,
                    hailQuote: "Empires are built on blood and plunder, little auditor—never on ink! Kneel before La Corona Negra!"
                ),
                completionScene: StoryScene(
                    id: "mateo_c8", actLabel: "ACT III FINALE • VICTORY", title: "The Final Audit",
                    beats: [
                        StoryBeat(speakerName: "Don Rodrigo de Silva", speakerRole: "Shattered Flagship", artKey: "ship_pirate", dialogue: "Curse your guns, Valdes... my gold... sinking into the trench..."),
                        StoryBeat(speakerName: "Mateo Valdes", speakerRole: "Master of the Main", artKey: "captain_mateo", dialogue: "Account closed, Don Rodrigo—paid in iron, witnessed by the sea. Now the Caribbean awaits its new charter.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "mateo_c8",
                        crown: ("Accept the Royal Seal as Grand Viceroy", "Crown Ending • +105,000g • +60 Rep", "Madrid names you Grand Viceroy of the Golden Main.", "Accepted the Viceroy's seal over the Spanish Main.", 105_000, 60),
                        merchant: ("Open the Free Caribbean Clearing House", "Merchant Ending • +135,000g Bank", "Every flag trades in peace under the Valdes Guild Seal.", "Founded the Free Caribbean Clearing House.", 25_000, 135_000, nil, 0),
                        corsair: ("Rule as Shadow Financier of Privateers", "Corsair Ending • +145,000g", "No fleet sails the Indies without your quiet five-percent blessing.", "Became Shadow Financier of the Corsair Brotherhood.", 145_000, 0, nil, 0)
                    ),
                    triggersVictoryOnClose: true
                )
            )
        ]
    }
}

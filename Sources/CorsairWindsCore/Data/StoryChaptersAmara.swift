import Foundation

enum StoryChaptersAmara {
    static func amaraChapters() -> [StoryCatalog.ChapterTemplate] {
        [
            .init(
                chapter: 1, act: 1, title: "Bread for the Outer Cays",
                briefing: "Break Commodore Blackwood's quiet embargo by delivering 12 crates of Sugar to {PORT} and rallying the local tavern keeper.",
                completionText: "Embargo breached! Arms charters and Schooner shipyards are now open.",
                kind: .deliverGoods, commodity: .sugar, quantity: 12, goldReward: 10_000, repReward: 15,
                unlocksCommodity: .arms, unlocksShipClass: .schooner, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "amara_c1", actLabel: "ACT I • CHAPTER 1 COMPLETE", title: "Whispers Behind the Bar",
                    beats: [
                        StoryBeat(speakerName: "Madame Camille", speakerRole: "{PORT} Tavern", artKey: "npc_bartender_camille", dialogue: "Bless your wide cargo hold, Amara! Three frontier sloops vanished last week—and sailors washed ashore wearing iron wrist-shackles stamped with an obsidian sun."),
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Queen of the Exchange", artKey: "captain_amara", dialogue: "Vane Blackwood's Chain Fleet. Nobody puts free sailors back in irons while the Azure Breeze floats. Pass word to every bartender on our ring!")
                    ]
                )
            ),
            .init(
                chapter: 2, act: 1, title: "The Bartenders' Cipher",
                briefing: "Sail to {PORT} and meet your covert tavern courier inside the Waterfront Tavern to map where Blackwood's press-gang brigs anchor.",
                completionText: "Spy ring united! Textiles trading charters are now unlocked.",
                kind: .gatherIntel, commodity: nil, quantity: 1, goldReward: 15_500, repReward: 18,
                unlocksCommodity: .textiles, unlocksShipClass: nil, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "amara_c2", actLabel: "ACT I • TAVERN NETWORK", title: "Rumors Worth More Than Gold",
                    beats: [
                        StoryBeat(speakerName: "Old Esteban", speakerRole: "Tavern Spymaster", artKey: "npc_bartender_barnaby", dialogue: "Our serving lasses copied Blackwood's wine-stained dispatch word for word, Amara! Wealthy plantation syndicates are paying him to press-gang independent crews."),
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Queen of the Exchange", artKey: "captain_amara", dialogue: "Knowledge is leverage, Esteban. Let us see how hard Blackwood's patrons squeal when we pull the right string.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "amara_c2",
                        crown: ("Expose the Press-Gangs to Colonial Courts", "Crown +1 • +9,000g • +22 Rep", "Outraged governors ban Blackwood's recruiters from friendly docks.", "Exposed Syndicate press-gangs to colonial courts.", 9_000, 22),
                        merchant: ("Boycott & Corner Their Plantation Exports", "Merchant +1 • +14,000g Bank • +7 Textiles", "Your dockworkers' boycott forces rivals to sell low, banking 14,000g and 7 Textiles!", "Cornered Syndicate plantation markets via dock boycott.", 3_000, 14_000, .textiles, 7),
                        corsair: ("Ambush the Press-Gang Pay Boat at Dusk", "Corsair +1 • +14,500g • +3 Fire Pots", "You free twelve pressed sailors and seize 14,500g plus three Fire Pots!", "Freed pressed sailors and looted Blackwood's pay boat.", 14_500, 0, .firePots, 3)
                    )
                )
            ),
            .init(
                chapter: 3, act: 1, title: "Shattering the Slaver Sloops",
                briefing: "Intercept and sink 2 pirate press-gang squadrons prowling the sea lanes before they seize another merchant crew.",
                completionText: "Sea lanes cleared! Brigantine hulls are now available at shipyards.",
                kind: .huntPirates, commodity: nil, quantity: 2, goldReward: 27_000, repReward: 26,
                unlocksCommodity: nil, unlocksShipClass: .brigantine, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "amara_c3", actLabel: "ACT I FINALE", title: "The Free Wind Coalition",
                    beats: [
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Queen of the Exchange", artKey: "captain_amara", dialogue: "Every sailor we pull from those wrecks joins a hundred friendly eyes across twenty docks. Now {PORT} sends word they need fine Textiles and medicine wraps after a blockade raid."),
                        StoryBeat(speakerName: "Harbor Merchant", speakerRole: "Coalition Factor", artKey: "npc_merchant", dialogue: "Supply {PORT}, Captain Solis, and the eastern islands will hail you as protector of the trade winds!")
                    ]
                )
            ),
            .init(
                chapter: 4, act: 2, title: "Sails of Solidarity",
                briefing: "Deliver 16 crates of Textiles to {PORT} to relieve the blockaded harbor and cement the Free Wind Coalition.",
                completionText: "Coalition forged! Tobacco trading and Barque hulls are now authorized.",
                kind: .deliverGoods, commodity: .textiles, quantity: 16, goldReward: 52_000, repReward: 35,
                unlocksCommodity: .tobacco, unlocksShipClass: .barque, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "amara_c4", actLabel: "ACT II • CHAPTER 4", title: "Spy in the Velvet Booth",
                    beats: [
                        StoryBeat(speakerName: "Madame Camille", speakerRole: "Coalition Envoy", artKey: "npc_bartender_camille", dialogue: "Amara, we caught a gilded Syndicate courier trying to bribe my cellar-boy to poison your water casks! He carries the patrol chart of Blackwood's taskmaster brig."),
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Queen of the Exchange", artKey: "captain_amara", dialogue: "Poisoning water casks—how gallant of Commodore Blackwood. What shall we do with his little messenger?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "amara_c4",
                        crown: ("Parade His Confession Before the Governor", "Crown +1 • +18,000g • +28 Rep", "The Governor issues letters of marque against every Chain Fleet hull.", "Won royal letters of marque against the Chain Fleet.", 18_000, 28),
                        merchant: ("Feed Him False Market Rumors to Ruin Blackwood", "Merchant +1 • +25,000g Bank • +9 Tobacco", "Blackwood's brokers buy worthless futures while you bank 25,000g and 9 Tobacco!", "Bankrupted Blackwood's brokers with false tavern intel.", 4_000, 25_000, .tobacco, 9),
                        corsair: ("Seize His Gold & Send Blackwood a Empty Cask", "Corsair +1 • +27,000g • +2 Chain Shot", "You claim 27,000g and Chain Shot, leaving Blackwood fuming across the Main!", "Sent Blackwood a mocking warning after taking his gold.", 27_000, 0, .chainShot, 2)
                    )
                )
            ),
            .init(
                chapter: 5, act: 2, title: "Breaking the Iron Taskmaster",
                briefing: "Blackwood's deputy commands the prison-brig 'Iron Collars' off {PORT}. Sail toward {PORT} and smash her rigging in naval combat!",
                completionText: "Prison-brig liberated! Fine Wine trading opens across all ports.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 88_000, repReward: 48,
                unlocksCommodity: .wine, unlocksShipClass: nil,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Captain Locke", flagshipName: "Iron Collars", flagshipKind: .pirateBrig,
                    flagshipHull: 220, flagshipGuns: 15, reloadSeconds: 2.7, bounty: 35_000, escortCount: 1,
                    hailQuote: "Commodore Blackwood promised ten thousand gold for the Tavern Queen in irons—strike your sails!"
                ),
                completionScene: StoryScene(
                    id: "amara_c5", actLabel: "ACT II • SEA LIBERATION", title: "Keys to the Island Stockade",
                    beats: [
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Flagship Quarterdeck", artKey: "captain_amara", dialogue: "Strike those chains off every prisoner belowdecks! They say hundreds of captured mariners and stolen gem chests are held inside Blackwood's sea fortress."),
                        StoryBeat(speakerName: "Old Esteban", speakerRole: "Free Wind Boatswain", artKey: "npc_bartender_barnaby", dialogue: "Point our bow at that fortress, Captain Solis—every tavern from Havana to Nevis is praying for our guns!")
                    ]
                )
            ),
            .init(
                chapter: 6, act: 2, title: "Dawn Over the Bastion",
                briefing: "Storm and liberate the Chain Fleet's fortified island stronghold at {PORT} to free its captive crews!",
                completionText: "Stronghold freed! Gems trading and Spanish Galleon warships unlocked.",
                kind: .liberatePort, commodity: nil, quantity: 1, goldReward: 155_000, repReward: 70,
                unlocksCommodity: .gems, unlocksShipClass: .galleon, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "amara_c6", actLabel: "ACT II FINALE", title: "Bells of Emancipation",
                    beats: [
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Liberated Harbor", artKey: "captain_amara", dialogue: "Hear that harbor bell ring across open water! No chain-ship will ever moor at this pier again—and Blackwood's gem vault lies open at our feet."),
                        StoryBeat(speakerName: "Harbor Merchant", speakerRole: "Freed Citizens' Council", artKey: "npc_merchant", dialogue: "Command us, Amara! How shall we put the Syndicate's captured wealth to work?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "amara_c6",
                        crown: ("Sign a Royal Free-Harbor Defense Compact", "Crown +1 • +48,000g • +42 Rep", "Crown garrisons pledge permanent defense of the newly freed harbor.", "Signed the Royal Free-Harbor Compact.", 48_000, 42),
                        merchant: ("Endow the Free Wind Cooperative Bank", "Merchant +1 • +70,000g Bank • +6 Gems", "Your cooperative bank deposits 70,000g and 6 crates of Gems under your seal!", "Endowed the Free Wind Cooperative Bank.", 14_000, 70_000, .gems, 6),
                        corsair: ("Forge a Liberation Fleet Arsenal", "Corsair +1 • +62,000g • +2 Sun-Idol Bombs", "Freed gunsmiths gift you 62,000g and two Sun-Idol Bombs to finish Blackwood!", "Armed the Liberation Fleet with Sun-Idol Bombs.", 62_000, 0, .idolBombs, 2)
                    )
                )
            ),
            .init(
                chapter: 7, act: 3, title: "Treasury of the Free Wind",
                briefing: "Amass a Net Worth of 450,000 gold through high-margin trade and banking to finance a flagship capable of facing Commodore Blackwood.",
                completionText: "Coalition treasury complete! 25-gun Frigate hulls are now authorized.",
                kind: .amassWealth, commodity: nil, quantity: 450_000, goldReward: 220_000, repReward: 80,
                unlocksCommodity: nil, unlocksShipClass: .frigate, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "amara_c7", actLabel: "ACT III • TAVERN ALERT", title: "Crimson Sails Sighted",
                    beats: [
                        StoryBeat(speakerName: "Barnaby", speakerRole: "Signal Rider", artKey: "npc_bartender_barnaby", dialogue: "Every signal fire along the coast is lit, Amara! Commodore Vane Blackwood has brought his 26-gun flagship 'Crimson Shackles' into the channel off {PORT}, vowing to burn your tavern network root and branch!"),
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Queen of the Exchange", artKey: "captain_amara", dialogue: "Let him come. Tonight the sea melts every chain he ever forged.")
                    ]
                )
            ),
            .init(
                chapter: 8, act: 3, title: "Ashes of Crimson Shackles",
                briefing: "Sail to the waters off {PORT} and sink Commodore Vane Blackwood aboard his dreadnought 'Crimson Shackles'!",
                completionText: "Crimson Shackles burns to the waterline! Man-O-War hulls unlocked.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 500_000, repReward: 150,
                unlocksCommodity: nil, unlocksShipClass: .manOWar,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Commodore Vane Blackwood", flagshipName: "Crimson Shackles", flagshipKind: .pirateGalleon,
                    flagshipHull: 390, flagshipGuns: 25, reloadSeconds: 2.5, bounty: 150_000, escortCount: 2,
                    hailQuote: "A tavern broker daring to cross broadsides with an Obsidian Commodore?! My guns will silence your whispers forever!"
                ),
                completionScene: StoryScene(
                    id: "amara_c8", actLabel: "ACT III FINALE • VICTORY", title: "Unchained Horizon",
                    beats: [
                        StoryBeat(speakerName: "Commodore Vane Blackwood", speakerRole: "Burning Quarterdeck", artKey: "ship_pirate", dialogue: "My fleet... scattered by tavern keepers and smugglers... how?!"),
                        StoryBeat(speakerName: "Amara Solis", speakerRole: "Liberator of the Main", artKey: "captain_amara", dialogue: "Never underestimate people fighting for their own horizon, Blackwood. Raise the glasses in every port—the Caribbean breathes free!")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "amara_c8",
                        crown: ("Enshrine the Royal Emancipation Charter", "Crown Ending • +105,000g • +60 Rep", "Every colonial governor ratifies your Free Harbor Charter into law.", "Ratified the Royal Emancipation Charter across the Indies.", 105_000, 60),
                        merchant: ("Lead the Twenty-Port Exchange Congress", "Merchant Ending • +135,000g Bank", "You preside as Undisputed Queen of the Caribbean Exchange.", "Crowned Queen of the Twenty-Port Exchange.", 25_000, 135_000, nil, 0),
                        corsair: ("Command the Free Corsair Brotherhood", "Corsair Ending • +145,000g", "Your swift liberation squadrons guard every horizon from tyranny.", "Took command of the Free Corsair Brotherhood.", 145_000, 0, nil, 0)
                    ),
                    triggersVictoryOnClose: true
                )
            )
        ]
    }
}

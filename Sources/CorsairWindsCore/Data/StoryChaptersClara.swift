import Foundation

enum StoryChaptersClara {
    static func claraChapters() -> [StoryCatalog.ChapterTemplate] {
        [
            .init(
                chapter: 1, act: 1, title: "Salvaging the MacLeod Seal",
                briefing: "Deliver 12 crates of Sugar to {PORT} before Director Sterling Kane's bailiffs foreclose on House MacLeod's last colonial trading license.",
                completionText: "License defended! Arms trading and Schooner shipyards are now authorized.",
                kind: .deliverGoods, commodity: .sugar, quantity: 12, goldReward: 10_000, repReward: 15,
                unlocksCommodity: .arms, unlocksShipClass: .schooner, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "clara_c1", actLabel: "ACT I • CHAPTER 1 COMPLETE", title: "Ink That Does Not Match",
                    beats: [
                        StoryBeat(speakerName: "Colonial Banker", speakerRole: "{PORT} Counting-House", artKey: "npc_banker", dialogue: "You beat Kane's courier by half a tide, Miss MacLeod! Look closely at the debt bond Kane filed against your father—the wax seal was pressed in Curacao ink, not Edinburgh."),
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Heir of the Trade Ledger", artKey: "captain_clara", dialogue: "A forgery! And only one master engraver in the Caribbean cuts copper plates that clean. Time to pay a quiet visit to the tavern underground.")
                    ]
                )
            ),
            .init(
                chapter: 2, act: 1, title: "The Forger's Copper Plate",
                briefing: "Sail to {PORT} and meet the underground ledger-broker inside the Waterfront Tavern to trace who paid for the forged MacLeod bonds.",
                completionText: "Forgery plate acquired! Textiles trading is now unlocked.",
                kind: .gatherIntel, commodity: nil, quantity: 1, goldReward: 15_500, repReward: 18,
                unlocksCommodity: .textiles, unlocksShipClass: nil, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "clara_c2", actLabel: "ACT I • TAVERN INTRIGUE", title: "The Obsidian Ledger",
                    beats: [
                        StoryBeat(speakerName: "Madame Camille", speakerRole: "Tavern Broker", artKey: "npc_bartender_camille", dialogue: "Careful, darling—Sterling Kane paid ten thousand sovereigns to ruin your father because Lord MacLeod refused to launder plunder for the Obsidian Syndicate!"),
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Heir of the Trade Ledger", artKey: "captain_clara", dialogue: "With this copper plate, I can prove the forgery in court—or bleed Kane's own credit lines dry first.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "clara_c2",
                        crown: ("Register the Evidence With Crown Magistrates", "Crown +1 • +9,000g • +22 Rep", "Royal magistrates freeze Kane's local tariffs and salute House MacLeod's integrity.", "Filed forgery plates with the High Magistrate.", 9_000, 22),
                        merchant: ("Short-Sell Kane's Syndicate Notes", "Merchant +1 • +15,000g Bank • +6 Textiles", "Your counter-drafts trigger a run on Kane's brokers, funneling 15,000g straight into your bank!", "Short-sold Sterling Kane's syndicate notes.", 2_000, 15_000, .textiles, 6),
                        corsair: ("Forge a Raid Order on Kane's Powder Barge", "Corsair +1 • +13,000g • +3 Fire Pots", "Kane's own guards hand over 13,000g and three crates of Fire Pots before realizing the trick!", "Used Kane's seal to loot his own powder barge.", 13_000, 0, .firePots, 3)
                    )
                )
            ),
            .init(
                chapter: 3, act: 1, title: "Broadsides & Bailiffs",
                briefing: "Furious at your survival, Sterling Kane hired corsair privateers to sink MacLeod vessels on sight. Destroy 2 pirate squadrons at sea.",
                completionText: "Mercenaries routed! Brigantine warships are now unlocked.",
                kind: .huntPirates, commodity: nil, quantity: 2, goldReward: 27_000, repReward: 25,
                unlocksCommodity: nil, unlocksShipClass: .brigantine, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "clara_c3", actLabel: "ACT I FINALE", title: "Blood on the Balance Sheet",
                    beats: [
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Heir of the Trade Ledger", artKey: "captain_clara", dialogue: "Kane's hired bullies fight worse than his accountants add. Their captain's log reveals Kane is cornering European Textiles to bankrupt {PORT}'s merchants."),
                        StoryBeat(speakerName: "Harbor Merchant", speakerRole: "Guild Factor", artKey: "npc_merchant", dialogue: "Break his textile stranglehold at {PORT}, Captain MacLeod, and every guild hall in the Indies will back your banner!")
                    ]
                )
            ),
            .init(
                chapter: 4, act: 2, title: "Breaking the Velvet Monopoly",
                briefing: "Deliver 16 crates of Textiles to {PORT} to shatter Director Kane's artificial price squeeze and win the Merchant Council's backing.",
                completionText: "Monopoly broken! Tobacco charters and Barque hulls are now authorized.",
                kind: .deliverGoods, commodity: .textiles, quantity: 16, goldReward: 52_000, repReward: 34,
                unlocksCommodity: .tobacco, unlocksShipClass: .barque, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "clara_c4", actLabel: "ACT II • CHAPTER 4", title: "The Turncoat Clerk",
                    beats: [
                        StoryBeat(speakerName: "Colonial Banker", speakerRole: "{PORT} Exchange", artKey: "npc_banker", dialogue: "Kane's textile cartel collapsed within an hour of your docking! His panicking chief clerk begs asylum—offering the route of Kane's bullion transport frigate."),
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Heir of the Trade Ledger", artKey: "captain_clara", dialogue: "My father sits in a damp cell while Kane ships stolen MacLeod gold across my sea. What price for your tongue, clerk?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "clara_c4",
                        crown: ("Grant Immunity for Sworn Crown Testimony", "Crown +1 • +18,000g • +28 Rep", "The clerk signs a full deposition implicating Kane's Obsidian Syndicate board.", "Secured sworn testimony against Director Kane.", 18_000, 28),
                        merchant: ("Recruit Him to Run Your Colonial Bank Desk", "Merchant +1 • +26,000g Bank • +8 Tobacco", "He redirects 26,000g in dormant dividends back into House MacLeod's vault!", "Turned Kane's chief clerk into a MacLeod auditor.", 4_000, 26_000, .tobacco, 8),
                        corsair: ("Take His Cipher & Ransom Him Back to Kane", "Corsair +1 • +28,000g • +2 Chain Shot", "You pocket 28,000g ransom and two Chain Shot bundles while humiliating Kane publicly!", "Ransomed Kane's chief clerk after copying his cipher.", 28_000, 0, .chainShot, 2)
                    )
                )
            ),
            .init(
                chapter: 5, act: 2, title: "Seizing the Bullion Courier",
                briefing: "Kane's armored treasury frigate 'Gilded Bailiff' is hauling your family's seized silver past {PORT}. Sail toward {PORT} and capture her in battle!",
                completionText: "Treasury frigate defeated! Wine charters open across the colonies.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 88_000, repReward: 46,
                unlocksCommodity: .wine, unlocksShipClass: nil,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Commodore Finch", flagshipName: "Gilded Bailiff", flagshipKind: .pirateBrig,
                    flagshipHull: 220, flagshipGuns: 15, reloadSeconds: 2.7, bounty: 35_000, escortCount: 1,
                    hailQuote: "By order of Director Sterling Kane, the Highland Star and her insolvent captain are forfeit to our guns!"
                ),
                completionScene: StoryScene(
                    id: "clara_c5", actLabel: "ACT II • SEA VICTORY", title: "Prisoner of the Island Vault",
                    beats: [
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Flagship Quarterdeck", artKey: "captain_clara", dialogue: "Look at this transfer warrant in Finch's strongbox—my father isn't in London at all! Kane secretly moved him to an Obsidian Syndicate island fortress right here in the Caribbean!"),
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "Dispatch Rider", artKey: "npc_governor", dialogue: "Then every gun you mount counts double, Clara. Crack that pirate bastion open and bring Lord MacLeod home!")
                    ]
                )
            ),
            .init(
                chapter: 6, act: 2, title: "Chains of the Counting-House",
                briefing: "Assault and liberate the Syndicate fortress at {PORT} to rescue your imprisoned father and seize Kane's offshore gem depository!",
                completionText: "Father rescued & port liberated! Gems trading and Spanish Galleons unlocked.",
                kind: .liberatePort, commodity: nil, quantity: 1, goldReward: 155_000, repReward: 65,
                unlocksCommodity: .gems, unlocksShipClass: .galleon, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "clara_c6", actLabel: "ACT II FINALE", title: "Reunion in the Ruins",
                    beats: [
                        StoryBeat(speakerName: "Alistair MacLeod", speakerRole: "Freed Patriarch", artKey: "npc_banker", dialogue: "Clara! When the fortress masonry shook under those rapid broadsides, I knew none other than my daughter commanded the guns!"),
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Heir of the Trade Ledger", artKey: "captain_clara", dialogue: "Rest in safe harbor, Father. Inside Kane's vault lies the Syndicate's diamond reserve. How shall House MacLeod deploy it?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "clara_c6",
                        crown: ("Back Royal War Bonds Against the Syndicate", "Crown +1 • +48,000g • +40 Rep", "The Crown restores every MacLeod title and grants diplomatic port privileges.", "Backed Royal War Bonds to crush the Syndicate.", 48_000, 40),
                        merchant: ("Capitalize the New MacLeod Reserve Bank", "Merchant +1 • +72,000g Bank • +6 Gems", "Your bank vault swells by 72,000g alongside 6 crates of prime Caribbean Gems!", "Founded the MacLeod Reserve Bank.", 12_000, 72_000, .gems, 6),
                        corsair: ("Melt the Vault Into Siege Ordnance", "Corsair +1 • +62,000g • +2 Sun-Idol Bombs", "You arm your flagship with Sun-Idol Bombs and 62,000g war pay for Kane's throat!", "Turned Kane's gem reserve into siege ordnance.", 62_000, 0, .idolBombs, 2)
                    )
                )
            ),
            .init(
                chapter: 7, act: 3, title: "Hostile Takeover",
                briefing: "Outbid Sterling Kane's remaining backers by building a Net Worth of 450,000 gold—forcing Kane himself to take to the sea aboard his dreadnought.",
                completionText: "Syndicate credit crushed! 25-gun Frigate warships are now unlocked.",
                kind: .amassWealth, commodity: nil, quantity: 450_000, goldReward: 220_000, repReward: 80,
                unlocksCommodity: nil, unlocksShipClass: .frigate, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "clara_c7", actLabel: "ACT III • MARKET COUP", title: "Bankrupting a Tyrant",
                    beats: [
                        StoryBeat(speakerName: "Alistair MacLeod", speakerRole: "MacLeod Counting-House", artKey: "npc_banker", dialogue: "Every bourse from Kingston to Curacao just rejected Sterling Kane's paper! Desperate to flee with the Syndicate's last gold reserves, he has weighed anchor off {PORT} aboard 'Sovereign Debt'."),
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Heir of the Trade Ledger", artKey: "captain_clara", dialogue: "No debtor leaves the Caribbean without settling his bill in full. Clear the gun decks!")
                    ]
                )
            ),
            .init(
                chapter: 8, act: 3, title: "Foreclosure by Cannonade",
                briefing: "Intercept and sink Director Sterling Kane aboard his treasure dreadnought 'Sovereign Debt' in the sea lanes off {PORT}!",
                completionText: "Sovereign Debt sinks! House MacLeod reigns supreme and Man-O-War hulls unlock.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 500_000, repReward: 150,
                unlocksCommodity: nil, unlocksShipClass: .manOWar,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Director Sterling Kane", flagshipName: "Sovereign Debt", flagshipKind: .pirateGalleon,
                    flagshipHull: 390, flagshipGuns: 25, reloadSeconds: 2.5, bounty: 150_000, escortCount: 2,
                    hailQuote: "Insolvent upstart! Thirty brass guns sit behind my oak bulwarks—let us see your ledger survive a broadside!"
                ),
                completionScene: StoryScene(
                    id: "clara_c8", actLabel: "ACT III FINALE • VICTORY", title: "The Ledger Balanced",
                    beats: [
                        StoryBeat(speakerName: "Director Sterling Kane", speakerRole: "Captured in Longboat", artKey: "npc_moneylender", dialogue: "Mercy, MacLeod! Half a million in European bearer bonds sit dry in my coat—name your terms!"),
                        StoryBeat(speakerName: "Clara MacLeod", speakerRole: "Victor of the Exchange", artKey: "captain_clara", dialogue: "Your ledger is closed forever, Kane. Only one question remains: what empire rises in its place?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "clara_c8",
                        crown: ("Deliver Kane & His Bonds to Royal Justice", "Crown Ending • +100,000g • +60 Rep", "The Crown appoints you Royal Chancellor of the West Indies.", "Delivered Sterling Kane to royal irons.", 100_000, 60),
                        merchant: ("Absorb His Syndicate Into House MacLeod", "Merchant Ending • +135,000g Bank", "House MacLeod becomes the supreme banking dynasty of the New World.", "Merged every colonial exchange under House MacLeod.", 25_000, 135_000, nil, 0),
                        corsair: ("Crown Yourself Privateer Queen of Bullion", "Corsair Ending • +145,000g", "Every treasure convoy on the Main now pays safe-passage tribute to your guns.", "Founded an independent privateer bullion republic.", 145_000, 0, nil, 0)
                    ),
                    triggersVictoryOnClose: true
                )
            )
        ]
    }
}

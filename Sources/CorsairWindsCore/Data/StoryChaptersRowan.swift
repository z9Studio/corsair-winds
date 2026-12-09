import Foundation

enum StoryChaptersRowan {
    static func rowanChapters() -> [StoryCatalog.ChapterTemplate] {
        [
            .init(
                chapter: 1, act: 1, title: "Ash on the Reef Chart",
                briefing: "Deliver 12 crates of Sugar to the Governor of {PORT} to earn your royal charter and trace the wreck salvagers who sold your mother's brass sextant.",
                completionText: "Charter granted! Arms licenses and Schooner shipyards are now open.",
                kind: .deliverGoods, commodity: .sugar, quantity: 12, goldReward: 9_500, repReward: 15,
                unlocksCommodity: .arms, unlocksShipClass: .schooner, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "rowan_c1", actLabel: "ACT I • CHAPTER 1 COMPLETE", title: "The Scorched Sextant",
                    beats: [
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "{PORT} Residency", artKey: "npc_governor", dialogue: "Your Sugar arrived ahead of the blockade, Captain Vance! As promised, here is the impounded sextant pulled from a Syndicate courier boat."),
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Waterfront Prodigy", artKey: "captain_rowan", dialogue: "My mother's initials—'E.V.'—and a musket ball dent through the brass arc! No storm made that scar. Garrick Thorne boarded her."),
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "{PORT} Residency", artKey: "npc_governor", dialogue: "A scarred gunner from Thorne's crew is hiding inside the tavern at our next port. Seek him out before Syndicate assassins silence him.")
                    ]
                )
            ),
            .init(
                chapter: 2, act: 1, title: "The Gunner in the Shadows",
                briefing: "Sail to {PORT}, enter the Waterfront Tavern, and meet the fugitive gunner who witnessed the sinking of Elena Vance's survey brig.",
                completionText: "Intel secured! Textiles trading charters are now authorized.",
                kind: .gatherIntel, commodity: nil, quantity: 1, goldReward: 15_000, repReward: 18,
                unlocksCommodity: .textiles, unlocksShipClass: nil, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "rowan_c2", actLabel: "ACT I • TAVERN RENDEZVOUS", title: "Confession Over Spiced Rum",
                    beats: [
                        StoryBeat(speakerName: "One-Eyed Hal", speakerRole: "Defector Gunner", artKey: "npc_trader", dialogue: "Lower that pistol, lad—I refused to fire on Elena Vance's brig! Garrick Thorne wanted her Hidden Shoal Charts for Grand Admiral Voss. Worse: a Crown dock official sold her sailing schedule!"),
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Waterfront Prodigy", artKey: "captain_rowan", dialogue: "You hold Thorne's signed signal cipher right there in oilcloth. Hand it over, and tell me who betrayed her.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "rowan_c2",
                        crown: ("Send Hal Under Royal Witness Guard", "Crown +1 • +8,000g • +22 Rep", "Admiralty marshals escort Hal to testify against Thorne's harbor spies.", "Placed defector Hal under Crown protection.", 8_000, 22),
                        merchant: ("Auction Thorne's Safe-Passage Codes", "Merchant +1 • +12,000g Bank • +8 Textiles", "Grateful textile factors deposit 12,000g in your bank for safe convoy timings.", "Sold Syndicate convoy schedules to the Merchant Guild.", 3_000, 12_000, .textiles, 8),
                        corsair: ("Seize Thorne's Powder Cache", "Corsair +1 • +14,000g • +3 Fire Pots", "You raid the Syndicate's cove cache before dawn, loading gold and incendiary Fire Pots!", "Plundered Garrick Thorne's secret cove cache.", 14_000, 0, .firePots, 3)
                    )
                )
            ),
            .init(
                chapter: 3, act: 1, title: "Wolfpack in the Windwards",
                briefing: "Garrick Thorne dispatched hunter sloops to burn every witness ship. Sink 2 pirate squadrons at sea to break his dragnet.",
                completionText: "Hunter wolfpack crushed! Brigantine hulls are now available at shipyards.",
                kind: .huntPirates, commodity: nil, quantity: 2, goldReward: 26_000, repReward: 25,
                unlocksCommodity: nil, unlocksShipClass: .brigantine, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "rowan_c3", actLabel: "ACT I FINALE", title: "Flotsam of the Hunters",
                    beats: [
                        StoryBeat(speakerName: "Master Shipwright", speakerRole: "Naval Drydock", artKey: "npc_shipwright", dialogue: "Fine shooting, Rowan! Your mother drafted half the hull frames in my yard. From floating debris on Thorne's raiders, we learned he's starving the garrison at {PORT} of cannon arms."),
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Waterfront Prodigy", artKey: "captain_rowan", dialogue: "Then we outfit a Brigantine, pack our hold with Arms, and break his siege head-on.")
                    ]
                )
            ),
            .init(
                chapter: 4, act: 2, title: "Guns for the Besieged",
                briefing: "Deliver 15 crates of Arms to the beleaguered garrison at {PORT} before Thorne's raiders storm their seawall.",
                completionText: "Garrison rearmed! Tobacco charters and Barque warships are now unlocked.",
                kind: .deliverGoods, commodity: .arms, quantity: 15, goldReward: 48_000, repReward: 32,
                unlocksCommodity: .tobacco, unlocksShipClass: .barque, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "rowan_c4", actLabel: "ACT II • CHAPTER 4", title: "The Harbor-Master's Treason",
                    beats: [
                        StoryBeat(speakerName: "Colonial Governor", speakerRole: "{PORT} Residency", artKey: "npc_governor", dialogue: "Your muskets saved our walls—and caught our own Deputy Harbor-Master signaling Thorne's frigate by lantern! He admits selling your mother's route three years ago."),
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Waterfront Prodigy", artKey: "captain_rowan", dialogue: "Three years of grief because a clerk wanted Syndicate silver. Look at me, traitor—where is Garrick Thorne anchored?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "rowan_c4",
                        crown: ("Turn Him Over to Naval Court-Martial", "Crown +1 • +18,000g • +28 Rep", "The Admiralty rewards your discipline and strips every Syndicate clerk from office.", "Delivered the traitorous Harbor-Master to Crown justice.", 18_000, 28),
                        merchant: ("Confiscate His Estates for Dock Families", "Merchant +1 • +22,000g Bank • +10 Tobacco", "You liquidate his smuggling warehouse, banking 22,000g and 10 crates of fine Tobacco.", "Seized the traitor's mercantile estates.", 5_000, 22_000, .tobacco, 10),
                        corsair: ("Force Him to Lure Thorne Into a Trap", "Corsair +1 • +26,000g • +2 Chain Shot", "Under your cutlass, he signals a false treasure prize—netting you 26,000g and Chain Shot!", "Used the traitor's lantern code to bait Syndicate ships.", 26_000, 0, .chainShot, 2)
                    )
                )
            ),
            .init(
                chapter: 5, act: 2, title: "Talons of the Vulture",
                briefing: "Garrick Thorne's vanguard warship 'Black Talon' has been sighted prowling near {PORT}. Sail toward {PORT} and defeat his vanguard in open battle!",
                completionText: "Vanguard defeated! Wine charters open as Thorne retreats toward his island fortress.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 85_000, repReward: 45,
                unlocksCommodity: .wine, unlocksShipClass: nil,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "First Mate Vane", flagshipName: "Black Talon", flagshipKind: .pirateBrig,
                    flagshipHull: 210, flagshipGuns: 14, reloadSeconds: 2.8, bounty: 32_000, escortCount: 1,
                    hailQuote: "Elena Vance's whelp?! Captain Thorne paid double gold to send you down beside your mother's wreck!"
                ),
                completionScene: StoryScene(
                    id: "rowan_c5", actLabel: "ACT II • SEA VICTORY", title: "Half of the Reef Atlas",
                    beats: [
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Flagship Quarterdeck", artKey: "captain_rowan", dialogue: "We pulled an iron dispatch cylinder from Black Talon's flooding cabin—half of my mother's Hidden Reef Atlas! The remaining pages sit locked inside Thorne's pirate bastion."),
                        StoryBeat(speakerName: "Master Shipwright", speakerRole: "Quarterdeck Counsel", artKey: "npc_shipwright", dialogue: "A coastal fortress won't fall to light shot, Captain. Load Chain Shot and Sun-Idol Bombs before we storm those batteries!")
                    ]
                )
            ),
            .init(
                chapter: 6, act: 2, title: "Shattering the Syndicate Drydock",
                briefing: "Storm and liberate the fortified pirate stronghold at {PORT} to reclaim the rest of Elena Vance's stolen Reef Atlas!",
                completionText: "Bastion liberated! Gems trading and heavy Spanish Galleons are now unlocked.",
                kind: .liberatePort, commodity: nil, quantity: 1, goldReward: 150_000, repReward: 65,
                unlocksCommodity: .gems, unlocksShipClass: .galleon, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "rowan_c6", actLabel: "ACT II FINALE", title: "Vault Beneath the Bastion",
                    beats: [
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Liberated Citadel", artKey: "captain_rowan", dialogue: "The Reef Atlas is whole again—and look at the margin notes in my mother's hand! She discovered an Obsidian Syndicate war-vault funding thirty warships."),
                        StoryBeat(speakerName: "Colonial Banker", speakerRole: "Captured Vault", artKey: "npc_banker", dialogue: "Forty chests of uncut gems and naval blueprints lie inside this citadel, Captain. Who claims jurisdiction over the spoils?")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "rowan_c6",
                        crown: ("Endow a Royal Lighthouse & Patrol Fund", "Crown +1 • +45,000g • +40 Rep", "Every colonial port hails your honor and slashes harbor fees for your flagship.", "Dedicated the bastion vault to Caribbean lighthouses.", 45_000, 40),
                        merchant: ("Charter a Free Shipwrights' Exchange", "Merchant +1 • +65,000g Bank • +6 Gems", "You bank 65,000g and claim 6 crates of uncut Gems to finance a heavy flagship.", "Founded the Free Shipwrights' Exchange.", 15_000, 65_000, .gems, 6),
                        corsair: ("Arm Your Crew With Fortress Ordnance", "Corsair +1 • +60,000g • +2 Sun-Idol Bombs", "You load 60,000g in prize coin and two devastating Sun-Idol Bombs straight into your magazine!", "Claimed the bastion's Sun-Idol Bomb magazine.", 60_000, 0, .idolBombs, 2)
                    )
                )
            ),
            .init(
                chapter: 7, act: 3, title: "Keel of Vengeance",
                briefing: "Garrick Thorne commands a heavily armored 28-gun dreadnought. Amass a Net Worth of at least 450,000 gold across cash, bank, cargo, and fleet to outfit a battle flagship.",
                completionText: "War chest assembled! Admiralty yards now authorize 25-gun Frigate hulls.",
                kind: .amassWealth, commodity: nil, quantity: 450_000, goldReward: 210_000, repReward: 75,
                unlocksCommodity: nil, unlocksShipClass: .frigate, nemesisSpec: nil,
                completionScene: StoryScene(
                    id: "rowan_c7", actLabel: "ACT III • WAR COUNCIL", title: "Sails on the Horizon",
                    beats: [
                        StoryBeat(speakerName: "Barnaby", speakerRole: "The Blue Anchor", artKey: "npc_bartender_barnaby", dialogue: "Rowan! Lookouts off {PORT} just spotted black-and-iron topsails flying the Obsidian Vulture pennant. Garrick Thorne himself has come out to finish you!"),
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Waterfront Prodigy", artKey: "captain_rowan", dialogue: "Run out every cannon and double-shot the lower deck. For Elena Vance—we end this at sea!")
                    ]
                )
            ),
            .init(
                chapter: 8, act: 3, title: "Grave of the Iron Vulture",
                briefing: "Intercept and sink your arch-nemesis Garrick Thorne aboard 'The Iron Vulture' in the waters off {PORT}!",
                completionText: "The Iron Vulture sinks beneath the Caribbean swells! Man-O-War blueprints unlocked.",
                kind: .huntNemesis, commodity: nil, quantity: 1, goldReward: 480_000, repReward: 150,
                unlocksCommodity: nil, unlocksShipClass: .manOWar,
                nemesisSpec: NemesisEncounterSpec(
                    commanderName: "Garrick Thorne", flagshipName: "The Iron Vulture", flagshipKind: .pirateGalleon,
                    flagshipHull: 380, flagshipGuns: 24, reloadSeconds: 2.5, bounty: 140_000, escortCount: 2,
                    hailQuote: "Your mother refused to kneel before the Obsidian Syndicate, dock-rat—now join her at the bottom of the Main!"
                ),
                completionScene: StoryScene(
                    id: "rowan_c8", actLabel: "ACT III FINALE • VICTORY", title: "The Compass Points Home",
                    beats: [
                        StoryBeat(speakerName: "Garrick Thorne", speakerRole: "Sinking Quarterdeck", artKey: "ship_pirate", dialogue: "Impossible... a Kingston dockhand shattered The Iron Vulture's oak ribs... Voss's armada is finished..."),
                        StoryBeat(speakerName: "Rowan Vance", speakerRole: "Victor of the Main", artKey: "captain_rowan", dialogue: "Rest easy, Mother. Your charts are safe, your killer lies beneath the waves, and the sea lanes belong to free sailors once more.")
                    ],
                    choices: StoryCatalog.standardTriadChoices(
                        prefix: "rowan_c8",
                        crown: ("Present the Complete Atlas to the Crown", "Crown Ending • +100,000g • +60 Rep", "You return triumphant to Port Royale under royal salute.", "Entrusted the Vance Atlas to build royal lighthouses.", 100_000, 60),
                        merchant: ("Publish the Open Sea Atlas for All Guilds", "Merchant Ending • +120,000g Bank", "Every merchant house across twenty ports honors the Vance Charter.", "Published the Open Sea Atlas for free captains.", 30_000, 120_000, nil, 0),
                        corsair: ("Keep the Secret Passages for Your Fleet", "Corsair Ending • +140,000g", "No navy on earth can ever track your sails through the hidden reefs.", "Kept the Hidden Reef passages as a free corsair lord.", 140_000, 0, nil, 0)
                    ),
                    triggersVictoryOnClose: true
                )
            )
        ]
    }
}

import Foundation

public enum StoryHarborEncounters {
    public static func allTemplates(for state: GameState) -> [StoryScene] {
        let prof = CaptainProfile.profile(for: state.captainID)
        let capArt = prof.artKey
        let capName = state.captainDisplayName
        let nem = prof.nemesisName
        let nemShip = prof.nemesisShipName

        return [
            StoryScene(
                id: "enc_assassin_pier",
                actLabel: "HARBOR INTRIGUE • MIDNIGHT WATCH",
                title: "Dagger by the Powder Magazine",
                beats: [
                    StoryBeat(speakerName: "Barnaby", speakerRole: "Night Pier Watch", artKey: "npc_bartender_barnaby", dialogue: "Wake the watch, \(capName)! We caught a cloaked saboteur climbing your anchor cable with a slow-match aimed at your powder room—carrying gold stamped with \(nem)'s seal!"),
                    StoryBeat(speakerName: capName, speakerRole: prof.title, artKey: capArt, dialogue: "So \(nem) fears meeting the \(state.ship.name) gun-to-gun and resorts to dockside arson. Bring the wretch under the lantern!")
                ],
                choices: StoryCatalog.standardTriadChoices(
                    prefix: "enc_assassin",
                    crown: ("Deliver the Saboteur to the Garrison Guard", "Crown +1 • +6,500g • +16 Rep", "The Garrison Commander awards 6,500g head-money and doubles pier patrols.", "Foiled an assassin hired by \(nem).", 6_500, 16),
                    merchant: ("Pay Him Double to Name Syndicate Warehouses", "Merchant +1 • +11,000g Bank • +5 Sugar", "His confession lets your factors seize 11,000g in Syndicate deposits!", "Flipped \(nem)'s saboteur for warehouse intel.", 2_000, 11_000, .sugar, 5),
                    corsair: ("Send Him Back Tied to an Empty Powder Keg", "Corsair +1 • +8,000g • +1 Chain Shot", "You take his 8,000g purse and Chain Shot rig, sending \(nem) a humiliating reply!", "Sent \(nem)'s assassin back on an empty keg.", 8_000, 0, .chainShot, 1)
                )
            ),
            StoryScene(
                id: "enc_nemesis_letter",
                actLabel: "HARBOR INTRIGUE • BLACK-WAXED SEAL",
                title: "A Bribe From \(nem)",
                beats: [
                    StoryBeat(speakerName: "Curio Master Thorne", speakerRole: "Harbor Courier", artKey: "npc_trader", dialogue: "A rider left this black-waxed cylinder impaled on the tavern post for you, Captain. Inside sits a bearer draft from \(nem) aboard \(nemShip)—offering truce gold if you abandon the Caribbean."),
                    StoryBeat(speakerName: capName, speakerRole: prof.title, artKey: capArt, dialogue: "When an Obsidian commander offers gold before iron, his knees are already shaking. How do we answer?")
                ],
                choices: StoryCatalog.standardTriadChoices(
                    prefix: "enc_letter",
                    crown: ("Burn the Bribe on the Residency Steps", "Crown +1 • +8,000g • +20 Rep", "Cheering merchants match the burned draft with an 8,000g patriot purse!", "Burned \(nem)'s bribe in public defiance.", 8_000, 20),
                    merchant: ("Cash His Bearer Draft & Keep Hunting Him", "Merchant +1 • +15,000g Bank", "You cash \(nem)'s 15,000g draft at the Colonial Bank before he can cancel it!", "Cashed \(nem)'s truce draft and kept hunting him.", 2_000, 15_000, nil, 0),
                    corsair: ("Buy Siege Powder With His Coin", "Corsair +1 • +6,000g • +1 Sun-Idol Bomb", "You convert his truce bribe straight into a devastating Sun-Idol Bomb!", "Turned \(nem)'s bribe coin into a Sun-Idol Bomb.", 6_000, 0, .idolBombs, 1)
                )
            ),
            StoryScene(
                id: "enc_stranded_chartmakers",
                actLabel: "HARBOR ENCOUNTER • REEF SURVIVORS",
                title: "The Wrecked Survey Crew",
                beats: [
                    StoryBeat(speakerName: "Master Shipwright", speakerRole: "Careening Slip", artKey: "npc_shipwright", dialogue: "Captain \(capName), three half-drowned surveyors just drifted in on a broken mast—an Obsidian raider burned their cutter for charting hidden trade currents."),
                    StoryBeat(speakerName: capName, speakerRole: prof.title, artKey: capArt, dialogue: "Give them dry coats and rum. Those current soundings could shift fortunes across {PORT}.")
                ],
                choices: StoryCatalog.standardTriadChoices(
                    prefix: "enc_chart",
                    crown: ("Fund Their Safe Passage to Port Royale", "Crown +1 • +5,500g • +18 Rep", "Admiralty cartographers reimburse your kindness with 5,500g and high honors.", "Rescued Crown reef surveyors from Syndicate wreckers.", 5_500, 18),
                    merchant: ("Hire Them to Optimize Your Trade Routes", "Merchant +1 • +12,000g Bank • +6 Cocoa", "Their current charts shave days off your hauls, earning 12,000g in bank credit!", "Hired rescued chartmakers into your merchant house.", 2_000, 12_000, .cocoa, 6),
                    corsair: ("Use Their Soundings to Raid a Syndicate Hulk", "Corsair +1 • +9,500g • +2 Fire Pots", "Slipping through the shoal at dusk nets 9,500g and two crates of Fire Pots!", "Used shoal soundings to raid a Syndicate supply hulk.", 9_500, 0, .firePots, 2)
                )
            ),
            StoryScene(
                id: "enc_mutinous_snow",
                actLabel: "HARBOR INTRIGUE • FOGGY ANCHORAGE",
                title: "The Unpaid Obsidian Prize-Crew",
                beats: [
                    StoryBeat(speakerName: "Madame Camille", speakerRole: "Waterfront Whisper", artKey: "npc_bartender_camille", dialogue: "Slip a glance toward the outer buoy, \(capName). A battered Syndicate transport anchored without lantern lights—her unpaid deckhands want to sell their officer's cargo and desert!"),
                    StoryBeat(speakerName: capName, speakerRole: prof.title, artKey: capArt, dialogue: "Even the Obsidian Syndicate's own crews are turning against their masters. Move before the harbor watch spots her!")
                ],
                choices: StoryCatalog.standardTriadChoices(
                    prefix: "enc_snow",
                    crown: ("Escort the Prize Into Admiralty Custody", "Crown +1 • +9,000g • +18 Rep", "You claim a clean 9,000g Admiralty salvage share and pardon the deserters.", "Impounded a deserting Obsidian transport for the Crown.", 9_000, 18),
                    merchant: ("Buy Out Their Hold at Distressed Prices", "Merchant +1 • +13,000g Bank • +5 Arms", "Reselling their manifest locally clears 13,000g into your bank plus 5 crates of Arms!", "Bought out a mutinous Syndicate cargo manifest.", 2_000, 13_000, .arms, 5),
                    corsair: ("Strip Her Gun Deck Under Midnight Fog", "Corsair +1 • +10,000g • -6,000g Debt • +1 Chain", "You haul off 10,000g, erase 6,000g in syndicate markers, and claim Chain Shot!", "Stripped an Obsidian transport in the night mist.", 10_000, -6_000, .chainShot, 1)
                )
            )
        ]
    }

    public static func triggerOnArrivalIfEligible(
        at portID: String,
        fromCombat: Bool,
        state: inout GameState,
        rng: inout SeededRandom
    ) {
        guard state.mode == .story,
              !fromCombat,
              !state.isVictory,
              !state.isGameOver,
              state.story.pendingScene == nil,
              state.ports[portID]?.isPirateHeld == false else { return }

        let busyAtPort = state.activeQuests.contains { q in
            q.targetPortID == portID || QuestEngine.canTurnIn(q, state: state)
        }
        guard !busyAtPort, rng.chance(0.28) else { return }

        let unseen = allTemplates(for: state).filter { !state.story.seenEncounterIDs.contains($0.id) }
        guard !unseen.isEmpty else { return }
        let picked = unseen[rng.nextInt(in: 0...(unseen.count - 1))]
        let portName = PortCatalog.definition(for: portID).name
        state.story.seenEncounterIDs.insert(picked.id)
        state.story.pendingScene = StoryEngine.instantiateScene(picked, portName: portName, state: state)
    }
}

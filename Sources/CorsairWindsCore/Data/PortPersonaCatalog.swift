import Foundation

public struct PortPersona: Sendable, Equatable {
    public let tavernName: String
    public let bartenderName: String
    public let bartenderArtKey: String
    public let traderName: String
    public let governorHallName: String
    public let greetingQuotes: [String]
    public let banterQuotes: [String]
}

/// Regional Caribbean tavern names, bartenders, curio masters, and governor residencies across all 20 ports.
public enum PortPersonaCatalog {
    public static func persona(for portID: String) -> PortPersona {
        switch portID {
        case "port_royale":
            return PortPersona(
                tavernName: "The Blue Anchor",
                bartenderName: "Barnaby",
                bartenderArtKey: "npc_bartender_barnaby",
                traderName: "Curio Master Thorne",
                governorHallName: "Port Royale Residency",
                greetingQuotes: [
                    "Well blow me down—you brought your ship back in one piece, Captain! Pull up an oak barrel before the watch drinks the cask dry.",
                    "Back in Port Royale with dry powder and standing masts? That calls for a tall measure of Kingston spiced rum."
                ],
                banterQuotes: [
                    "Word along the Naval Pier says the Obsidian Syndicate is secretly arming corsair forts in the outer islands.",
                    "Never clear the harbor fort with empty gunports when your hold is heavy with sugar—raiders smell rich cargo a league downwind."
                ]
            )
        case "barbados", "nevis", "antigua":
            return PortPersona(
                tavernName: "The Velvet Galleon",
                bartenderName: "Madame Camille",
                bartenderArtKey: "npc_bartender_camille",
                traderName: "Curio Master Sterling",
                governorHallName: "\(PortCatalog.definition(for: portID).name) Manor",
                greetingQuotes: [
                    "Check your lit fuses at the door, Captain! Half my patrons tonight just stepped off a smoking broadside.",
                    "Brush the sea salt off your coat and sit by the lantern, Captain. What brings your canvas east to the Windwards?"
                ],
                banterQuotes: [
                    "Plantation sugar runs cheap across the eastern islands whenever a bumper harvest lands—fill your hold and haul north!",
                    "When a wandering curio master takes the corner booth, claim their relic fast—next month's tide carries them to another cay."
                ]
            )
        case "havana", "santo_domingo", "porto_rico":
            return PortPersona(
                tavernName: "La Taberna del Sol",
                bartenderName: "Catalina",
                bartenderArtKey: "npc_bartender_camille",
                traderName: "Curio Master Morales",
                governorHallName: "\(PortCatalog.definition(for: portID).name) Citadel",
                greetingQuotes: [
                    "Lower your voice near the harbor inspectors' table, Captain—customs patrols have been impounding unlicensed cargo all week.",
                    "Finest aged cane spirit in the Greater Antilles! Even the citadel officers slip through our back alley after midnight."
                ],
                banterQuotes: [
                    "Tobacco and sugar pour out of these plantations like river water, while fine European textiles command a king's ransom.",
                    "A Smuggler's False Crate will save your fortune if you ever dare slip banned wine or tobacco past customs."
                ]
            )
        case "cartagena", "caraccas", "portobelo":
            return PortPersona(
                tavernName: "The Silver Doubloon",
                bartenderName: "Old Esteban",
                bartenderArtKey: "npc_bartender_barnaby",
                traderName: "Curio Master Thorne",
                governorHallName: "\(PortCatalog.definition(for: portID).name) Palace",
                greetingQuotes: [
                    "Bullion convoys load silver bars along this coast every season—and every privateer on the Main has a spyglass trained on the bay!",
                    "Welcome ashore on the Spanish Main, Captain! Keep one palm on your ledger and the other on your cutlass hilt."
                ],
                banterQuotes: [
                    "Once a pirate bastion falls to your guns, gem cutters open their vaults across the Main—richest margins on the sea!",
                    "Colonial bank deposits earn steady compound interest and can never be looted in battle. Never carry all your gold on deck."
                ]
            )
        case "curacao", "st_thomas", "martinique", "guadeloupe":
            return PortPersona(
                tavernName: "The Gilded Compass",
                bartenderName: "Madame Colette",
                bartenderArtKey: "npc_bartender_camille",
                traderName: "Curio Master Sterling",
                governorHallName: "\(PortCatalog.definition(for: portID).name) Chancellery",
                greetingQuotes: [
                    "Dutch ledgers, French vintages, and English sovereigns—every flag drinks in truce beneath my rafters, Captain.",
                    "Ah, a captain of taste! Our cellar holds Bordeaux casks that outlived three Atlantic gales."
                ],
                banterQuotes: [
                    "Watch the market supply closely—dumping fifty crates into a small island market will depress their bid price overnight.",
                    "Sun-Idol Bombs cost a fortune at the foundry, yet nothing shatters a Syndicate sea fortress faster."
                ]
            )
        default:
            return PortPersona(
                tavernName: "The Rusted Cutlass",
                bartenderName: "Gideon",
                bartenderArtKey: "npc_bartender_barnaby",
                traderName: "Curio Master Lafitte",
                governorHallName: "\(PortCatalog.definition(for: portID).name) Garrison",
                greetingQuotes: [
                    "Out here on the frontier coast, nobody asks whose colors you flew yesterday—only whether your coin rings true!",
                    "Mind your head on the mahogany ship-beams, Captain. What'll you have poured?"
                ],
                banterQuotes: [
                    "Frontier timber and cocoa sell dirt-cheap along the western mainland; eastern island shipyards pay triple for seasoned oak!",
                    "Moneylenders charge fierce monthly interest. Borrow only when a high-margin voyage can clear the note fast."
                ]
            )
        }
    }

    /// Dynamic bartender tips blending active story whispers, regional harbor events, and local trade spreads.
    public static func bartenderTip(for state: GameState, tick: Int) -> String {
        let persona = Self.persona(for: state.currentPortID)
        let def = PortCatalog.definition(for: state.currentPortID)
        if state.mode == .story, tick % 4 == 0, let storyQuest = state.activeQuests.first(where: \.isMainStory) {
            let prof = CaptainProfile.profile(for: state.captainID)
            if let dest = storyQuest.targetPortID {
                return "\"Keep this between us, Captain—sailors bound from \(PortCatalog.definition(for: dest).name) swear \(prof.nemesisName)'s agents are watching that harbor closely.\""
            }
            return "\"Every deckhand in the tavern is talking about your feud with \(prof.nemesisName) aboard \(prof.nemesisShipName). Stay sharp out there!\""
        }
        if let port = state.currentPort, port.activeEvent != .none && tick % 3 == 0 {
            return "\"Have you seen the docks? \(port.activeEvent.displayName) in \(def.name)! \(port.activeEvent.marketImpactSummary)\""
        }
        if tick % 3 == 1 {
            let exports = def.exports.map(\.displayName).joined(separator: " and ")
            let imports = def.imports.map(\.displayName).joined(separator: " and ")
            return "\"Local merchants here in \(def.name) have plenty of cheap \(exports), and they're paying top gold for \(imports).\""
        }
        let quotes = persona.banterQuotes
        return "\"\(quotes[abs(tick) % max(1, quotes.count)])\""
    }
}

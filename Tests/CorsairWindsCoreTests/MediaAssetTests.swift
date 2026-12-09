import Testing
@testable import CorsairWindsCore
@testable import CorsairWindsMedia

@Suite("Artwork Bundle Integrity")
struct MediaAssetTests {
    @Test("Every referenced game art key loads cleanly from CorsairWindsMedia bundle")
    func allArtKeysPresentAndLoadable() {
        var requiredKeys: Set<String> = [
            "title_hero",
            "caribbean_map",
            "combat_ocean_bg",
            "app_icon",
            "ship_pirate",
            "fort_bastion",
            "harbor_british",
            "harbor_spanish",
            "harbor_french_dutch",
            "harbor_frontier",
            "ui_parchment_tex",
            "ui_wood_planks",
            "ui_ship_bow",
            "ui_scroll_banner",
            "ui_cutlass",
            "ui_cannon_icon",
            "npc_bartender_barnaby",
            "npc_bartender_camille",
            "npc_trader",
            "npc_governor",
            "npc_banker",
            "npc_moneylender",
            "npc_shipwright",
            "npc_merchant"
        ]
        for captain in CaptainProfile.catalog { requiredKeys.insert(captain.artKey) }
        for ship in ShipClass.allCases { requiredKeys.insert(ship.artKey) }
        for building in BuildingType.allCases { requiredKeys.insert(building.artKey) }
        for commodity in Commodity.allCases { requiredKeys.insert(commodity.artKey) }
        for ammo in SpecialAmmo.allCases { requiredKeys.insert(ammo.artKey) }
        for item in ItemCatalog.allItems { requiredKeys.insert(item.artKey) }

        #expect(requiredKeys.count == 62)
        for key in requiredKeys.sorted() {
            #expect(ArtCatalog.hasArt(named: key), "Missing art resource: \(key).png")
            let image = ArtCatalog.image(named: key)
            #expect(image != nil, "Failed to decode NSImage for: \(key)")
            #expect((image?.size.width ?? 0) >= 128, "Unexpectedly tiny image for: \(key)")
        }
    }
}

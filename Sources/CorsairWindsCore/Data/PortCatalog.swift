import Foundation

public enum PortCatalog {
    public static let allPorts: [PortDefinition] = [
        PortDefinition(id: "antigua", name: "Antigua", region: "Lesser Antilles", normalizedX: 0.880, normalizedY: 0.585, exports: [.sugar, .cotton], imports: [.timber, .arms]),
        PortDefinition(id: "barbados", name: "Barbados", region: "Lesser Antilles", normalizedX: 0.935, normalizedY: 0.400, exports: [.sugar, .wine], imports: [.fish, .textiles]),
        PortDefinition(id: "belize", name: "Belize", region: "Western Main", normalizedX: 0.175, normalizedY: 0.595, exports: [.timber, .cocoa], imports: [.wine, .textiles]),
        PortDefinition(id: "caraccas", name: "Caraccas", region: "Spanish Main", normalizedX: 0.725, normalizedY: 0.270, exports: [.cocoa, .tobacco], imports: [.arms, .textiles]),
        PortDefinition(id: "cartagena", name: "Cartagena", region: "Spanish Main", normalizedX: 0.510, normalizedY: 0.265, exports: [.gems, .cocoa], imports: [.wine, .arms]),
        PortDefinition(id: "curacao", name: "Curacao", region: "Dutch Antilles", normalizedX: 0.675, normalizedY: 0.335, exports: [.textiles, .wine], imports: [.tobacco, .sugar]),
        PortDefinition(id: "freeport", name: "Freeport", region: "Bahamas", normalizedX: 0.540, normalizedY: 0.880, exports: [.fish, .arms], imports: [.sugar, .wine]),
        PortDefinition(id: "great_cayman", name: "Great Cayman", region: "Greater Antilles", normalizedX: 0.375, normalizedY: 0.715, exports: [.fish, .cotton], imports: [.timber, .tobacco]),
        PortDefinition(id: "guadeloupe", name: "Guadeloupe", region: "Lesser Antilles", normalizedX: 0.885, normalizedY: 0.520, exports: [.sugar, .cocoa], imports: [.arms, .wine]),
        PortDefinition(id: "havana", name: "Havana", region: "Greater Antilles", normalizedX: 0.345, normalizedY: 0.870, exports: [.tobacco, .sugar], imports: [.textiles, .arms]),
        PortDefinition(id: "martinique", name: "Martinique", region: "Lesser Antilles", normalizedX: 0.895, normalizedY: 0.455, exports: [.wine, .sugar], imports: [.timber, .fish]),
        PortDefinition(id: "merida", name: "Merida", region: "Yucatan", normalizedX: 0.145, normalizedY: 0.775, exports: [.cotton, .timber], imports: [.arms, .gems]),
        PortDefinition(id: "nevis", name: "Nevis", region: "Lesser Antilles", normalizedX: 0.848, normalizedY: 0.615, exports: [.sugar, .cotton], imports: [.cocoa, .wine]),
        PortDefinition(id: "port_royale", name: "Port Royale", region: "Greater Antilles", normalizedX: 0.455, normalizedY: 0.640, exports: [.arms, .sugar], imports: [.tobacco, .gems]),
        PortDefinition(id: "porto_rico", name: "Porto Rico", region: "Greater Antilles", normalizedX: 0.755, normalizedY: 0.655, exports: [.tobacco, .cocoa], imports: [.textiles, .fish]),
        PortDefinition(id: "portobelo", name: "Portobelo", region: "Isthmus", normalizedX: 0.405, normalizedY: 0.220, exports: [.gems, .timber], imports: [.wine, .textiles]),
        PortDefinition(id: "san_juan_del_norte", name: "San Juan Del Norte", region: "Central America", normalizedX: 0.285, normalizedY: 0.355, exports: [.timber, .cocoa], imports: [.arms, .wine]),
        PortDefinition(id: "santo_domingo", name: "Santo Domingo", region: "Greater Antilles", normalizedX: 0.655, normalizedY: 0.650, exports: [.tobacco, .cotton], imports: [.arms, .gems]),
        PortDefinition(id: "st_thomas", name: "St. Thomas", region: "Virgin Islands", normalizedX: 0.805, normalizedY: 0.665, exports: [.textiles, .wine], imports: [.sugar, .tobacco]),
        PortDefinition(id: "trujillo", name: "Trujillo", region: "Central America", normalizedX: 0.235, normalizedY: 0.515, exports: [.fish, .timber], imports: [.cotton, .arms])
    ]

    public static let byID: [String: PortDefinition] = Dictionary(
        uniqueKeysWithValues: allPorts.map { ($0.id, $0) }
    )

    public static func definition(for id: String) -> PortDefinition {
        byID[id] ?? allPorts[0]
    }

    public static func distance(from a: String, to b: String) -> Double {
        let p1 = definition(for: a)
        let p2 = definition(for: b)
        let dx = p1.normalizedX - p2.normalizedX
        let dy = p1.normalizedY - p2.normalizedY
        return (dx * dx + dy * dy).squareRoot()
    }

    public static func harborArtKey(for portID: String) -> String {
        switch portID {
        case "port_royale", "barbados", "antigua", "nevis", "freeport", "great_cayman":
            return "harbor_british"
        case "havana", "cartagena", "caraccas", "santo_domingo", "porto_rico", "portobelo":
            return "harbor_spanish"
        case "curacao", "st_thomas", "martinique", "guadeloupe":
            return "harbor_french_dutch"
        default:
            return "harbor_frontier"
        }
    }
}

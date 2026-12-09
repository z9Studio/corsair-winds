import Foundation

public struct SeaWaypoint: Codable, Sendable, Equatable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// Computes open-water Caribbean sea-lane paths avoiding Cuba, Hispaniola, Yucatan, Central & South America.
public enum SeaRoutePlanner {
    private static let seaNodes: [String: SeaWaypoint] = [
        "yucatan_nw": SeaWaypoint(x: 0.165, y: 0.875),
        "yucatan_n": SeaWaypoint(x: 0.245, y: 0.880),
        "yucatan_ch": SeaWaypoint(x: 0.245, y: 0.755),
        "florida_strait": SeaWaypoint(x: 0.365, y: 0.915),
        "freeport_w": SeaWaypoint(x: 0.465, y: 0.895),
        "bahama_e": SeaWaypoint(x: 0.590, y: 0.810),
        "atlantic_n": SeaWaypoint(x: 0.765, y: 0.745),
        "windward_n": SeaWaypoint(x: 0.545, y: 0.740),
        "windward_s": SeaWaypoint(x: 0.535, y: 0.640),
        "honduras_gulf": SeaWaypoint(x: 0.245, y: 0.595),
        "trujillo_off": SeaWaypoint(x: 0.290, y: 0.545),
        "gracias_cape": SeaWaypoint(x: 0.355, y: 0.505),
        "nicaragua_off": SeaWaypoint(x: 0.345, y: 0.375),
        "panama_bay": SeaWaypoint(x: 0.385, y: 0.275),
        "jamaica_w": SeaWaypoint(x: 0.405, y: 0.655),
        "jamaica_s": SeaWaypoint(x: 0.460, y: 0.585),
        "west_basin": SeaWaypoint(x: 0.435, y: 0.475),
        "central_basin": SeaWaypoint(x: 0.560, y: 0.495),
        "hispaniola_s": SeaWaypoint(x: 0.645, y: 0.575),
        "mona_s": SeaWaypoint(x: 0.720, y: 0.605),
        "mona_n": SeaWaypoint(x: 0.722, y: 0.715),
        "virgin_s": SeaWaypoint(x: 0.795, y: 0.615),
        "east_basin": SeaWaypoint(x: 0.725, y: 0.485),
        "leeward_w": SeaWaypoint(x: 0.825, y: 0.550),
        "windward_arc_w": SeaWaypoint(x: 0.840, y: 0.445),
        "barbados_w": SeaWaypoint(x: 0.895, y: 0.385),
        "colombia_nw": SeaWaypoint(x: 0.485, y: 0.325),
        "guajira_n": SeaWaypoint(x: 0.595, y: 0.415),
        "venezuela_sea": SeaWaypoint(x: 0.695, y: 0.375)
    ]

    private static let seaEdges: [(String, String)] = [
        ("yucatan_nw", "yucatan_n"), ("yucatan_n", "yucatan_ch"), ("yucatan_n", "florida_strait"),
        ("florida_strait", "freeport_w"), ("freeport_w", "bahama_e"), ("bahama_e", "windward_n"),
        ("bahama_e", "atlantic_n"), ("atlantic_n", "mona_n"), ("atlantic_n", "virgin_s"),
        ("windward_n", "windward_s"), ("mona_n", "mona_s"),
        ("yucatan_ch", "honduras_gulf"), ("yucatan_ch", "jamaica_w"),
        ("honduras_gulf", "trujillo_off"), ("honduras_gulf", "jamaica_w"),
        ("trujillo_off", "gracias_cape"), ("gracias_cape", "nicaragua_off"), ("gracias_cape", "west_basin"),
        ("nicaragua_off", "panama_bay"), ("nicaragua_off", "west_basin"),
        ("panama_bay", "colombia_nw"), ("panama_bay", "west_basin"),
        ("jamaica_w", "jamaica_s"), ("jamaica_w", "west_basin"),
        ("jamaica_s", "west_basin"), ("jamaica_s", "central_basin"), ("jamaica_s", "windward_s"),
        ("windward_s", "central_basin"), ("windward_s", "hispaniola_s"),
        ("west_basin", "central_basin"), ("west_basin", "colombia_nw"),
        ("central_basin", "hispaniola_s"), ("central_basin", "east_basin"),
        ("central_basin", "colombia_nw"), ("central_basin", "guajira_n"),
        ("hispaniola_s", "mona_s"), ("hispaniola_s", "east_basin"),
        ("mona_s", "virgin_s"), ("mona_s", "east_basin"),
        ("virgin_s", "leeward_w"), ("virgin_s", "east_basin"),
        ("east_basin", "leeward_w"), ("east_basin", "windward_arc_w"), ("east_basin", "venezuela_sea"),
        ("leeward_w", "windward_arc_w"), ("windward_arc_w", "barbados_w"), ("windward_arc_w", "venezuela_sea"),
        ("colombia_nw", "guajira_n"), ("guajira_n", "venezuela_sea"), ("venezuela_sea", "barbados_w")
    ]

    private static let portAnchors: [String: [String]] = [
        "merida": ["yucatan_nw"],
        "havana": ["florida_strait", "yucatan_n"],
        "freeport": ["freeport_w", "bahama_e"],
        "belize": ["honduras_gulf"],
        "trujillo": ["trujillo_off"],
        "san_juan_del_norte": ["nicaragua_off"],
        "portobelo": ["panama_bay"],
        "great_cayman": ["yucatan_ch", "jamaica_w", "honduras_gulf"],
        "port_royale": ["jamaica_s", "jamaica_w"],
        "santo_domingo": ["hispaniola_s", "mona_s"],
        "porto_rico": ["mona_s", "virgin_s"],
        "st_thomas": ["virgin_s", "atlantic_n"],
        "nevis": ["leeward_w", "virgin_s"],
        "antigua": ["leeward_w"],
        "guadeloupe": ["leeward_w", "windward_arc_w"],
        "martinique": ["windward_arc_w"],
        "barbados": ["barbados_w"],
        "cartagena": ["colombia_nw"],
        "curacao": ["venezuela_sea", "guajira_n"],
        "caraccas": ["venezuela_sea"]
    ]

    /// Returns a smooth curved sequence of normalized (0...1, 0...1) sea coordinates from origin to destination.
    public static func curvedRoute(from originID: String, to destinationID: String) -> [SeaWaypoint] {
        let startDef = PortCatalog.definition(for: originID)
        let endDef = PortCatalog.definition(for: destinationID)
        let startPt = SeaWaypoint(x: startDef.normalizedX, y: startDef.normalizedY)
        let endPt = SeaWaypoint(x: endDef.normalizedX, y: endDef.normalizedY)
        guard originID != destinationID else { return [startPt] }

        let rawPoints = shortestSeaPolyline(from: originID, startPt: startPt, to: destinationID, endPt: endPt)
        let curvedControl = injectGentleCurveIfShort(rawPoints)
        return sampleCatmullRom(points: curvedControl, segmentsPerSpan: 10)
    }

    public static func totalNormalizedLength(of route: [SeaWaypoint]) -> Double {
        guard route.count >= 2 else { return 0 }
        var total = 0.0
        for i in 1..<route.count {
            total += dist(route[i - 1], route[i])
        }
        return total
    }

    private static func shortestSeaPolyline(
        from originID: String,
        startPt: SeaWaypoint,
        to destID: String,
        endPt: SeaWaypoint
    ) -> [SeaWaypoint] {
        var nodes = seaNodes
        nodes["__start"] = startPt
        nodes["__end"] = endPt

        var adj: [String: [String]] = [:]
        func connect(_ a: String, _ b: String) {
            adj[a, default: []].append(b)
            adj[b, default: []].append(a)
        }
        for (a, b) in seaEdges { connect(a, b) }
        for a in portAnchors[originID] ?? ["central_basin"] { connect("__start", a) }
        for b in portAnchors[destID] ?? ["central_basin"] { connect("__end", b) }

        var distMap: [String: Double] = ["__start": 0]
        var prev: [String: String] = [:]
        var unvisited = Set(nodes.keys)

        while !unvisited.isEmpty {
            guard let u = unvisited.min(by: { (distMap[$0] ?? .infinity) < (distMap[$1] ?? .infinity) }),
                  let du = distMap[u], du.isFinite else { break }
            unvisited.remove(u)
            if u == "__end" { break }
            guard let pu = nodes[u] else { continue }
            for v in adj[u] ?? [] where unvisited.contains(v) {
                guard let pv = nodes[v] else { continue }
                let alt = du + dist(pu, pv)
                if alt < (distMap[v] ?? .infinity) {
                    distMap[v] = alt
                    prev[v] = u
                }
            }
        }

        var pathIDs: [String] = []
        var cur: String? = "__end"
        while let c = cur {
            pathIDs.append(c)
            cur = prev[c]
        }
        pathIDs.reverse()
        let pts = pathIDs.compactMap { nodes[$0] }
        return pts.count >= 2 ? pts : [startPt, endPt]
    }

    /// Adds a subtle windward/leeward tacking arc if points are nearly collinear so ships never sail ruler-straight.
    private static func injectGentleCurveIfShort(_ pts: [SeaWaypoint]) -> [SeaWaypoint] {
        guard pts.count >= 2 else { return pts }
        if pts.count == 2 || (pts.count == 3 && dist(pts[0], pts[2]) < 0.25) {
            let a = pts.first!, b = pts.last!
            let dx = b.x - a.x, dy = b.y - a.y
            let len = max(0.01, hypot(dx, dy))
            let offset = min(0.045, len * 0.14)
            let mid = SeaWaypoint(
                x: max(0.04, min(0.96, (a.x + b.x) * 0.5 - (dy / len) * offset)),
                y: max(0.06, min(0.94, (a.y + b.y) * 0.5 + (dx / len) * offset))
            )
            return [a, mid, b]
        }
        return pts
    }

    private static func sampleCatmullRom(points: [SeaWaypoint], segmentsPerSpan: Int) -> [SeaWaypoint] {
        guard points.count >= 3 else { return points }
        var result: [SeaWaypoint] = []
        for i in 0..<(points.count - 1) {
            let p0 = points[max(0, i - 1)]
            let p1 = points[i]
            let p2 = points[i + 1]
            let p3 = points[min(points.count - 1, i + 2)]
            for s in 0..<segmentsPerSpan {
                let t = Double(s) / Double(segmentsPerSpan)
                let t2 = t * t
                let t3 = t2 * t
                let x = 0.5 * ((2 * p1.x) + (-p0.x + p2.x) * t + (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * t2 + (-p0.x + 3 * p1.x - 3 * p2.x + p3.x) * t3)
                let y = 0.5 * ((2 * p1.y) + (-p0.y + p2.y) * t + (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * t2 + (-p0.y + 3 * p1.y - 3 * p2.y + p3.y) * t3)
                result.append(SeaWaypoint(x: max(0.02, min(0.98, x)), y: max(0.04, min(0.96, y))))
            }
        }
        result.append(points.last!)
        return result
    }

    private static func dist(_ a: SeaWaypoint, _ b: SeaWaypoint) -> Double {
        hypot(a.x - b.x, a.y - b.y)
    }
}

import AppKit
import SpriteKit
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
enum WorldMapMarkers {
    static func buildPortNode(
        definition: PortDefinition,
        portState: PortState,
        isCurrent: Bool,
        isQuestTarget: Bool,
        position: CGPoint
    ) -> SKNode {
        let container = SKNode()
        container.name = "port_\(definition.id)"
        container.position = position
        container.zPosition = isCurrent ? 30 : 20

        let dotRadius: CGFloat = isCurrent ? 7.5 : 5.5
        if isCurrent {
            let outerRing = SKShapeNode(circleOfRadius: dotRadius + 3.5)
            outerRing.fillColor = NSColor(red: 1.0, green: 0.86, blue: 0.36, alpha: 0.22)
            outerRing.strokeColor = NSColor(red: 1.0, green: 0.86, blue: 0.34, alpha: 0.96)
            outerRing.lineWidth = 2.2
            outerRing.zPosition = 1
            let up = SKAction.group([.scale(to: 1.32, duration: 0.9), .fadeAlpha(to: 0.45, duration: 0.9)])
            let down = SKAction.group([.scale(to: 1.0, duration: 0.9), .fadeAlpha(to: 1.0, duration: 0.9)])
            up.timingMode = .easeInEaseOut
            down.timingMode = .easeInEaseOut
            outerRing.run(.repeatForever(.sequence([up, down])))
            container.addChild(outerRing)
        }

        let (dotFill, glintFill) = portDotPalette(isPirate: portState.isPirateHeld, isCurrent: isCurrent, isQuestTarget: isQuestTarget)
        let dot = SKShapeNode(circleOfRadius: dotRadius)
        dot.fillColor = dotFill
        dot.strokeColor = NSColor(red: 0.10, green: 0.06, blue: 0.03, alpha: 0.96)
        dot.lineWidth = 1.9
        dot.zPosition = 2
        let glint = SKShapeNode(circleOfRadius: dotRadius * 0.34)
        glint.fillColor = glintFill
        glint.strokeColor = .clear
        glint.position = CGPoint(x: -dotRadius * 0.22, y: dotRadius * 0.22)
        dot.addChild(glint)
        container.addChild(dot)

        let hasTopBadge = portState.isPirateHeld || isQuestTarget || portState.activeEvent != .none
        if portState.isPirateHeld {
            container.addChild(makeRingBadge(
                radius: 13, yOffset: 12,
                fill: NSColor(red: 0.58, green: 0.08, blue: 0.08, alpha: 0.62),
                stroke: isQuestTarget ? NSColor(red: 1.0, green: 0.84, blue: 0.30, alpha: 0.98) : NSColor(red: 1.0, green: 0.34, blue: 0.28, alpha: 0.98),
                lineWidth: 2.6, text: isQuestTarget ? "!" : "☠", fontSize: isQuestTarget ? 20 : 16, textColor: .white
            ))
        } else if isQuestTarget || portState.activeEvent != .none {
            container.addChild(makeRingBadge(
                radius: 11, yOffset: 11,
                fill: NSColor(red: 0.46, green: 0.30, blue: 0.06, alpha: 0.44),
                stroke: NSColor(red: 0.98, green: 0.82, blue: 0.30, alpha: 0.98),
                lineWidth: 2.2, text: isQuestTarget ? "!" : "✦",
                fontSize: isQuestTarget ? 17 : 14,
                textColor: isQuestTarget ? .white : NSColor(red: 1.0, green: 0.93, blue: 0.56, alpha: 1)
            ))
        }

        let labelNode = makePortLabelPill(name: definition.name.uppercased(), isCurrent: isCurrent)
        labelNode.position = labelOffset(for: definition.id, dotRadius: dotRadius, hasTopBadge: hasTopBadge)
        labelNode.zPosition = 3
        container.addChild(labelNode)
        return container
    }

    static func makeCurvedDottedRoute(points: [CGPoint]) -> SKNode {
        let holder = SKNode()
        holder.zPosition = 12
        guard points.count >= 2 else { return holder }

        let dotSpacing: CGFloat = 15
        var carry: CGFloat = dotSpacing * 0.5
        for i in 1..<points.count {
            let a = points[i - 1], b = points[i]
            let segLen = hypot(b.x - a.x, b.y - a.y)
            guard segLen > 0.5 else { continue }
            var d = carry
            while d < segLen {
                let t = d / segLen
                let dot = SKShapeNode(circleOfRadius: 2.4)
                dot.fillColor = NSColor(red: 0.99, green: 0.86, blue: 0.48, alpha: 0.90)
                dot.strokeColor = NSColor(red: 0.16, green: 0.08, blue: 0.03, alpha: 0.72)
                dot.lineWidth = 0.85
                dot.position = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                holder.addChild(dot)
                d += dotSpacing
            }
            carry = d - segLen
        }
        return holder
    }

    /// Dramatic red alert marker + intercepting pirate vessel displayed on the Sea Chart before entering combat.
    static func makeAmbushSignalNode(at point: CGPoint, isFort: Bool) -> SKNode {
        let root = SKNode()
        root.position = point
        root.zPosition = 55

        for idx in 0..<2 {
            let ring = SKShapeNode(circleOfRadius: 18)
            ring.fillColor = NSColor(red: 0.85, green: 0.12, blue: 0.10, alpha: 0.22)
            ring.strokeColor = NSColor(red: 1.0, green: 0.28, blue: 0.22, alpha: 0.95)
            ring.lineWidth = 2.6
            let delay = SKAction.wait(forDuration: Double(idx) * 0.45)
            let expand = SKAction.group([SKAction.scale(to: 2.9, duration: 0.95), SKAction.fadeOut(withDuration: 0.95)])
            let reset = SKAction.group([SKAction.scale(to: 0.8, duration: 0.01), SKAction.fadeAlpha(to: 0.95, duration: 0.01)])
            ring.run(.sequence([delay, .repeatForever(.sequence([expand, reset]))]))
            root.addChild(ring)
        }

        if let tex = ArtCatalog.texture(named: isFort ? "fort_bastion" : "ship_pirate") {
            let raider = SKSpriteNode(texture: tex)
            let s = 44.0 / max(1, max(tex.size().width, tex.size().height))
            raider.size = CGSize(width: tex.size().width * s, height: tex.size().height * s)
            raider.position = CGPoint(x: 42, y: 12)
            raider.alpha = 0
            raider.run(.group([.fadeIn(withDuration: 0.28), .moveBy(x: -16, y: -4, duration: 0.45)]))
            root.addChild(raider)
        }

        let tag = SKLabelNode(fontNamed: "Georgia-Bold")
        tag.text = isFort ? "☠ FORT GARRISON!" : "☠ PIRATES SPOTTED!"
        tag.fontSize = 12
        tag.fontColor = NSColor(red: 1.0, green: 0.92, blue: 0.72, alpha: 1)
        tag.verticalAlignmentMode = .center
        let pill = SKShapeNode(rectOf: CGSize(width: tag.frame.width + 20, height: 22), cornerRadius: 6)
        pill.fillColor = NSColor(red: 0.56, green: 0.08, blue: 0.06, alpha: 0.94)
        pill.strokeColor = NSColor(red: 0.98, green: 0.82, blue: 0.36, alpha: 1)
        pill.lineWidth = 1.6
        pill.position = CGPoint(x: 0, y: 36)
        pill.addChild(tag)
        root.addChild(pill)
        return root
    }

    private static func portDotPalette(isPirate: Bool, isCurrent: Bool, isQuestTarget: Bool) -> (NSColor, NSColor) {
        if isPirate { return (NSColor(red: 0.86, green: 0.14, blue: 0.12, alpha: 1), NSColor(red: 1.0, green: 0.56, blue: 0.50, alpha: 0.65)) }
        if isCurrent || isQuestTarget { return (NSColor(red: 0.98, green: 0.78, blue: 0.20, alpha: 1), NSColor(red: 1.0, green: 0.96, blue: 0.78, alpha: 0.78)) }
        return (NSColor(red: 0.14, green: 0.76, blue: 0.45, alpha: 1), NSColor(red: 0.72, green: 1.0, blue: 0.84, alpha: 0.70))
    }

    private static func makeRingBadge(
        radius: CGFloat,
        yOffset: CGFloat,
        fill: NSColor,
        stroke: NSColor,
        lineWidth: CGFloat,
        text: String,
        fontSize: CGFloat,
        textColor: NSColor
    ) -> SKNode {
        let badge = SKNode()
        badge.position = CGPoint(x: 0, y: yOffset)
        badge.zPosition = 4

        let backing = SKShapeNode(circleOfRadius: radius + 0.8)
        backing.fillColor = .clear
        backing.strokeColor = NSColor(red: 0.06, green: 0.08, blue: 0.05, alpha: 0.72)
        backing.lineWidth = 1.4
        badge.addChild(backing)

        let ring = SKShapeNode(circleOfRadius: radius)
        ring.fillColor = fill
        ring.strokeColor = stroke
        ring.lineWidth = lineWidth
        badge.addChild(ring)

        badge.addChild(centeredLabel(text: text, fontSize: fontSize, color: NSColor(red: 0.08, green: 0.04, blue: 0.04, alpha: 0.94), offset: CGPoint(x: 1.3, y: -1.4)))
        badge.addChild(centeredLabel(text: text, fontSize: fontSize, color: textColor, offset: CGPoint(x: 0, y: -0.2)))

        let up = SKAction.scale(to: 1.08, duration: 1.05)
        let down = SKAction.scale(to: 0.96, duration: 1.05)
        up.timingMode = .easeInEaseOut
        down.timingMode = .easeInEaseOut
        badge.run(.repeatForever(.sequence([up, down])))
        return badge
    }

    private static func labelOffset(for portID: String, dotRadius: CGFloat, hasTopBadge: Bool) -> CGPoint {
        switch portID {
        case "st_thomas": return CGPoint(x: 4, y: hasTopBadge ? 31 : dotRadius + 12)
        case "porto_rico": return CGPoint(x: -6, y: -dotRadius - 12)
        case "nevis": return CGPoint(x: hasTopBadge ? 42 : 36, y: 12)
        case "antigua": return CGPoint(x: 40, y: -4)
        case "guadeloupe": return CGPoint(x: -48, y: 0)
        case "martinique": return CGPoint(x: -46, y: -4)
        case "barbados": return CGPoint(x: 0, y: -dotRadius - 12)
        default: return CGPoint(x: 0, y: -dotRadius - 12)
        }
    }

    private static func makePortLabelPill(name: String, isCurrent: Bool) -> SKNode {
        let holder = SKNode()
        let fontSize: CGFloat = isCurrent ? 11.5 : 10.2
        let outlineColor = NSColor(red: 0.22, green: 0.08, blue: 0.24, alpha: 0.96)
        for (dx, dy) in [(-1.4, -1.4), (1.4, -1.4), (-1.4, 1.4), (1.4, 1.4)] as [(CGFloat, CGFloat)] {
            holder.addChild(centeredLabel(text: name, fontSize: fontSize, color: outlineColor, offset: CGPoint(x: dx, y: dy)))
        }
        let fgColor = isCurrent
            ? NSColor(red: 1.0, green: 0.90, blue: 0.50, alpha: 1)
            : NSColor(red: 0.98, green: 0.95, blue: 0.86, alpha: 1)
        let fg = centeredLabel(text: name, fontSize: fontSize, color: fgColor, offset: .zero)
        fg.zPosition = 1
        holder.addChild(fg)
        return holder
    }

    private static func centeredLabel(text: String, fontSize: CGFloat, color: NSColor, offset: CGPoint) -> SKLabelNode {
        let lbl = SKLabelNode(fontNamed: "Georgia-Bold")
        lbl.text = text
        lbl.fontSize = fontSize
        lbl.fontColor = color
        lbl.verticalAlignmentMode = .center
        lbl.horizontalAlignmentMode = .center
        lbl.position = offset
        return lbl
    }

    static func polylineLength(_ pts: [CGPoint]) -> CGFloat {
        guard pts.count >= 2 else { return 0 }
        var total: CGFloat = 0
        for i in 1..<pts.count { total += hypot(pts[i].x - pts[i - 1].x, pts[i].y - pts[i - 1].y) }
        return total
    }

    static func prefixPolyline(_ pts: [CGPoint], fraction: Double) -> [CGPoint] {
        let targetDist = polylineLength(pts) * CGFloat(max(0.15, min(0.95, fraction)))
        var out = [pts[0]]; var acc: CGFloat = 0
        for i in 1..<pts.count {
            let seg = hypot(pts[i].x - pts[i - 1].x, pts[i].y - pts[i - 1].y)
            if acc + seg >= targetDist {
                let rem = seg > 0.01 ? (targetDist - acc) / seg : 0
                out.append(CGPoint(x: pts[i - 1].x + (pts[i].x - pts[i - 1].x) * rem, y: pts[i - 1].y + (pts[i].y - pts[i - 1].y) * rem))
                break
            }
            out.append(pts[i]); acc += seg
        }
        return out
    }
}

import AppKit
import SpriteKit
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
public final class WorldMapScene: SKScene {
    public var onSelectPort: ((String) -> Void)?
    public var onSailingComplete: ((String) -> Void)?
    public var onAmbushSignalReached: (() -> Void)?

    private let mapSprite = SKSpriteNode()
    private let markersLayer = SKNode()
    private let routeLayer = SKNode()
    private let alertLayer = SKNode()
    private let shipToken = SKSpriteNode()
    private let atmosphereLayer = SKNode()

    private var currentState: GameState?
    private var mapRect: CGRect = .zero
    private var hoveredPortID: String?
    private var isAnimatingVoyage = false
    private var lastShipX: CGFloat = 0
    private var pendingVoyage: (plan: SailingVoyagePlan, fastSpeed: Bool)?

    public override func didMove(to view: SKView) {
        backgroundColor = NSColor(red: 0.06, green: 0.09, blue: 0.12, alpha: 1)
        scaleMode = .resizeFill
        if mapSprite.parent == nil {
            if let tex = ArtCatalog.texture(named: "caribbean_map") { mapSprite.texture = tex }
            mapSprite.zPosition = 0
            addChild(mapSprite)
            addChild(atmosphereLayer)
            addChild(routeLayer)
            addChild(markersLayer)
            addChild(alertLayer)
            shipToken.zPosition = 40
            addChild(shipToken)
            seedOceanSparkles()
        }
        layoutMap()
        rebuildMarkers()
        if let pending = pendingVoyage, mapRect.width > 10 {
            pendingVoyage = nil
            animateVoyage(plan: pending.plan, fastSpeed: pending.fastSpeed)
        }
    }

    public override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        layoutMap()
        if !isAnimatingVoyage { rebuildMarkers() }
    }

    public func sync(with state: GameState) {
        currentState = state
        let maxHP = state.ship.maxHull(with: state.ownedItems)
        let dmgStage = EnemyVessel.damageStage(current: state.ship.currentHull, maxHull: maxHP)
        if let tex = ShipDamageRenderer.texture(for: state.ship.shipClass.artKey, damageStage: dmgStage) {
            shipToken.texture = tex
            let raw = tex.size()
            let scale = 52.0 / max(1, max(raw.width, raw.height))
            shipToken.size = CGSize(width: raw.width * scale, height: raw.height * scale)
        }
        if !isAnimatingVoyage {
            alertLayer.removeAllChildren()
            rebuildMarkers()
        }
    }

    public func clearAmbushVisuals() {
        pendingVoyage = nil
        alertLayer.removeAllChildren()
        routeLayer.removeAllChildren()
        isAnimatingVoyage = false
    }

    public func animateVoyage(plan: SailingVoyagePlan, fastSpeed: Bool) {
        guard !isAnimatingVoyage else { return }
        guard mapSprite.parent != nil, mapRect.width > 10 else {
            pendingVoyage = (plan, fastSpeed)
            return
        }
        isAnimatingVoyage = true
        alertLayer.removeAllChildren()
        routeLayer.removeAllChildren()

        let fullPoints = plan.route.map { screenPoint(for: $0) }
        guard fullPoints.count >= 2 else {
            isAnimatingVoyage = false
            onSailingComplete?(plan.destinationPortID)
            return
        }

        routeLayer.addChild(WorldMapMarkers.makeCurvedDottedRoute(points: fullPoints))

        let travelPoints = plan.ambushFraction.map { WorldMapMarkers.prefixPolyline(fullPoints, fraction: $0) } ?? fullPoints
        let path = CGMutablePath()
        path.move(to: travelPoints[0])
        for pt in travelPoints.dropFirst() { path.addLine(to: pt) }

        let pixelLength = WorldMapMarkers.polylineLength(travelPoints)
        // Slower, deliberate Age-of-Sail voyage pacing (Space toggles 1x / 2x)
        let pixelsPerSec: Double = fastSpeed ? 195.0 : 96.0
        let duration = max(1.6, min(7.2, Double(pixelLength) / pixelsPerSec))

        shipToken.position = travelPoints[0]
        lastShipX = travelPoints[0].x
        if travelPoints.count >= 2 {
            shipToken.xScale = travelPoints[1].x >= travelPoints[0].x ? 1.0 : -1.0
        }

        let follow = SKAction.follow(path, asOffset: false, orientToPath: false, duration: duration)
        follow.timingMode = .easeInEaseOut

        let headingAndWake = SKAction.repeat(
            SKAction.sequence([
                SKAction.run { [weak self] in self?.updateHeadingAndSpawnWake() },
                SKAction.wait(forDuration: 0.14)
            ]),
            count: max(6, Int(duration / 0.14))
        )

        let bob = SKAction.repeat(
            SKAction.sequence([
                SKAction.rotate(toAngle: 0.06, duration: 0.24),
                SKAction.rotate(toAngle: -0.06, duration: 0.24)
            ]),
            count: max(3, Int(duration / 0.48))
        )

        shipToken.run(.sequence([
            .group([follow, bob, headingAndWake]),
            .rotate(toAngle: 0, duration: 0.12),
            .run { [weak self] in
                guard let self else { return }
                if plan.ambushFraction != nil {
                    let signal = WorldMapMarkers.makeAmbushSignalNode(at: self.shipToken.position, isFort: plan.isFortAssault)
                    self.alertLayer.addChild(signal)
                    self.onAmbushSignalReached?()
                } else {
                    self.isAnimatingVoyage = false
                    self.routeLayer.removeAllChildren()
                    self.onSailingComplete?(plan.destinationPortID)
                }
            }
        ]), withKey: "voyage")
    }

    public override func mouseDown(with event: NSEvent) {
        guard !isAnimatingVoyage, let state = currentState else { return }
        let location = event.location(in: self)
        if let portID = closestPortID(to: location, in: state, maxDistance: 28),
           portID != state.currentPortID {
            onSelectPort?(portID)
        }
    }

    public override func mouseMoved(with event: NSEvent) {
        guard !isAnimatingVoyage, let state = currentState else { return }
        let location = event.location(in: self)
        let hit = closestPortID(to: location, in: state, maxDistance: 28)
        guard hit != hoveredPortID else { return }
        hoveredPortID = hit
        routeLayer.removeAllChildren()
        if let target = hit, target != state.currentPortID {
            let waypoints = SeaRoutePlanner.curvedRoute(from: state.currentPortID, to: target)
            routeLayer.addChild(WorldMapMarkers.makeCurvedDottedRoute(points: waypoints.map { screenPoint(for: $0) }))
        }
    }

    private func updateHeadingAndSpawnWake() {
        let dx = shipToken.position.x - lastShipX
        if abs(dx) > 1.2 { shipToken.xScale = dx >= 0 ? 1.0 : -1.0 }
        lastShipX = shipToken.position.x

        let ripple = SKShapeNode(circleOfRadius: 3.5)
        ripple.position = CGPoint(x: shipToken.position.x, y: shipToken.position.y - 10)
        ripple.fillColor = .clear
        ripple.strokeColor = NSColor.white.withAlphaComponent(0.55)
        ripple.lineWidth = 1.3
        ripple.zPosition = 15
        atmosphereLayer.addChild(ripple)
        ripple.run(.sequence([
            .group([.scale(to: 3.0, duration: 0.72), .fadeOut(withDuration: 0.72)]),
            .removeFromParent()
        ]))
    }

    private func layoutMap() {
        guard size.width > 10, size.height > 10 else { return }
        let aspect: CGFloat = 16.0 / 9.0
        let fitW = min(size.width, size.height * aspect)
        let fitH = fitW / aspect
        mapRect = CGRect(x: (size.width - fitW) / 2, y: (size.height - fitH) / 2, width: fitW, height: fitH)
        mapSprite.size = mapRect.size
        mapSprite.position = CGPoint(x: mapRect.midX, y: mapRect.midY)
    }

    private func rebuildMarkers() {
        markersLayer.removeAllChildren()
        guard let state = currentState, mapRect.width > 10 else { return }
        let questTargets = Set(state.activeQuests.compactMap(\.targetPortID))
        for portID in state.activePortIDs {
            guard let portState = state.ports[portID] else { continue }
            let def = PortCatalog.definition(for: portID)
            let node = WorldMapMarkers.buildPortNode(
                definition: def, portState: portState,
                isCurrent: portID == state.currentPortID,
                isQuestTarget: questTargets.contains(portID),
                position: screenPoint(for: portID)
            )
            markersLayer.addChild(node)
        }
        let origin = screenPoint(for: state.currentPortID)
        shipToken.position = CGPoint(x: origin.x + 18, y: origin.y + 16)
    }

    private func screenPoint(for portID: String) -> CGPoint {
        let def = PortCatalog.definition(for: portID)
        return screenPoint(for: SeaWaypoint(x: def.normalizedX, y: def.normalizedY))
    }

    private func screenPoint(for wp: SeaWaypoint) -> CGPoint {
        CGPoint(x: mapRect.minX + CGFloat(wp.x) * mapRect.width, y: mapRect.minY + CGFloat(wp.y) * mapRect.height)
    }

    private func closestPortID(to point: CGPoint, in state: GameState, maxDistance: CGFloat) -> String? {
        var bestID: String?; var bestDist = maxDistance
        for pid in state.activePortIDs {
            let d = hypot(screenPoint(for: pid).x - point.x, screenPoint(for: pid).y - point.y)
            if d < bestDist { bestDist = d; bestID = pid }
        }
        return bestID
    }

    private func seedOceanSparkles() {
        atmosphereLayer.removeAllChildren()
        for i in 0..<18 {
            let glint = SKShapeNode(circleOfRadius: 1.8)
            glint.fillColor = NSColor(red: 1.0, green: 0.94, blue: 0.72, alpha: 0.55)
            glint.strokeColor = .clear; glint.zPosition = 5
            let rx = CGFloat((i * 73) % 90 + 5) / 100.0; let ry = CGFloat((i * 41) % 80 + 10) / 100.0
            glint.position = CGPoint(x: rx * max(800, size.width), y: ry * max(500, size.height))
            glint.run(.repeatForever(.sequence([.wait(forDuration: Double(i % 5) * 0.4), .fadeAlpha(to: 0.1, duration: 1.2), .fadeAlpha(to: 0.65, duration: 1.2)])))
            atmosphereLayer.addChild(glint)
        }
    }
}

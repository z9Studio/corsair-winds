import AppKit
import SpriteKit
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
enum CombatEffects {
    static func quadArcTravel(from start: CGPoint, to end: CGPoint, arcHeight: CGFloat, duration: TimeInterval) -> SKAction {
        let path = CGMutablePath()
        path.move(to: start)
        path.addQuadCurve(to: end, control: CGPoint(x: (start.x + end.x) * 0.5, y: max(start.y, end.y) + arcHeight))
        let travel = SKAction.follow(path, asOffset: false, orientToPath: false, duration: duration)
        travel.timingMode = .easeIn
        return travel
    }

    static func shape(_ node: SKShapeNode, fill: NSColor, stroke: NSColor = .clear, lineWidth: CGFloat = 0) -> SKShapeNode {
        node.fillColor = fill; node.strokeColor = stroke; node.lineWidth = lineWidth
        return node
    }

    static func spawnExpandingRing(
        in scene: SKScene, at point: CGPoint, radius: CGFloat,
        fill: NSColor, stroke: NSColor, lineWidth: CGFloat, z: CGFloat, scale: CGFloat, duration: TimeInterval
    ) {
        let ring = shape(SKShapeNode(circleOfRadius: radius), fill: fill, stroke: stroke, lineWidth: lineWidth)
        ring.position = point; ring.zPosition = z
        scene.addChild(ring)
        ring.run(.sequence([.group([.scale(to: scale, duration: duration), .fadeOut(withDuration: duration)]), .removeFromParent()]))
    }

    static func spawnDebris(
        in parent: SKNode, node: SKNode, at point: CGPoint, z: CGFloat,
        dx: CGFloat, dy: CGFloat, duration: TimeInterval, scale: CGFloat = 1.0, spin: CGFloat = 0
    ) {
        node.position = point; node.zPosition = z
        parent.addChild(node)
        let motion = SKAction.group([.moveBy(x: dx, y: dy, duration: duration), .scale(to: scale, duration: duration), .rotate(byAngle: spin, duration: duration), .fadeOut(withDuration: duration)])
        node.run(.sequence([motion, .removeFromParent()]))
    }

    static func launchCannonball(
        in scene: SKScene, from start: CGPoint, to end: CGPoint,
        color: NSColor, radius: CGFloat = 5.0, arcHeight: CGFloat = 65,
        onImpact: @escaping @MainActor () -> Void
    ) {
        spawnMuzzleFlash(in: scene, at: start)
        let ball = SKShapeNode(circleOfRadius: radius)
        ball.fillColor = color; ball.strokeColor = NSColor.orange.withAlphaComponent(0.9); ball.lineWidth = 1.6
        ball.position = start; ball.zPosition = 60
        scene.addChild(ball)
        ball.run(.sequence([
            quadArcTravel(from: start, to: end, arcHeight: arcHeight, duration: 0.40),
            .run { Task { @MainActor in onImpact() } },
            .removeFromParent()
        ]))
    }

    static func spawnMuzzleFlash(in scene: SKScene, at point: CGPoint) {
        spawnExpandingRing(in: scene, at: point, radius: 10, fill: NSColor(red: 1.0, green: 0.82, blue: 0.30, alpha: 0.95), stroke: .clear, lineWidth: 0, z: 58, scale: 2.0, duration: 0.13)
        for _ in 0..<3 {
            let puff = SKShapeNode(circleOfRadius: CGFloat.random(in: 5...10))
            puff.fillColor = NSColor(white: 0.86, alpha: 0.52); puff.strokeColor = .clear; puff.position = point; puff.zPosition = 55
            scene.addChild(puff)
            let drift = CGVector(dx: CGFloat.random(in: -20...20), dy: CGFloat.random(in: 12...34))
            puff.run(.sequence([.group([.move(by: drift, duration: 0.5), .scale(to: 2.1, duration: 0.5), .fadeOut(withDuration: 0.5)]), .removeFromParent()]))
        }
    }

    static func spawnExplosion(in scene: SKScene, at point: CGPoint, scale: CGFloat = 1.0, damageText: String? = nil) {
        spawnExpandingRing(in: scene, at: point, radius: 13 * scale, fill: NSColor(red: 1.0, green: 0.48, blue: 0.12, alpha: 0.88), stroke: NSColor(red: 1.0, green: 0.88, blue: 0.35, alpha: 1.0), lineWidth: 2.8, z: 70, scale: 2.5 * scale, duration: 0.30)
        for _ in 0..<Int(6 * scale) {
            let spark = SKShapeNode(circleOfRadius: CGFloat.random(in: 2.2...4.5) * scale)
            spark.fillColor = Bool.random() ? .orange : .yellow; spark.strokeColor = .clear; spark.position = point; spark.zPosition = 72
            scene.addChild(spark)
            spark.run(.sequence([.group([.moveBy(x: CGFloat.random(in: -50...50) * scale, y: CGFloat.random(in: -18...60) * scale, duration: 0.38), .fadeOut(withDuration: 0.38)]), .removeFromParent()]))
        }
        if let damageText {
            spawnFloatingText(in: scene, text: damageText, at: CGPoint(x: point.x, y: point.y + 22), color: NSColor(red: 1.0, green: 0.88, blue: 0.38, alpha: 1))
        }
    }

    static func spawnWaterSplash(in scene: SKScene, at point: CGPoint) {
        for _ in 0..<5 {
            let drop = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...5.5))
            drop.fillColor = NSColor(red: 0.82, green: 0.96, blue: 1.0, alpha: 0.88); drop.strokeColor = .clear; drop.position = point; drop.zPosition = 65
            scene.addChild(drop)
            drop.run(.sequence([.group([.moveBy(x: CGFloat.random(in: -24...24), y: CGFloat.random(in: 16...44), duration: 0.34), .fadeOut(withDuration: 0.34)]), .removeFromParent()]))
        }
        spawnFloatingText(in: scene, text: "MISS", at: CGPoint(x: point.x, y: point.y + 16), color: NSColor(white: 0.88, alpha: 0.9))
    }

    static func spawnSinkVortexAndFlotsam(in scene: SKScene, at waterline: CGPoint) {
        for (w, h, col) in [(CGFloat(110), CGFloat(26), NSColor(red: 0.36, green: 0.88, blue: 0.88, alpha: 0.65)), (74, 17, NSColor(white: 0.98, alpha: 0.85))] {
            let foam = shape(SKShapeNode(ellipseOf: CGSize(width: w, height: h)), fill: col.withAlphaComponent(0.28), stroke: col, lineWidth: 2.6)
            foam.position = waterline; foam.zPosition = 52; scene.addChild(foam)
            foam.run(.sequence([.group([.scaleX(to: 1.45, y: 1.25, duration: 1.15), .fadeOut(withDuration: 1.15)]), .removeFromParent()]))
        }
        for xOff: CGFloat in [-28, -10, 10, 28] {
            let plume = shape(SKShapeNode(ellipseOf: CGSize(width: 10, height: 30)), fill: NSColor(red: 0.88, green: 0.99, blue: 1.0, alpha: 0.88))
            spawnDebris(in: scene, node: plume, at: CGPoint(x: waterline.x + xOff, y: waterline.y), z: 54, dx: xOff * 0.3, dy: 34, duration: 0.55, scale: 1.25)
        }
        for (i, xOff) in [CGFloat(-26), -8, 11, 27].enumerated() {
            let rect = i % 2 == 0 ? CGSize(width: 14, height: 3.5) : CGSize(width: 8.5, height: 6.5)
            let flotsam = shape(
                SKShapeNode(rectOf: rect, cornerRadius: i % 2 == 0 ? 1 : 2.5),
                fill: NSColor(red: 0.42, green: 0.25, blue: 0.11, alpha: 0.95),
                stroke: NSColor(red: 0.20, green: 0.11, blue: 0.05, alpha: 0.9), lineWidth: 1.0
            )
            flotsam.position = CGPoint(x: waterline.x + xOff, y: waterline.y - CGFloat(i % 2) * 4); flotsam.zPosition = 53; scene.addChild(flotsam)
            let bob = SKAction.repeat(.sequence([.moveBy(x: 1.5, y: 3, duration: 0.28), .moveBy(x: -1.5, y: -3, duration: 0.28)]), count: 2)
            flotsam.run(.sequence([bob, .fadeOut(withDuration: 0.25), .removeFromParent()]))
        }
    }

    static func spawnFloatingText(in scene: SKScene, text: String, at point: CGPoint, color: NSColor) {
        let label = SKLabelNode(fontNamed: "Georgia-Bold")
        label.text = text; label.fontSize = 16; label.fontColor = color; label.position = point; label.zPosition = 85
        scene.addChild(label)
        label.run(.sequence([.group([.moveBy(x: 0, y: 32, duration: 0.72), .fadeOut(withDuration: 0.72)]), .removeFromParent()]))
    }

    static func updateDamageEffects(on anchor: SKNode, stage: Int) {
        anchor.childNode(withName: "damageFX")?.removeFromParent()
        guard stage >= 1 else { return }
        let fx = SKNode(); fx.name = "damageFX"; fx.zPosition = 12; anchor.addChild(fx)
        let interval = stage == 1 ? 0.55 : (stage == 2 ? 0.28 : 0.16)
        let emit = SKAction.run { [weak fx] in
            guard let fx else { return }
            let puff = SKShapeNode(circleOfRadius: CGFloat.random(in: 6...(stage == 3 ? 14 : 10)))
            puff.fillColor = NSColor(white: stage == 1 ? 0.65 : (stage == 2 ? 0.32 : 0.16), alpha: stage == 1 ? 0.38 : 0.58)
            puff.strokeColor = .clear; puff.position = CGPoint(x: CGFloat.random(in: -44...44), y: CGFloat.random(in: -22...8))
            fx.addChild(puff)
            puff.run(.sequence([.group([.moveBy(x: CGFloat.random(in: -14...18), y: CGFloat.random(in: 48...88), duration: 1.15), .scale(to: 2.3, duration: 1.15), .fadeOut(withDuration: 1.15)]), .removeFromParent()]))
            if stage >= 2 {
                let flame = SKShapeNode(circleOfRadius: CGFloat.random(in: 3.5...(stage == 3 ? 8.5 : 5.5)))
                flame.fillColor = Bool.random() ? NSColor(red: 1.0, green: 0.52, blue: 0.10, alpha: 0.88) : NSColor(red: 1.0, green: 0.84, blue: 0.20, alpha: 0.85)
                flame.strokeColor = .clear; flame.position = CGPoint(x: CGFloat.random(in: -38...38), y: CGFloat.random(in: -28...(-6)))
                fx.addChild(flame)
                flame.run(.sequence([.group([.moveBy(x: CGFloat.random(in: -6...6), y: CGFloat.random(in: 14...30), duration: 0.36), .scale(to: 0.35, duration: 0.36), .fadeOut(withDuration: 0.36)]), .removeFromParent()]))
            }
        }
        fx.run(.repeatForever(.sequence([emit, .wait(forDuration: interval)])))
    }

    static func shakeCamera(_ node: SKNode, intensity: CGFloat = 8) {
        node.removeAction(forKey: "cameraShake"); node.position = .zero
        node.run(.sequence([.moveTo(x: -intensity, duration: 0.04), .moveTo(x: intensity, duration: 0.04), .moveTo(x: -intensity * 0.5, duration: 0.04), .move(to: .zero, duration: 0.04)]), withKey: "cameraShake")
    }

    static func makeHealthBar(name: String, isFort: Bool) -> SKShapeNode {
        let track = SKShapeNode(rectOf: CGSize(width: 96, height: 10), cornerRadius: 4)
        track.fillColor = NSColor(red: 0.12, green: 0.06, blue: 0.04, alpha: 0.85)
        track.strokeColor = NSColor(red: 0.88, green: 0.68, blue: 0.30, alpha: 0.9); track.lineWidth = 1.2
        let fill = SKShapeNode(rect: CGRect(x: 0, y: -3.5, width: 92, height: 7), cornerRadius: 3)
        fill.name = "fill"; fill.position = CGPoint(x: -46, y: 0)
        fill.fillColor = isFort ? .systemOrange : NSColor(red: 0.88, green: 0.26, blue: 0.22, alpha: 1); fill.strokeColor = .clear
        track.addChild(fill)
        let label = SKLabelNode(fontNamed: "Georgia-Bold")
        label.text = name; label.fontSize = 11; label.fontColor = NSColor(red: 0.98, green: 0.93, blue: 0.82, alpha: 1); label.position = CGPoint(x: 0, y: 10)
        track.addChild(label)
        return track
    }

    static func updateHealthBar(_ track: SKShapeNode, ratio: CGFloat) {
        if let fill = track.childNode(withName: "fill") { fill.xScale = max(0.01, min(1.0, ratio)) }
    }

    static func addCrosshairTicks(to ring: SKShapeNode, radius r: CGFloat) {
        for angle in stride(from: 0.0, to: Double.pi * 2, by: Double.pi / 2) {
            let p = CGMutablePath()
            p.move(to: CGPoint(x: cos(angle) * (r - 10), y: sin(angle) * (r - 10)))
            p.addLine(to: CGPoint(x: cos(angle) * (r + 10), y: sin(angle) * (r + 10)))
            let tick = SKShapeNode(path: p)
            tick.strokeColor = NSColor(red: 1.0, green: 0.86, blue: 0.34, alpha: 1); tick.lineWidth = 2.6
            ring.addChild(tick)
        }
    }

    static func enemyFormationSlot(index: Int, total: Int, isFort: Bool) -> (x: CGFloat, y: CGFloat, scale: CGFloat) {
        if total == 1 { return isFort ? (0.64, 0.49, 0.86) : (0.31, 0.48, 0.74) }
        if total == 2 { return index == 0 ? (0.30, 0.48, 0.74) : (0.63, 0.47, 0.78) }
        let slots: [(CGFloat, CGFloat, CGFloat)] = [(0.28, 0.48, 0.74), (0.63, 0.47, 0.78), (0.46, 0.52, 0.66), (0.74, 0.50, 0.68)]
        return slots[index % slots.count]
    }

    static func aspectFittedSize(for texture: SKTexture, maxDimension: CGFloat) -> CGSize {
        let s = texture.size()
        guard s.width > 0, s.height > 0 else { return CGSize(width: maxDimension, height: maxDimension) }
        let scale = maxDimension / max(s.width, s.height)
        return CGSize(width: s.width * scale, height: s.height * scale)
    }

    static func muzzlePoint(for anchor: SKNode, facingRight: Bool, gunIndex: Int) -> CGPoint {
        let spread = CGFloat((gunIndex % 5) - 2) * 14.0
        return CGPoint(x: anchor.position.x + (facingRight ? 48 : -48) + spread * 0.45, y: anchor.position.y - 14 + CGFloat((gunIndex % 3) - 1) * 5.0)
    }

    static func makePromptRing(radius: CGFloat) -> SKShapeNode {
        let ring = shape(SKShapeNode(circleOfRadius: radius), fill: .clear, stroke: NSColor(red: 1.0, green: 0.78, blue: 0.26, alpha: 0.65), lineWidth: 2.0)
        ring.zPosition = -2
        ring.run(.repeatForever(.sequence([.fadeAlpha(to: 0.25, duration: 0.55), .fadeAlpha(to: 0.85, duration: 0.55)])))
        return ring
    }

    static func startGentleBob(on node: SKNode, amplitude: CGFloat, duration: TimeInterval) {
        let up = SKAction.moveBy(x: 0, y: amplitude, duration: duration)
        up.timingMode = .easeInEaseOut
        node.run(.repeatForever(.sequence([up, up.reversed()])))
    }
}

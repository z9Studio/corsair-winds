import AppKit
import SpriteKit
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
enum CombatOrdnanceEffects {
    static func launchSpecialOrdnance(
        kind: CombatVisualEventKind, in scene: SKScene, worldRoot: SKNode,
        from start: CGPoint, targetAnchor: SKNode, targetSprite: SKSpriteNode?,
        damage: Int, delay: TimeInterval = 0, onImpact: @escaping @MainActor () -> Void
    ) {
        let fireBlock: @MainActor () -> Void = { [weak scene, weak worldRoot, weak targetAnchor, weak targetSprite] in
            guard let scene, let worldRoot, let targetAnchor else { onImpact(); return }
            CombatEffects.spawnMuzzleFlash(in: scene, at: start)
            let end = kind == .chainShotStrike
                ? CGPoint(x: targetAnchor.position.x, y: targetAnchor.position.y + 18)
                : targetAnchor.position
            let (proj, arcHeight, duration) = buildProjectile(kind: kind, in: scene)
            proj.position = start; proj.zPosition = 62; scene.addChild(proj)
            proj.run(.sequence([
                CombatEffects.quadArcTravel(from: start, to: end, arcHeight: arcHeight, duration: duration),
                .run { [weak scene, weak worldRoot, weak targetAnchor, weak targetSprite] in
                    Task { @MainActor in
                        if let scene, let worldRoot {
                            spawnImpact(kind: kind, in: scene, worldRoot: worldRoot, at: end, targetAnchor: targetAnchor, targetSprite: targetSprite, damage: damage)
                        }
                        onImpact()
                    }
                },
                .removeFromParent()
            ]))
        }
        if delay <= 0 {
            fireBlock()
        } else {
            scene.run(.sequence([.wait(forDuration: delay), .run { Task { @MainActor in fireBlock() } }]))
        }
    }

    private static func buildProjectile(kind: CombatVisualEventKind, in scene: SKScene) -> (SKNode, CGFloat, TimeInterval) {
        switch kind {
        case .firePotBarrage:
            let node: SKNode
            if let tex = ArtCatalog.texture(named: SpecialAmmo.firePots.artKey) {
                node = SKSpriteNode(texture: tex, size: CGSize(width: 34, height: 34))
            } else {
                let pot = CombatEffects.shape(SKShapeNode(circleOfRadius: 11), fill: NSColor(red: 0.90, green: 0.34, blue: 0.09, alpha: 0.96), stroke: NSColor(red: 1.0, green: 0.84, blue: 0.28, alpha: 1.0), lineWidth: 2.0)
                pot.addChild(CombatEffects.shape(SKShapeNode(circleOfRadius: 5), fill: NSColor(red: 1.0, green: 0.93, blue: 0.45, alpha: 0.95)))
                node = pot
            }
            node.run(.rotate(byAngle: -.pi * 4.5, duration: 0.64))
            attachFlightTrail(to: node, in: scene, volcanic: false)
            return (node, 135, 0.64)

        case .chainShotStrike:
            let rig = SKNode()
            rig.addChild(CombatEffects.shape(SKShapeNode(circleOfRadius: 18), fill: NSColor(red: 0.78, green: 0.92, blue: 1.0, alpha: 0.14), stroke: NSColor(red: 0.72, green: 0.90, blue: 1.0, alpha: 0.62), lineWidth: 1.8))
            if let tex = ArtCatalog.texture(named: SpecialAmmo.chainShot.artKey) {
                rig.addChild(SKSpriteNode(texture: tex, size: CGSize(width: 38, height: 38)))
            } else {
                for i in -2...2 {
                    let link = CombatEffects.shape(SKShapeNode(ellipseOf: CGSize(width: 5.5, height: 3.4)), fill: .clear, stroke: NSColor(red: 0.80, green: 0.86, blue: 0.92, alpha: 0.95), lineWidth: 1.4)
                    link.position = CGPoint(x: CGFloat(i) * 4.5, y: 0); rig.addChild(link)
                }
                for xOff: CGFloat in [-13, 13] {
                    let ball = CombatEffects.shape(SKShapeNode(circleOfRadius: 5.2), fill: NSColor(red: 0.18, green: 0.20, blue: 0.24, alpha: 1.0), stroke: NSColor(red: 0.74, green: 0.86, blue: 0.96, alpha: 0.95), lineWidth: 1.3)
                    ball.position = CGPoint(x: xOff, y: 0); rig.addChild(ball)
                }
            }
            rig.run(.rotate(byAngle: .pi * 8, duration: 0.54))
            return (rig, 68, 0.54)

        default:
            let bomb: SKNode = ArtCatalog.texture(named: SpecialAmmo.idolBombs.artKey)
                .map { SKSpriteNode(texture: $0, size: CGSize(width: 42, height: 42)) }
                ?? CombatEffects.shape(SKShapeNode(circleOfRadius: 15), fill: NSColor(red: 0.80, green: 0.16, blue: 0.10, alpha: 0.96), stroke: NSColor(red: 1.0, green: 0.84, blue: 0.28, alpha: 1.0), lineWidth: 2.6)
            bomb.run(.group([
                .rotate(byAngle: -.pi * 4.5, duration: 0.82),
                .sequence([.scale(to: 1.35, duration: 0.41), .scale(to: 1.0, duration: 0.41)])
            ]))
            attachFlightTrail(to: bomb, in: scene, volcanic: true)
            return (bomb, 190, 0.82)
        }
    }

    private static func attachFlightTrail(to node: SKNode, in scene: SKScene, volcanic: Bool) {
        let emit = SKAction.run { [weak scene, weak node] in
            Task { @MainActor in
                guard let scene, let node else { return }
                let sparkShape = volcanic ? SKShapeNode(circleOfRadius: .random(in: 3.0...5.2)) : SKShapeNode(ellipseOf: CGSize(width: 7, height: 13))
                let sparkCol = Bool.random() ? NSColor(red: 1.0, green: volcanic ? 0.34 : 0.48, blue: 0.09, alpha: 0.94) : NSColor(red: 1.0, green: 0.85, blue: 0.25, alpha: 0.94)
                CombatEffects.spawnDebris(in: scene, node: CombatEffects.shape(sparkShape, fill: sparkCol), at: node.position, z: 61, dx: .random(in: -10...10), dy: .random(in: -10...12), duration: 0.28, scale: 0.22, spin: .random(in: -1...1))
                let smoke = CombatEffects.shape(
                    SKShapeNode(circleOfRadius: .random(in: 5.5...9.8)),
                    fill: volcanic ? NSColor(red: 0.24, green: 0.19, blue: 0.17, alpha: 0.42) : NSColor(red: 0.16, green: 0.14, blue: 0.13, alpha: 0.56),
                    stroke: volcanic ? NSColor(red: 0.86, green: 0.42, blue: 0.16, alpha: 0.65) : .clear, lineWidth: volcanic ? 1.8 : 0
                )
                CombatEffects.spawnDebris(in: scene, node: smoke, at: node.position, z: 59, dx: .random(in: -10...10), dy: .random(in: 10...24), duration: 0.46, scale: 2.25)
            }
        }
        node.run(.repeatForever(.sequence([emit, .wait(forDuration: volcanic ? 0.045 : 0.04)])))
    }

    private static func spawnImpact(
        kind: CombatVisualEventKind, in scene: SKScene, worldRoot: SKNode, at end: CGPoint,
        targetAnchor: SKNode?, targetSprite: SKSpriteNode?, damage: Int
    ) {
        switch kind {
        case .firePotBarrage:
            CombatEffects.spawnExpandingRing(in: scene, at: end, radius: 20, fill: NSColor(red: 1.0, green: 0.42, blue: 0.08, alpha: 0.48), stroke: NSColor(red: 1.0, green: 0.84, blue: 0.24, alpha: 1.0), lineWidth: 3.5, z: 72, scale: 3.2, duration: 0.38)
            for _ in 0..<10 {
                let col = Bool.random() ? NSColor(red: 1.0, green: 0.44, blue: 0.06, alpha: 0.96) : NSColor(red: 1.0, green: 0.82, blue: 0.20, alpha: 0.96)
                CombatEffects.spawnDebris(in: scene, node: CombatEffects.shape(SKShapeNode(ellipseOf: CGSize(width: 6, height: 10)), fill: col), at: end, z: 73, dx: .random(in: -54...54), dy: .random(in: -24...42), duration: 0.44, scale: 0.35, spin: .random(in: -2...2))
            }
            if let targetAnchor { attachRoaringDeckFire(to: targetAnchor) }
            CombatEffects.shakeCamera(worldRoot, intensity: 7)
            CombatEffects.spawnFloatingText(in: scene, text: "-\(damage) 🔥", at: CGPoint(x: end.x, y: end.y + 34), color: NSColor(red: 1.0, green: 0.56, blue: 0.14, alpha: 1.0))

        case .chainShotStrike:
            let slash = CombatEffects.shape(SKShapeNode(ellipseOf: CGSize(width: 120, height: 12)), fill: .white, stroke: NSColor(red: 0.56, green: 0.95, blue: 1.0, alpha: 1.0), lineWidth: 2.4)
            slash.position = end; slash.zPosition = 75; scene.addChild(slash)
            slash.run(.sequence([.group([.scaleX(to: 1.55, y: 0.30, duration: 0.26), .fadeOut(withDuration: 0.26)]), .removeFromParent()]))
            for i in 0..<12 {
                let isSail = i % 2 == 0
                let scrap = CombatEffects.shape(
                    SKShapeNode(rectOf: isSail ? CGSize(width: 10, height: 6.5) : CGSize(width: 12.5, height: 2.8), cornerRadius: 1),
                    fill: isSail ? NSColor(red: 0.96, green: 0.93, blue: 0.84, alpha: 0.95) : NSColor(red: 0.44, green: 0.27, blue: 0.13, alpha: 0.95)
                )
                CombatEffects.spawnDebris(in: scene, node: scrap, at: end, z: 74, dx: .random(in: -62...62), dy: .random(in: -82...(-36)), duration: isSail ? 0.78 : 0.62, scale: 0.65, spin: .random(in: -5...5))
            }
            targetSprite?.run(.sequence([.rotate(byAngle: 0.14, duration: 0.09), .rotate(byAngle: -0.23, duration: 0.13), .rotate(byAngle: 0.09, duration: 0.12)]))
            CombatEffects.shakeCamera(worldRoot, intensity: 10)
            CombatEffects.spawnFloatingText(in: scene, text: "⛓ RIGGING SLOWED! -\(damage)", at: CGPoint(x: end.x, y: end.y + 36), color: NSColor(red: 0.68, green: 0.97, blue: 1.0, alpha: 1.0))

        default:
            CombatEffects.spawnExpandingRing(in: scene, at: end, radius: 22, fill: NSColor(red: 1.0, green: 0.97, blue: 0.80, alpha: 0.96), stroke: .white, lineWidth: 3.6, z: 77, scale: 3.5, duration: 0.30)
            let column = CombatEffects.shape(SKShapeNode(rectOf: CGSize(width: 38, height: 135), cornerRadius: 18), fill: NSColor(red: 0.94, green: 0.26, blue: 0.08, alpha: 0.88), stroke: NSColor(red: 1.0, green: 0.86, blue: 0.30, alpha: 1.0), lineWidth: 3.0)
            column.addChild(CombatEffects.shape(SKShapeNode(rectOf: CGSize(width: 18, height: 118), cornerRadius: 9), fill: NSColor(red: 1.0, green: 0.92, blue: 0.46, alpha: 0.92)))
            column.position = CGPoint(x: end.x, y: end.y + 52); column.zPosition = 75; scene.addChild(column)
            column.run(.sequence([.group([.scaleX(to: 1.75, y: 1.35, duration: 0.50), .fadeOut(withDuration: 0.50)]), .removeFromParent()]))
            for (w, h, sc, dur) in [(CGFloat(68), CGFloat(22), CGFloat(3.8), 0.54), (44, 14, 3.0, 0.40)] {
                let wave = CombatEffects.shape(SKShapeNode(ellipseOf: CGSize(width: w, height: h)), fill: .clear, stroke: NSColor(red: 0.86, green: 0.97, blue: 1.0, alpha: 0.92), lineWidth: 3.0)
                wave.position = CGPoint(x: end.x, y: end.y - 18); wave.zPosition = 71; scene.addChild(wave)
                wave.run(.sequence([.group([.scale(to: sc, duration: dur), .fadeOut(withDuration: dur)]), .removeFromParent()]))
            }
            for xOff: CGFloat in [-46, -18, 18, 46] {
                let geyser = CombatEffects.shape(SKShapeNode(rectOf: CGSize(width: 12, height: 58), cornerRadius: 6), fill: NSColor(red: 0.88, green: 0.98, blue: 1.0, alpha: 0.88), stroke: .white, lineWidth: 1.2)
                geyser.position = CGPoint(x: end.x + xOff, y: end.y - 10); geyser.zPosition = 74; scene.addChild(geyser)
                geyser.run(.sequence([.group([.moveBy(x: xOff * 0.22, y: 46, duration: 0.48), .scaleX(to: 1.3, y: 1.45, duration: 0.48), .fadeOut(withDuration: 0.48)]), .removeFromParent()]))
            }
            CombatEffects.shakeCamera(worldRoot, intensity: 16)
            CombatEffects.spawnFloatingText(in: scene, text: "🗿 IDOL BLAST! -\(damage)", at: CGPoint(x: end.x, y: end.y + 56), color: NSColor(red: 1.0, green: 0.86, blue: 0.30, alpha: 1.0))
        }
    }

    private static func attachRoaringDeckFire(to anchor: SKNode) {
        let fire = SKNode(); fire.name = "deckFire"; fire.zPosition = 16; anchor.addChild(fire)
        for (i, xOff) in [-30, -14, 0, 15, 31].enumerated() {
            let fill = i % 2 == 0 ? NSColor(red: 1.0, green: 0.46, blue: 0.08, alpha: 0.90) : NSColor(red: 1.0, green: 0.80, blue: 0.18, alpha: 0.88)
            let plume = CombatEffects.shape(SKShapeNode(ellipseOf: CGSize(width: 13, height: 24)), fill: fill, stroke: NSColor(red: 1.0, green: 0.92, blue: 0.42, alpha: 0.85), lineWidth: 1.0)
            plume.position = CGPoint(x: CGFloat(xOff), y: CGFloat(-16 + (i % 3) * 3)); fire.addChild(plume)
            plume.run(.repeatForever(.sequence([.scaleX(to: 0.84, y: 1.28, duration: 0.12 + Double(i) * 0.02), .scaleX(to: 1.14, y: 0.86, duration: 0.12)])))
        }
        let smokeEmit = SKAction.run { [weak fire] in
            Task { @MainActor in
                guard let fire else { return }
                let puff = CombatEffects.shape(SKShapeNode(circleOfRadius: .random(in: 6...10)), fill: NSColor(white: 0.15, alpha: 0.55))
                CombatEffects.spawnDebris(in: fire, node: puff, at: CGPoint(x: .random(in: -28...28), y: -6), z: -1, dx: .random(in: -12...14), dy: .random(in: 42...72), duration: 0.85, scale: 2.2)
            }
        }
        fire.run(.sequence([.repeat(.sequence([smokeEmit, .wait(forDuration: 0.16)]), count: 13), .fadeOut(withDuration: 0.25), .removeFromParent()]))
    }

    static func animateShipSinking(
        in scene: SKScene, anchor: SKNode, sprite: SKSpriteNode,
        isFort: Bool, worldRoot: SKNode, onComplete: @escaping @MainActor () -> Void
    ) {
        sprite.removeAllActions()
        let origin = anchor.position
        if isFort {
            for (idx, off) in [CGPoint(x: -32, y: 10), CGPoint(x: 26, y: 18), CGPoint(x: -12, y: -8), CGPoint(x: 30, y: -4)].enumerated() {
                scene.run(.sequence([.wait(forDuration: Double(idx) * 0.16), .run { [weak scene, weak worldRoot] in
                    Task { @MainActor in
                        guard let scene, let worldRoot else { return }
                        let pt = CGPoint(x: origin.x + off.x, y: origin.y + off.y)
                        CombatEffects.spawnExplosion(in: scene, at: pt, scale: 1.05)
                        CombatEffects.shakeCamera(worldRoot, intensity: 11)
                        for _ in 0..<5 {
                            let dust = CombatEffects.shape(SKShapeNode(circleOfRadius: .random(in: 10...16)), fill: NSColor(red: 0.58, green: 0.53, blue: 0.45, alpha: 0.68))
                            CombatEffects.spawnDebris(in: scene, node: dust, at: pt, z: 73, dx: .random(in: -34...34), dy: .random(in: 18...56), duration: 0.78, scale: 2.3)
                        }
                    }
                }]))
            }
            sprite.run(.sequence([.wait(forDuration: 0.48), .group([.moveBy(x: 0, y: -28, duration: 0.95), .fadeOut(withDuration: 0.95)]), .run { Task { @MainActor in onComplete() } }]))
            return
        }
        sprite.run(.repeat(.sequence([.moveBy(x: -6, y: 0, duration: 0.04), .moveBy(x: 12, y: 0, duration: 0.08), .moveBy(x: -6, y: 0, duration: 0.04)]), count: 3))
        for (idx, xOff) in [CGFloat(-32), 2, 32].enumerated() {
            scene.run(.sequence([.wait(forDuration: Double(idx) * 0.16), .run { [weak scene, weak worldRoot] in
                Task { @MainActor in
                    guard let scene, let worldRoot else { return }
                    let pt = CGPoint(x: origin.x + xOff, y: origin.y + CGFloat(idx % 2 == 0 ? -4 : 6))
                    CombatEffects.spawnExplosion(in: scene, at: pt, scale: 0.9)
                    CombatEffects.shakeCamera(worldRoot, intensity: 7)
                    for k in 0..<5 {
                        let node = k < 3
                            ? CombatEffects.shape(SKShapeNode(rectOf: CGSize(width: 11, height: 2.8), cornerRadius: 1), fill: NSColor(red: 0.34, green: 0.20, blue: 0.09, alpha: 0.96))
                            : CombatEffects.shape(SKShapeNode(circleOfRadius: 9), fill: NSColor(white: 0.14, alpha: 0.65))
                        CombatEffects.spawnDebris(in: scene, node: node, at: pt, z: 73, dx: .random(in: -44...44), dy: .random(in: k < 3 ? -26...46 : 24...64), duration: 0.62, scale: k < 3 ? 0.8 : 2.1, spin: .random(in: -4...4))
                    }
                }
            }]))
        }
        let waterline = CGPoint(x: origin.x, y: origin.y - 22)
        let plunge = SKAction.moveBy(x: 8, y: -68, duration: 1.10); plunge.timingMode = .easeIn
        sprite.run(.sequence([
            .wait(forDuration: 0.48),
            .run { [weak scene, weak anchor] in
                Task { @MainActor in
                    anchor?.enumerateChildNodes(withName: "deckFire") { n, _ in n.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()])) }
                    if let scene { CombatEffects.spawnSinkVortexAndFlotsam(in: scene, at: waterline) }
                }
            },
            .group([.rotate(byAngle: 0.52, duration: 1.10), plunge, .scaleX(to: 0.96, y: 0.82, duration: 1.10), .fadeOut(withDuration: 1.10)]),
            .wait(forDuration: 0.07),
            .run { Task { @MainActor in onComplete() } }
        ]))
    }
}

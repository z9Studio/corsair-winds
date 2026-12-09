import AppKit
import SpriteKit
import CorsairWindsCore
import CorsairWindsMedia

@MainActor
public final class NavalCombatScene: SKScene {
    public var onTick: ((Double) -> Void)?
    public var onSelectEnemy: ((String) -> Void)?
    public var isBusyAnimating: Bool { activeSequenceCount > 0 }
    public var onAnimationsSettled: (() -> Void)?

    private let worldRoot = SKNode(), bgSprite = SKSpriteNode(), playerAnchor = SKNode(), playerNode = SKSpriteNode()
    private let targetReticle = SKShapeNode(circleOfRadius: 62)
    private var enemyAnchors: [String: SKNode] = [:], enemyNodes: [String: SKSpriteNode] = [:]
    private var enemyBars: [String: SKShapeNode] = [:], enemyPromptRings: [String: SKShapeNode] = [:]
    private var enemyDamageStages: [String: Int] = [:], inFlightCountByEnemy: [String: Int] = [:]
    private var sunkEnemyIDs: Set<String> = [], pendingSinkIDs: Set<String> = []
    private var latestKnownEnemyState: [String: EnemyVessel] = [:]
    private var activeSequenceCount = 0, lastPlayerDamageStage = -1, lastShipArtKey = ""
    private var lastUpdateTime: TimeInterval = 0, lastFacingScale: CGFloat = 1.0

    public override func didMove(to view: SKView) {
        backgroundColor = NSColor(red: 0.05, green: 0.14, blue: 0.20, alpha: 1); scaleMode = .resizeFill
        if worldRoot.parent == nil {
            addChild(worldRoot)
            if let tex = ArtCatalog.texture(named: "combat_ocean_bg") { bgSprite.texture = tex }
            bgSprite.zPosition = 0; worldRoot.addChild(bgSprite)
            playerAnchor.zPosition = 48
            let shadow = CombatEffects.shape(SKShapeNode(ellipseOf: CGSize(width: 150, height: 19)), fill: NSColor.black.withAlphaComponent(0.32))
            shadow.position = CGPoint(x: 0, y: -66); shadow.zPosition = -1
            playerAnchor.addChild(shadow); playerAnchor.addChild(playerNode); worldRoot.addChild(playerAnchor)
            CombatEffects.startGentleBob(on: playerNode, amplitude: 5.0, duration: 1.8)
            _ = CombatEffects.shape(targetReticle, fill: .clear, stroke: NSColor(red: 1.0, green: 0.82, blue: 0.26, alpha: 0.96), lineWidth: 3.0)
            targetReticle.zPosition = 25; CombatEffects.addCrosshairTicks(to: targetReticle, radius: 62)
            targetReticle.run(.repeatForever(.sequence([.scale(to: 1.07, duration: 0.6), .scale(to: 0.95, duration: 0.6)])))
            worldRoot.addChild(targetReticle)
        }
        layoutBackdrop()
    }

    public override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize); layoutBackdrop()
    }

    public override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 { lastUpdateTime = currentTime; return }
        let dt = min(0.1, currentTime - lastUpdateTime)
        lastUpdateTime = currentTime; onTick?(dt)
    }

    public func sync(state: GameState, combat: CombatState) {
        for enemy in combat.enemies { latestKnownEnemyState[enemy.id] = enemy }
        let maxHP = state.ship.maxHull(with: state.ownedItems)
        let dmgStage = EnemyVessel.damageStage(current: state.ship.currentHull, maxHull: maxHP)
        if lastShipArtKey != state.ship.shipClass.artKey || lastPlayerDamageStage != dmgStage {
            lastShipArtKey = state.ship.shipClass.artKey; lastPlayerDamageStage = dmgStage
            if let tex = ShipDamageRenderer.texture(for: lastShipArtKey, damageStage: dmgStage) {
                playerNode.texture = tex; playerNode.size = CombatEffects.aspectFittedSize(for: tex, maxDimension: 210)
            }
            playerNode.zRotation = CGFloat(dmgStage) * -0.055
            CombatEffects.updateDamageEffects(on: playerAnchor, stage: dmgStage)
        }
        syncEnemies(combat: combat)
        let baseX = size.width * 0.38, baseY = size.height * 0.31 - CGFloat(dmgStage) * 4.5
        if combat.isFleeing {
            playerNode.xScale = -1.0
            playerAnchor.position = CGPoint(x: baseX - CGFloat(combat.fleeProgress) * (size.width * 0.42), y: baseY)
        } else {
            if let selID = combat.selectedEnemyID, let targetX = enemyAnchors[selID]?.position.x {
                lastFacingScale = targetX >= baseX ? 1.0 : -1.0
            }
            playerNode.xScale = lastFacingScale
            playerAnchor.position = CGPoint(x: baseX, y: baseY)
        }
    }

    public func handleVisualEvents(_ events: [CombatVisualEvent]) {
        let targetedIDs = Set(events.compactMap { ev -> String? in
            guard [.playerVolley, .firePotBarrage, .chainShotStrike, .idolBombBlast].contains(ev.kind),
                  let tid = ev.targetID, enemyAnchors[tid] != nil else { return nil }
            return tid
        })
        for event in events where event.kind == .enemySunk {
            if let tid = event.targetID {
                pendingSinkIDs.insert(tid)
                if !targetedIDs.contains(tid) && inFlightCountByEnemy[tid, default: 0] == 0 { startSinkingIfPending(tid) }
            }
        }
        var staggerIdx = 0
        for event in events {
            switch event.kind {
            case .playerVolley:
                guard let tid = event.targetID, let anchor = enemyAnchors[tid] else { continue }
                inFlightCountByEnemy[tid, default: 0] += 1; beginSequence()
                let muzzle = CombatEffects.muzzlePoint(for: playerAnchor, facingRight: anchor.position.x >= playerAnchor.position.x, gunIndex: event.cannonIndex ?? 0)
                CombatEffects.launchCannonball(in: self, from: muzzle, to: anchor.position, color: .darkGray) { [weak self] in
                    guard let self else { return }
                    CombatEffects.spawnExplosion(in: self, at: anchor.position, scale: 0.9, damageText: "-\(event.damage)")
                    self.resolveProjectileImpact(for: tid, settleDelay: 0.25)
                }
            case .playerMiss:
                guard let tid = event.targetID, let anchor = enemyAnchors[tid] else { continue }
                beginSequence()
                let muzzle = CombatEffects.muzzlePoint(for: playerAnchor, facingRight: anchor.position.x >= playerAnchor.position.x, gunIndex: event.cannonIndex ?? 0)
                let missPoint = CGPoint(x: anchor.position.x + .random(in: -34...34), y: anchor.position.y - 36)
                CombatEffects.launchCannonball(in: self, from: muzzle, to: missPoint, color: .darkGray) { [weak self] in
                    guard let self else { return }
                    CombatEffects.spawnWaterSplash(in: self, at: missPoint); self.endSequence(after: 0.25)
                }
            case .enemyVolley:
                guard let sid = event.sourceID, let source = enemyAnchors[sid] else { continue }
                beginSequence()
                let muzzle = CombatEffects.muzzlePoint(for: source, facingRight: playerAnchor.position.x >= source.position.x, gunIndex: 0)
                CombatEffects.launchCannonball(in: self, from: muzzle, to: playerAnchor.position, color: .black) { [weak self] in
                    guard let self else { return }
                    CombatEffects.spawnExplosion(in: self, at: self.playerAnchor.position, scale: 0.85, damageText: "-\(event.damage)")
                    CombatEffects.shakeCamera(self.worldRoot, intensity: 6); self.endSequence(after: 0.25)
                }
            case .firePotBarrage, .chainShotStrike, .idolBombBlast:
                guard let tid = event.targetID, let anchor = enemyAnchors[tid] else { continue }
                let delay = Double(staggerIdx) * 0.10; staggerIdx += 1
                inFlightCountByEnemy[tid, default: 0] += 1; beginSequence()
                let muzzle = CombatEffects.muzzlePoint(for: playerAnchor, facingRight: anchor.position.x >= playerAnchor.position.x, gunIndex: staggerIdx)
                CombatOrdnanceEffects.launchSpecialOrdnance(
                    kind: event.kind, in: self, worldRoot: worldRoot, from: muzzle,
                    targetAnchor: anchor, targetSprite: enemyNodes[tid], damage: event.damage, delay: delay
                ) { [weak self] in self?.resolveProjectileImpact(for: tid, settleDelay: 0.45) }
            case .enemySunk, .playerHit, .fleeCompleted:
                break
            }
        }
    }

    public override func mouseDown(with event: NSEvent) {
        let loc = event.location(in: self)
        var bestID: String?; var bestDist: CGFloat = 95.5
        for (id, anchor) in enemyAnchors where !sunkEnemyIDs.contains(id) && !pendingSinkIDs.contains(id) {
            let d = hypot(anchor.position.x - loc.x, anchor.position.y - loc.y)
            if d < bestDist { bestDist = d; bestID = id }
        }
        if let bestID { onSelectEnemy?(bestID) }
    }

    private func beginSequence() { activeSequenceCount += 1 }
    private func endSequence() {
        activeSequenceCount = max(0, activeSequenceCount - 1)
        if activeSequenceCount == 0 { onAnimationsSettled?() }
    }
    private func endSequence(after delay: TimeInterval) {
        run(.sequence([.wait(forDuration: delay), .run { [weak self] in Task { @MainActor in self?.endSequence() } }]))
    }

    private func resolveProjectileImpact(for tid: String, settleDelay: TimeInterval) {
        let remaining = max(0, inFlightCountByEnemy[tid, default: 0] - 1)
        inFlightCountByEnemy[tid] = remaining
        if let latest = latestKnownEnemyState[tid] { applyVisualDamage(for: latest) }
        if remaining == 0 { startSinkingIfPending(tid) }
        endSequence(after: settleDelay)
    }

    private func startSinkingIfPending(_ tid: String) {
        guard pendingSinkIDs.remove(tid) != nil, !sunkEnemyIDs.contains(tid),
              let anchor = enemyAnchors[tid], let sprite = enemyNodes[tid] else { return }
        sunkEnemyIDs.insert(tid)
        enemyBars[tid]?.isHidden = true; enemyPromptRings[tid]?.isHidden = true
        if targetReticle.position == anchor.position { targetReticle.isHidden = true }
        anchor.childNode(withName: "damageFX")?.removeFromParent()
        let isFort = latestKnownEnemyState[tid]?.kind.isFort ?? false
        beginSequence()
        CombatOrdnanceEffects.animateShipSinking(in: self, anchor: anchor, sprite: sprite, isFort: isFort, worldRoot: worldRoot) { [weak self] in
            self?.endSequence()
        }
    }

    private func applyVisualDamage(for enemy: EnemyVessel) {
        guard !sunkEnemyIDs.contains(enemy.id), let anchor = enemyAnchors[enemy.id] else { return }
        let stage = enemy.damageStage
        if enemyDamageStages[enemy.id] != stage {
            enemyDamageStages[enemy.id] = stage
            if !enemy.kind.isFort, let tex = ShipDamageRenderer.texture(for: enemy.kind.artKey, damageStage: stage) {
                enemyNodes[enemy.id]?.texture = tex; enemyNodes[enemy.id]?.zRotation = CGFloat(stage) * 0.055
            }
            CombatEffects.updateDamageEffects(on: anchor, stage: stage)
        }
        if let bar = enemyBars[enemy.id] {
            bar.isHidden = !(enemy.isAlive || pendingSinkIDs.contains(enemy.id) || inFlightCountByEnemy[enemy.id, default: 0] > 0)
            CombatEffects.updateHealthBar(bar, ratio: CGFloat(enemy.currentHull) / CGFloat(max(1, enemy.maxHull)))
        }
    }

    private func makeEnemyNode(for enemy: EnemyVessel, index: Int) -> SKNode {
        let container = SKNode(), tex = ArtCatalog.texture(named: enemy.kind.artKey), sprite = SKSpriteNode(texture: tex)
        let maxDim: CGFloat = enemy.kind == .fortBastion ? 215 : (enemy.kind == .pirateGalleon ? 198 : 172)
        sprite.size = tex.map { CombatEffects.aspectFittedSize(for: $0, maxDimension: maxDim) } ?? CGSize(width: maxDim, height: maxDim)
        container.addChild(sprite)
        if !enemy.kind.isFort { CombatEffects.startGentleBob(on: sprite, amplitude: 4.0, duration: 1.6 + Double(index) * 0.2) }
        let promptRing = CombatEffects.makePromptRing(radius: maxDim * 0.38)
        let bar = CombatEffects.makeHealthBar(name: enemy.name, isFort: enemy.kind.isFort)
        bar.position = CGPoint(x: 0, y: sprite.size.height * 0.52 + 12)
        CombatEffects.updateHealthBar(bar, ratio: CGFloat(enemy.currentHull) / CGFloat(max(1, enemy.maxHull)))
        container.addChild(promptRing); container.addChild(bar); worldRoot.addChild(container)
        enemyAnchors[enemy.id] = container; enemyNodes[enemy.id] = sprite
        enemyBars[enemy.id] = bar; enemyPromptRings[enemy.id] = promptRing; enemyDamageStages[enemy.id] = 0
        return container
    }

    private func syncEnemies(combat: CombatState) {
        let currentIDs = Set(combat.enemies.map(\.id))
        for (id, anchor) in enemyAnchors where !currentIDs.contains(id) {
            anchor.removeFromParent(); enemyAnchors.removeValue(forKey: id); enemyNodes.removeValue(forKey: id)
            enemyBars.removeValue(forKey: id); enemyPromptRings.removeValue(forKey: id); enemyDamageStages.removeValue(forKey: id)
            sunkEnemyIDs.remove(id); inFlightCountByEnemy.removeValue(forKey: id); pendingSinkIDs.remove(id); latestKnownEnemyState.removeValue(forKey: id)
        }
        let awaitingTarget = combat.selectedEnemyID == nil && !combat.isResolved && !combat.isFleeing
        let count = max(1, combat.enemies.count)
        for (index, enemy) in combat.enemies.enumerated() {
            let anchor = enemyAnchors[enemy.id] ?? makeEnemyNode(for: enemy, index: index)
            if inFlightCountByEnemy[enemy.id, default: 0] > 0 || pendingSinkIDs.contains(enemy.id) {
                enemyBars[enemy.id]?.isHidden = false
            } else if !sunkEnemyIDs.contains(enemy.id) {
                applyVisualDamage(for: enemy)
            }
            let shownStage = enemyDamageStages[enemy.id] ?? 0
            let slot = CombatEffects.enemyFormationSlot(index: index, total: count, isFort: enemy.kind.isFort)
            anchor.position = CGPoint(x: size.width * slot.x, y: size.height * slot.y - (enemy.kind.isFort ? 0 : CGFloat(shownStage) * 4.5))
            anchor.setScale(slot.scale); anchor.zPosition = 55 - CGFloat(slot.y * 50)
            enemyPromptRings[enemy.id]?.isHidden = !(awaitingTarget && enemy.isAlive && !sunkEnemyIDs.contains(enemy.id))
        }
        if let selID = combat.selectedEnemyID, let selAnchor = enemyAnchors[selID], !sunkEnemyIDs.contains(selID) {
            targetReticle.isHidden = false; targetReticle.position = selAnchor.position
        } else {
            targetReticle.isHidden = true
        }
    }

    private func layoutBackdrop() {
        guard size.width > 10, size.height > 10 else { return }
        let w = max(size.width, size.height * (16.0 / 9.0))
        bgSprite.size = CGSize(width: w, height: w * (9.0 / 16.0))
        bgSprite.position = CGPoint(x: size.width / 2, y: size.height / 2)
    }
}

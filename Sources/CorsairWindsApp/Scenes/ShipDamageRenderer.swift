import AppKit
import SpriteKit
import CorsairWindsMedia

/// Dynamically generates and caches progressive battle-damaged ship sprites (Stage 0 pristine -> Stage 3 tattered wreck).
@MainActor
public enum ShipDamageRenderer {
    private static var textureCache: [String: SKTexture] = [:]
    private static var imageCache: [String: NSImage] = [:]

    public static func texture(for artKey: String, damageStage: Int) -> SKTexture? {
        let stage = max(0, min(3, damageStage))
        if stage == 0 { return ArtCatalog.texture(named: artKey) }
        let cacheKey = "\(artKey)_dmg_\(stage)"
        if let cached = textureCache[cacheKey] { return cached }
        guard let damagedImage = image(for: artKey, damageStage: stage) else {
            return ArtCatalog.texture(named: artKey)
        }
        let tex = SKTexture(image: damagedImage)
        tex.filteringMode = .linear
        textureCache[cacheKey] = tex
        return tex
    }

    public static func image(for artKey: String, damageStage: Int) -> NSImage? {
        let stage = max(0, min(3, damageStage))
        if stage == 0 { return ArtCatalog.image(named: artKey) }
        let cacheKey = "\(artKey)_dmg_\(stage)"
        if let cached = imageCache[cacheKey] { return cached }
        guard let base = ArtCatalog.image(named: artKey),
              let cgBase = base.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return ArtCatalog.image(named: artKey)
        }
        guard let rendered = renderDamagedCGImage(from: cgBase, artKey: artKey, stage: stage) else {
            return base
        }
        let ns = NSImage(cgImage: rendered, size: NSSize(width: rendered.width, height: rendered.height))
        imageCache[cacheKey] = ns
        return ns
    }

    private static func renderDamagedCGImage(from base: CGImage, artKey: String, stage: Int) -> CGImage? {
        let w = base.width
        let h = base.height
        guard w > 32, h > 32 else { return nil }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        let bounds = CGRect(x: 0, y: 0, width: w, height: h)
        ctx.draw(base, in: bounds)

        let seed = artKey.unicodeScalars.reduce(17) { ($0 &* 31) &+ Int($1.value) }
        let holes = sailTearSpecs(stage: stage, width: CGFloat(w), height: CGFloat(h), seed: seed)

        // 1. Weathered smoke darkening & hull battle scars strictly inside existing ship pixels (.sourceAtop)
        ctx.saveGState()
        ctx.setBlendMode(.sourceAtop)

        let sootAlpha: CGFloat = stage == 1 ? 0.07 : (stage == 2 ? 0.16 : 0.27)
        ctx.setFillColor(CGColor(red: 0.12, green: 0.07, blue: 0.04, alpha: sootAlpha))
        ctx.fill(bounds)

        // Charred rings around every sail cannonball tear (stays on sail fabric around the hole)
        for tear in holes {
            let scorchPath = jaggedTearPath(center: tear.center, rx: tear.rx * 1.48, ry: tear.ry * 1.48, seed: tear.seed)
            ctx.addPath(scorchPath)
            ctx.setFillColor(CGColor(red: 0.14, green: 0.07, blue: 0.03, alpha: stage >= 2 ? 0.72 : 0.50))
            ctx.fillPath()
        }

        // Splintered hull cannon impact gouges along the lower wooden hull (y in 0.08...0.34 in CG bottom-up)
        let scarCount = stage * 3 + 1
        for i in 0..<scarCount {
            let hVal = hash(seed &+ i &* 131 &+ stage &* 17)
            let sx = CGFloat(w) * (0.18 + CGFloat(hVal % 64) / 100.0)
            let sy = CGFloat(h) * (0.09 + CGFloat((hVal >> 7) % 24) / 100.0)
            let sr = CGFloat(w) * (0.018 + CGFloat((hVal >> 13) % 16) / 1000.0) * (stage == 3 ? 1.35 : 1.0)
            let scar = jaggedTearPath(center: CGPoint(x: sx, y: sy), rx: sr * 1.3, ry: sr * 0.75, seed: hVal)
            ctx.addPath(scar)
            ctx.setFillColor(CGColor(red: 0.07, green: 0.03, blue: 0.02, alpha: 0.85))
            ctx.fillPath()
            // Glowing ember core on severe hull hits in stage 2 & 3
            if stage >= 2 && i % 2 == 0 {
                let ember = CGRect(x: sx - sr * 0.35, y: sy - sr * 0.25, width: sr * 0.7, height: sr * 0.5)
                ctx.setFillColor(CGColor(red: 0.95, green: 0.42, blue: 0.08, alpha: stage == 3 ? 0.78 : 0.45))
                ctx.fillEllipse(in: ember)
            }
        }
        ctx.restoreGState()

        // 2. Punch REAL transparent jagged holes & shredded cloth gashes through the sails (.destinationOut)
        ctx.saveGState()
        ctx.setBlendMode(.destinationOut)
        ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1.0))
        for tear in holes {
            let holePath = jaggedTearPath(center: tear.center, rx: tear.rx, ry: tear.ry, seed: tear.seed)
            ctx.addPath(holePath)
            ctx.fillPath()
        }
        ctx.restoreGState()

        return ctx.makeImage()
    }

    private struct TearSpec {
        let center: CGPoint
        let rx: CGFloat
        let ry: CGFloat
        let seed: Int
    }

    private static func sailTearSpecs(stage: Int, width: CGFloat, height: CGFloat, seed: Int) -> [TearSpec] {
        let holeCount = stage == 1 ? 5 : (stage == 2 ? 12 : 20)
        var specs: [TearSpec] = []
        for i in 0..<holeCount {
            let hVal = hash(seed &+ i &* 97 &+ stage &* 43)
            let nx = 0.16 + CGFloat(hVal % 68) / 100.0
            // CG y=0 is bottom; sails live in y 0.38...0.88
            let ny = 0.38 + CGFloat((hVal >> 8) % 48) / 100.0
            let baseScale: CGFloat = stage == 1 ? 0.022 : (stage == 2 ? 0.036 : 0.052)
            let rx = width * (baseScale + CGFloat((hVal >> 15) % 18) / 1000.0)
            let ry = height * (baseScale * 1.15 + CGFloat((hVal >> 20) % 22) / 1000.0)
            specs.append(TearSpec(center: CGPoint(x: width * nx, y: height * ny), rx: rx, ry: ry, seed: hVal))
        }
        return specs
    }

    private static func jaggedTearPath(center: CGPoint, rx: CGFloat, ry: CGFloat, seed: Int) -> CGPath {
        let path = CGMutablePath()
        let vertices = 11
        for i in 0..<vertices {
            let angle = (CGFloat(i) / CGFloat(vertices)) * .pi * 2.0
            let hVal = hash(seed &+ i &* 59)
            let jitter = 0.58 + CGFloat(hVal % 75) / 100.0
            let px = center.x + cos(angle) * rx * jitter
            let py = center.y + sin(angle) * ry * jitter
            if i == 0 { path.move(to: CGPoint(x: px, y: py)) } else { path.addLine(to: CGPoint(x: px, y: py)) }
        }
        path.closeSubpath()
        return path
    }

    private static func hash(_ x: Int) -> Int {
        var v = UInt64(bitPattern: Int64(x)) &* 6364136223846793005 &+ 1442695040888963407
        v ^= v >> 33
        return Int(v & 0x7FFF_FFFF)
    }
}

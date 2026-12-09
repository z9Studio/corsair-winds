import SwiftUI

/// Deterministic hand-torn deckled parchment contour with small V-notches like Corsair Winds.
public struct TornParchmentShape: Shape {
    public var seed: Int
    public var notchDepth: CGFloat
    public var tornEdges: Edge.Set

    public init(seed: Int = 1, notchDepth: CGFloat = 5.0, tornEdges: Edge.Set = .all) {
        self.seed = seed
        self.notchDepth = notchDepth
        self.tornEdges = tornEdges
    }

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        guard w > 12, h > 12 else { return Path(rect) }

        let topPts = edgePoints(start: CGPoint(x: rect.minX, y: rect.minY), end: CGPoint(x: rect.maxX, y: rect.minY), inward: CGVector(dx: 0, dy: 1), enabled: tornEdges.contains(.top), salt: seed &* 31 &+ 1)
        let rightPts = edgePoints(start: CGPoint(x: rect.maxX, y: rect.minY), end: CGPoint(x: rect.maxX, y: rect.maxY), inward: CGVector(dx: -1, dy: 0), enabled: tornEdges.contains(.trailing), salt: seed &* 31 &+ 2)
        let bottomPts = edgePoints(start: CGPoint(x: rect.maxX, y: rect.maxY), end: CGPoint(x: rect.minX, y: rect.maxY), inward: CGVector(dx: 0, dy: -1), enabled: tornEdges.contains(.bottom), salt: seed &* 31 &+ 3)
        let leftPts = edgePoints(start: CGPoint(x: rect.minX, y: rect.maxY), end: CGPoint(x: rect.minX, y: rect.minY), inward: CGVector(dx: 1, dy: 0), enabled: tornEdges.contains(.leading), salt: seed &* 31 &+ 4)

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        for p in topPts { path.addLine(to: p) }
        for p in rightPts { path.addLine(to: p) }
        for p in bottomPts { path.addLine(to: p) }
        for p in leftPts { path.addLine(to: p) }
        path.closeSubpath()
        return path
    }

    private func edgePoints(start: CGPoint, end: CGPoint, inward: CGVector, enabled: Bool, salt: Int) -> [CGPoint] {
        guard enabled else { return [end] }
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = hypot(dx, dy)
        let segments = max(6, min(26, Int(length / 28)))
        var pts: [CGPoint] = []

        for i in 1..<segments {
            let t = CGFloat(i) / CGFloat(segments)
            let hVal = hash(salt &+ i &* 73)
            let wobble = (CGFloat(hVal % 100) / 100.0 - 0.5) * 1.9
            let baseX = start.x + dx * t + inward.dx * wobble
            let baseY = start.y + dy * t + inward.dy * wobble

            // Occasional crisp hand-torn V-nick along the paper edge
            if i > 1 && i < segments - 1 && (hVal % 5 == 0) {
                let nickFrac = 0.012
                let depth = notchDepth * (0.65 + CGFloat((hVal >> 4) % 45) / 100.0)
                let preT = max(0.02, t - nickFrac)
                let postT = min(0.98, t + nickFrac)
                pts.append(CGPoint(x: start.x + dx * preT, y: start.y + dy * preT))
                pts.append(CGPoint(x: baseX + inward.dx * depth, y: baseY + inward.dy * depth))
                pts.append(CGPoint(x: start.x + dx * postT, y: start.y + dy * postT))
            } else {
                pts.append(CGPoint(x: baseX, y: baseY))
            }
        }
        pts.append(end)
        return pts
    }

    private func hash(_ x: Int) -> Int {
        var v = UInt64(bitPattern: Int64(x)) &* 6364136223846793005 &+ 1442695040888963407
        v ^= v >> 33
        return Int(v & 0x7FFF_FFFF)
    }
}

/// Gently arched torn-parchment deck for the bottom Corsair Winds log sheet.
public struct ArchedLogParchmentShape: Shape {
    public var archLift: CGFloat

    public init(archLift: CGFloat = 15) {
        self.archLift = archLift
    }

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        guard w > 40, h > 20 else { return Path(rect) }

        let baseTop = rect.minY + archLift
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: baseTop + 3))

        let steps = 32
        let tearIndices: Set<Int> = [4, 11, 20, 27]
        for i in 1...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let x = rect.minX + w * t
            // Smooth gentle parabolic arch peaking near 44% across
            let arch = sin(t * .pi) * archLift
            let wave = sin(t * 17.0) * 1.1
            let y = baseTop - arch + wave
            if tearIndices.contains(i) {
                path.addLine(to: CGPoint(x: x - 4, y: y))
                path.addLine(to: CGPoint(x: x + 1, y: y + 8.5))
                path.addLine(to: CGPoint(x: x + 5, y: y + 0.5))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Gracefully arched Corsair Winds header scroll ribbon (e.g. "Port Royale").
public struct ArchedScrollBannerShape: Shape {
    public var archLift: CGFloat

    public init(archLift: CGFloat = 9) {
        self.archLift = archLift
    }

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let topLeft = CGPoint(x: rect.minX + 4, y: rect.minY + archLift)
        let topRight = CGPoint(x: rect.maxX - 4, y: rect.minY + archLift)
        let botRight = CGPoint(x: rect.maxX, y: rect.maxY)
        let botLeft = CGPoint(x: rect.minX, y: rect.maxY)

        path.move(to: topLeft)
        path.addQuadCurve(to: topRight, control: CGPoint(x: rect.midX, y: rect.minY - archLift * 0.45))
        path.addQuadCurve(to: botRight, control: CGPoint(x: rect.maxX + 2, y: rect.midY + 2))
        path.addQuadCurve(to: botLeft, control: CGPoint(x: rect.midX, y: rect.maxY - archLift * 1.15))
        path.addQuadCurve(to: topLeft, control: CGPoint(x: rect.minX - 2, y: rect.midY + 2))
        path.closeSubpath()
        return path
    }
}

/// Hand-rolled tapered parchment scroll ribbon silhouette for Corsair Winds buttons.
public struct SlantedScrollRibbonShape: Shape {
    public var slant: CGFloat

    public init(slant: CGFloat = 6) {
        self.slant = slant
    }

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let tl = CGPoint(x: rect.minX + slant, y: rect.minY + 1)
        let tr = CGPoint(x: rect.maxX - 1, y: rect.minY)
        let br = CGPoint(x: rect.maxX - slant, y: rect.maxY - 1)
        let bl = CGPoint(x: rect.minX + 1, y: rect.maxY)

        path.move(to: tl)
        path.addQuadCurve(to: tr, control: CGPoint(x: rect.midX, y: rect.minY - 1.4))
        path.addQuadCurve(to: br, control: CGPoint(x: rect.maxX - slant * 0.35, y: rect.midY))
        path.addQuadCurve(to: bl, control: CGPoint(x: rect.midX, y: rect.maxY + 1.2))
        path.addQuadCurve(to: tl, control: CGPoint(x: rect.minX + slant * 0.35, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

/// Scalloped Baroque pewter oval portrait medallion contour matching Corsair Winds portraits.
public struct BaroqueMirrorFrameShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.5
        let ry = rect.height * 0.5
        let steps = 96

        for i in 0...steps {
            let theta = CGFloat(i) / CGFloat(steps) * .pi * 2.0
            // 6 ornate baroque scrolls + gentle crown crest at top (theta = -pi/2)
            let scroll = 1.0 + 0.055 * cos(6.0 * theta) + 0.03 * cos(2.0 * theta)
            let crownBoost = theta > .pi * 1.25 && theta < .pi * 1.75 ? 0.03 * sin((theta - .pi * 1.25) * 2.0) : 0.0
            let rScale = scroll + crownBoost
            let px = cx + cos(theta) * rx * rScale * 0.93
            let py = cy + sin(theta) * ry * rScale * 0.94
            if i == 0 {
                path.move(to: CGPoint(x: px, y: py))
            } else {
                path.addLine(to: CGPoint(x: px, y: py))
            }
        }
        path.closeSubpath()
        return path
    }
}

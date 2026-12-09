import SwiftUI

/// Iconic Corsair Winds right-edge vertical curled golden parchment hull streamer with bottom-up glossy tube gauge.
public struct VerticalHullScrollView: View {
    let currentHull: Int
    let maxHull: Int

    public init(currentHull: Int, maxHull: Int) {
        self.currentHull = currentHull
        self.maxHull = maxHull
    }

    private var hullRatio: CGFloat {
        min(1.0, max(0.0, CGFloat(max(0, currentHull)) / CGFloat(max(1, maxHull))))
    }

    public var body: some View {
        ZStack {
            backScrollCurls

            HullStreamerShaftShape()
                .fill(
                    LinearGradient(
                        colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.parchmentLight, MaritimeTheme.parchmentMid, MaritimeTheme.scrollGoldBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    BoundedTextureImage("ui_parchment_tex")
                        .opacity(0.38)
                        .blendMode(.multiply)
                        .clipShape(HullStreamerShaftShape())
                )
                .overlay(HullStreamerShaftShape().stroke(MaritimeTheme.inkDark, lineWidth: 1.8))

            hullCapsuleGauge.offset(x: 1.5)
            frontCollarCurls
        }
        .frame(width: 92, height: 440)
        .shadow(color: .black.opacity(0.52), radius: 5, x: -2, y: 3)
        .animation(.easeOut(duration: 0.22), value: currentHull)
        .help("Hull Strength: \(currentHull)/\(maxHull)")
        .allowsHitTesting(false)
    }

    private var hullCapsuleGauge: some View {
        let gaugeW: CGFloat = 15, gaugeH: CGFloat = 278
        return ZStack(alignment: .bottom) {
            Capsule().fill(Color(red: 0.11, green: 0.06, blue: 0.03))
            Rectangle()
                .fill(LinearGradient(colors: gaugeColors(for: hullRatio), startPoint: .leading, endPoint: .trailing))
                .frame(width: gaugeW, height: gaugeH * hullRatio)
            Capsule()
                .fill(LinearGradient(colors: [Color.white.opacity(0.58), Color.white.opacity(0.14)], startPoint: .top, endPoint: .bottom))
                .frame(width: 2.6, height: gaugeH - 16)
                .offset(x: -3.3, y: -8)
        }
        .frame(width: gaugeW, height: gaugeH)
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(MaritimeTheme.inkDark, lineWidth: 1.8))
        .shadow(color: gaugeGlowColor(for: hullRatio).opacity(0.38), radius: 4)
    }

    private func gaugeColors(for ratio: CGFloat) -> [Color] {
        if ratio > 0.50 {
            return [Color(red: 0.54, green: 0.96, blue: 0.34), Color(red: 0.15, green: 0.74, blue: 0.25), Color(red: 0.07, green: 0.44, blue: 0.15)]
        } else if ratio > 0.25 {
            return [Color(red: 1.00, green: 0.87, blue: 0.35), Color(red: 0.93, green: 0.58, blue: 0.12), Color(red: 0.64, green: 0.33, blue: 0.06)]
        }
        return [Color(red: 1.00, green: 0.44, blue: 0.36), Color(red: 0.85, green: 0.15, blue: 0.12), Color(red: 0.48, green: 0.06, blue: 0.05)]
    }

    private func gaugeGlowColor(for ratio: CGFloat) -> Color {
        ratio > 0.50 ? Color(red: 0.26, green: 0.88, blue: 0.34) : (ratio > 0.25 ? MaritimeTheme.amberGlow : MaritimeTheme.crimsonAlert)
    }

    private var backScrollCurls: some View {
        Canvas { ctx, _ in
            let brightGrad = Gradient(colors: [MaritimeTheme.parchmentLight, MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom])
            let foldGrad = Gradient(colors: [MaritimeTheme.scrollGoldBottom, Color(red: 0.62, green: 0.40, blue: 0.13)])

            var topTail = Path()
            topTail.move(to: CGPoint(x: 38, y: 38))
            topTail.addCurve(to: CGPoint(x: 78, y: 8), control1: CGPoint(x: 24, y: 18), control2: CGPoint(x: 56, y: 5))
            topTail.addCurve(to: CGPoint(x: 54, y: 40), control1: CGPoint(x: 74, y: 22), control2: CGPoint(x: 62, y: 30))
            topTail.closeSubpath()
            ctx.fill(topTail, with: .linearGradient(brightGrad, startPoint: CGPoint(x: 30, y: 6), endPoint: CGPoint(x: 76, y: 40)))
            ctx.stroke(topTail, with: .color(MaritimeTheme.inkDark), lineWidth: 1.65)

            var topFold = Path()
            topFold.move(to: CGPoint(x: 68, y: 27))
            topFold.addQuadCurve(to: CGPoint(x: 18, y: 43), control: CGPoint(x: 40, y: 24))
            topFold.addQuadCurve(to: CGPoint(x: 28, y: 57), control: CGPoint(x: 15, y: 52))
            topFold.addQuadCurve(to: CGPoint(x: 64, y: 46), control: CGPoint(x: 48, y: 46))
            topFold.closeSubpath()
            ctx.fill(topFold, with: .linearGradient(foldGrad, startPoint: CGPoint(x: 18, y: 26), endPoint: CGPoint(x: 68, y: 57)))
            ctx.stroke(topFold, with: .color(MaritimeTheme.inkDark), lineWidth: 1.65)

            var botFold = Path()
            botFold.move(to: CGPoint(x: 25, y: 384))
            botFold.addQuadCurve(to: CGPoint(x: 75, y: 398), control: CGPoint(x: 54, y: 383))
            botFold.addQuadCurve(to: CGPoint(x: 64, y: 413), control: CGPoint(x: 78, y: 408))
            botFold.addQuadCurve(to: CGPoint(x: 28, y: 400), control: CGPoint(x: 44, y: 412))
            botFold.closeSubpath()
            ctx.fill(botFold, with: .linearGradient(foldGrad, startPoint: CGPoint(x: 25, y: 383), endPoint: CGPoint(x: 75, y: 413)))
            ctx.stroke(botFold, with: .color(MaritimeTheme.inkDark), lineWidth: 1.65)

            var botTail = Path()
            botTail.move(to: CGPoint(x: 36, y: 402))
            botTail.addCurve(to: CGPoint(x: 72, y: 424), control1: CGPoint(x: 14, y: 422), control2: CGPoint(x: 46, y: 438))
            botTail.addCurve(to: CGPoint(x: 52, y: 405), control1: CGPoint(x: 66, y: 413), control2: CGPoint(x: 58, y: 412))
            botTail.closeSubpath()
            ctx.fill(botTail, with: .linearGradient(brightGrad, startPoint: CGPoint(x: 20, y: 402), endPoint: CGPoint(x: 72, y: 434)))
            ctx.stroke(botTail, with: .color(MaritimeTheme.inkDark), lineWidth: 1.65)
        }
    }

    private var frontCollarCurls: some View {
        Canvas { ctx, _ in
            let grad = Gradient(colors: [MaritimeTheme.parchmentLight, MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom])
            drawCollarRibbon(ctx: ctx, yTop: 50, yBot: 70, curlRight: true, grad: grad)
            drawCollarRibbon(ctx: ctx, yTop: 367, yBot: 387, curlRight: false, grad: grad)
        }
    }

    private func drawCollarRibbon(ctx: GraphicsContext, yTop: CGFloat, yBot: CGFloat, curlRight: Bool, grad: Gradient) {
        var band = Path()
        band.move(to: CGPoint(x: 22, y: yTop + (curlRight ? 4 : 0)))
        band.addQuadCurve(to: CGPoint(x: 70, y: yTop + (curlRight ? 0 : 4)), control: CGPoint(x: 46, y: yTop - 4))
        band.addQuadCurve(to: CGPoint(x: 68, y: yBot - (curlRight ? 2 : 0)), control: CGPoint(x: 74, y: (yTop + yBot) * 0.5))
        band.addQuadCurve(to: CGPoint(x: 23, y: yBot), control: CGPoint(x: 46, y: yBot - 3))
        band.addQuadCurve(to: CGPoint(x: 22, y: yTop + (curlRight ? 4 : 0)), control: CGPoint(x: 18, y: (yTop + yBot) * 0.5))
        band.closeSubpath()
        ctx.fill(band, with: .linearGradient(grad, startPoint: CGPoint(x: 20, y: yTop), endPoint: CGPoint(x: 70, y: yBot)))
        ctx.stroke(band, with: .color(MaritimeTheme.inkDark), lineWidth: 1.7)
        let spiral = Path(ellipseIn: CGRect(x: (curlRight ? 66 : 26) - 4.5, y: (yTop + yBot) * 0.5 - 4.5, width: 9, height: 9))
        ctx.fill(spiral, with: .color(Color(red: 0.58, green: 0.38, blue: 0.12)))
        ctx.stroke(spiral, with: .color(MaritimeTheme.inkDark), lineWidth: 1.3)
    }
}

private struct HullStreamerShaftShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let topY: CGFloat = 66, botY: CGFloat = 372, steps = 24
        let leftNicks: Set<Int> = [6, 17], rightNicks: Set<Int> = [9, 19]
        p.move(to: CGPoint(x: 29.5, y: topY))
        p.addLine(to: CGPoint(x: 63.5, y: topY))
        for i in 1...steps {
            let t = CGFloat(i) / CGFloat(steps)
            p.addLine(to: CGPoint(x: 63.5 + sin(t * .pi) * 2.0 - (rightNicks.contains(i) ? 3.2 : 0), y: topY + (botY - topY) * t))
        }
        for i in (0...steps).reversed() {
            let t = CGFloat(i) / CGFloat(steps)
            p.addLine(to: CGPoint(x: 29.5 + sin(t * .pi) * 2.0 + (leftNicks.contains(i) ? 3.2 : 0), y: topY + (botY - topY) * t))
        }
        p.closeSubpath()
        return p
    }
}

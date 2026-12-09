import SwiftUI

/// Iconic Corsair Winds top-right Sea Chart emblem: carved ship's wheel & 8-point brass compass rose,
/// coiled hemp rope accents, cutlass beneath the lower curl, and hand-inked parchment speed scroll.
public struct CompassSpeedScrollView: View {
    @Binding var isFastSailing: Bool

    public init(isFastSailing: Binding<Bool>) {
        self._isFastSailing = isFastSailing
    }

    public var body: some View {
        Button {
            isFastSailing.toggle()
        } label: {
            ZStack {
                ArtImageView("ui_cutlass", fallbackSymbol: "bolt.horizontal.fill", contentMode: .fit)
                    .frame(width: 174, height: 42)
                    .rotationEffect(.degrees(-5))
                    .offset(x: 20, y: 42)
                    .shadow(color: .black.opacity(0.6), radius: 4, y: 3)
                    .allowsHitTesting(false)

                scrollSheet
                    .frame(width: 188, height: 106)
                    .offset(x: 24, y: -5)

                compassWheelEmblem
                    .frame(width: 86, height: 86)
                    .offset(x: -74, y: -6)
            }
            .frame(width: 240, height: 128)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .keyboardShortcut(.space, modifiers: [])
        .animation(.easeOut(duration: 0.2), value: isFastSailing)
        .help("Press Space to toggle sailing speed")
    }

    private var scrollSheet: some View {
        let shape = CurledSpeedScrollShape()
        return ZStack {
            LinearGradient(
                colors: isFastSailing
                    ? [MaritimeTheme.parchmentLight, MaritimeTheme.scrollGoldTop.opacity(0.72), MaritimeTheme.parchmentDark]
                    : [MaritimeTheme.parchmentLight, MaritimeTheme.parchmentMid, MaritimeTheme.parchmentDark],
                startPoint: .top,
                endPoint: .bottom
            )
            .overlay(BoundedTextureImage("ui_parchment_tex").opacity(0.42).blendMode(.multiply))
            .clipShape(shape)

            Canvas { ctx, size in
                let w = size.width, h = size.height
                ctx.stroke(shape.path(in: CGRect(origin: .zero, size: size)), with: .color(MaritimeTheme.inkDark), lineWidth: 1.8)

                let rollGrad = Gradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.parchmentDark, Color(red: 0.58, green: 0.41, blue: 0.18)])
                for (rx, ry) in [(CGFloat(8), CGFloat(2)), (CGFloat(10), h - 12)] {
                    let roll = Path(roundedRect: CGRect(x: rx, y: ry, width: w - rx - 8, height: 10), cornerRadius: 5)
                    ctx.fill(roll, with: .linearGradient(rollGrad, startPoint: CGPoint(x: 0, y: ry), endPoint: CGPoint(x: 0, y: ry + 10)))
                    ctx.stroke(roll, with: .color(MaritimeTheme.inkDark), lineWidth: 1.35)
                    let spiral = Path(ellipseIn: CGRect(x: w - 14.5, y: ry + 1.5, width: 7, height: 7))
                    ctx.fill(spiral, with: .color(Color(red: 0.52, green: 0.36, blue: 0.14)))
                    ctx.stroke(spiral, with: .color(MaritimeTheme.inkDark), lineWidth: 1.1)
                }

                for idx in 0..<7 {
                    let strand = Path(ellipseIn: CGRect(x: 11, y: 17 + CGFloat(idx) * 11.2, width: 8.5, height: 12.5))
                    ctx.fill(strand, with: .color(Color(red: 0.77, green: 0.62, blue: 0.36)))
                    ctx.stroke(strand, with: .color(MaritimeTheme.inkDark.opacity(0.88)), lineWidth: 1.15)
                }
            }
            .allowsHitTesting(false)

            VStack(spacing: 1) {
                Text("Press SPACE").font(.custom("Baskerville-BoldItalic", size: 13.5)).foregroundStyle(MaritimeTheme.inkDark)
                Text("to change").font(.custom("Baskerville-Italic", size: 12.5)).foregroundStyle(MaritimeTheme.inkDark)
                Text("sailing speed.").font(.custom("Baskerville-Italic", size: 12.5)).foregroundStyle(MaritimeTheme.inkDark)
                Text(isFastSailing ? "Speed: Fast (2x)" : "Speed: Classic (1x)")
                    .font(MaritimeTheme.bodyFont(10.8, weight: .bold))
                    .foregroundStyle(isFastSailing ? MaritimeTheme.inkCrimson : MaritimeTheme.inkMuted)
                    .padding(.top, 2)
            }
            .multilineTextAlignment(.center)
            .padding(.leading, 26)
            .padding(.trailing, 10)
        }
        .shadow(color: .black.opacity(0.55), radius: 6, y: 4)
    }

    private var compassWheelEmblem: some View {
        Canvas { ctx, size in
            drawCompassWheel(ctx: ctx, size: size)
        }
        .shadow(color: .black.opacity(0.58), radius: 5, y: 3)
        .allowsHitTesting(false)
    }

    private func drawCompassWheel(ctx: GraphicsContext, size: CGSize) {
        let c = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        let spin: CGFloat = isFastSailing ? (.pi / 8.0) : 0.0

        for i in 0..<8 {
            let a: CGFloat = CGFloat(i) * (.pi / 4.0) + spin
            let p1 = CGPoint(x: c.x + cos(a) * 16.0, y: c.y + sin(a) * 16.0)
            let p2 = CGPoint(x: c.x + cos(a) * 39.0, y: c.y + sin(a) * 39.0)
            var spoke = Path()
            spoke.move(to: p1)
            spoke.addLine(to: p2)
            ctx.stroke(spoke, with: .color(MaritimeTheme.inkDark), style: StrokeStyle(lineWidth: 6.4, lineCap: .round))
            ctx.stroke(spoke, with: .color(MaritimeTheme.woodPlankLight), style: StrokeStyle(lineWidth: 3.8, lineCap: .round))
            let kx: CGFloat = c.x + cos(a) * 38.0 - 3.3
            let ky: CGFloat = c.y + sin(a) * 38.0 - 3.3
            let knob = Path(ellipseIn: CGRect(x: kx, y: ky, width: 6.6, height: 6.6))
            ctx.fill(knob, with: .color(MaritimeTheme.brassGold))
            ctx.stroke(knob, with: .color(MaritimeTheme.inkDark), lineWidth: 1.1)
        }

        let ropeColor = Color(red: 0.78, green: 0.63, blue: 0.37)
        for i in 0..<18 {
            let a: CGFloat = CGFloat(i) * (.pi * 2.0 / 18.0)
            let bx: CGFloat = c.x + cos(a) * 27.5 - 3.4
            let by: CGFloat = c.y + sin(a) * 27.5 - 3.4
            let bead = Path(ellipseIn: CGRect(x: bx, y: by, width: 6.8, height: 6.8))
            ctx.fill(bead, with: .color(ropeColor))
            ctx.stroke(bead, with: .color(MaritimeTheme.inkDark.opacity(0.85)), lineWidth: 1.0)
        }

        let outerRim = Path(ellipseIn: CGRect(x: c.x - 25, y: c.y - 25, width: 50, height: 50))
        ctx.fill(outerRim, with: .color(MaritimeTheme.woodPlankDark))
        ctx.stroke(outerRim, with: .color(MaritimeTheme.inkDark), lineWidth: 2.0)
        let dial = Path(ellipseIn: CGRect(x: c.x - 19.5, y: c.y - 19.5, width: 39, height: 39))
        ctx.fill(dial, with: .color(MaritimeTheme.parchmentMid))
        ctx.stroke(dial, with: .color(MaritimeTheme.brassGold), lineWidth: 1.8)

        drawCompassPoints(ctx: ctx, center: c, isDiagonal: true)
        drawCompassPoints(ctx: ctx, center: c, isDiagonal: false)

        let hub = Path(ellipseIn: CGRect(x: c.x - 3.2, y: c.y - 3.2, width: 6.4, height: 6.4))
        ctx.fill(hub, with: .color(MaritimeTheme.brassBright))
        ctx.stroke(hub, with: .color(MaritimeTheme.inkDark), lineWidth: 1.1)
    }

    private func drawCompassPoints(ctx: GraphicsContext, center c: CGPoint, isDiagonal: Bool) {
        let tipR: CGFloat = isDiagonal ? 13.5 : 18.5
        let sideR: CGFloat = isDiagonal ? 3.6 : 4.8
        let offset: CGFloat = isDiagonal ? (.pi * 0.25) : 0.0
        let darkBrass = Color(red: 0.54, green: 0.36, blue: 0.11)

        for dir in 0..<4 {
            let baseAngle: CGFloat = CGFloat(dir) * (.pi * 0.5) + offset - (.pi * 0.5)
            let tip = CGPoint(x: c.x + cos(baseAngle) * tipR, y: c.y + sin(baseAngle) * tipR)
            let left = CGPoint(x: c.x + cos(baseAngle - .pi * 0.25) * sideR, y: c.y + sin(baseAngle - .pi * 0.25) * sideR)
            let right = CGPoint(x: c.x + cos(baseAngle + .pi * 0.25) * sideR, y: c.y + sin(baseAngle + .pi * 0.25) * sideR)

            var leftHalf = Path(); leftHalf.move(to: c); leftHalf.addLine(to: left); leftHalf.addLine(to: tip); leftHalf.closeSubpath()
            var rightHalf = Path(); rightHalf.move(to: c); rightHalf.addLine(to: tip); rightHalf.addLine(to: right); rightHalf.closeSubpath()
            let highlightNorth = (!isDiagonal && dir == 0 && isFastSailing)
            ctx.fill(leftHalf, with: .color(highlightNorth ? MaritimeTheme.crimsonAlert : MaritimeTheme.brassBright))
            ctx.fill(rightHalf, with: .color(highlightNorth ? MaritimeTheme.inkCrimson : darkBrass))
            ctx.stroke(leftHalf, with: .color(MaritimeTheme.inkDark), lineWidth: 0.9)
            ctx.stroke(rightHalf, with: .color(MaritimeTheme.inkDark), lineWidth: 0.9)
        }
    }
}

private struct CurledSpeedScrollShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 10, y: 6))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - 10, y: 5), control: CGPoint(x: rect.midX, y: 1))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - 8, y: rect.maxY - 6), control: CGPoint(x: rect.maxX - 2, y: rect.midY))
        p.addQuadCurve(to: CGPoint(x: 12, y: rect.maxY - 5), control: CGPoint(x: rect.midX, y: rect.maxY - 1))
        p.addQuadCurve(to: CGPoint(x: 10, y: 6), control: CGPoint(x: 16, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

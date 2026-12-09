import SwiftUI
import CorsairWindsMedia

/// Aspect-fill texture rendered strictly inside its own Canvas bounds (never inflates layout or hitboxes).
public struct BoundedTextureImage: View {
    let key: String

    public init(_ key: String) {
        self.key = key
    }

    public var body: some View {
        Canvas { ctx, size in
            guard size.width > 0, size.height > 0, let nsImage = ArtCatalog.image(named: key) else { return }
            let iw = max(1, nsImage.size.width)
            let ih = max(1, nsImage.size.height)
            let scale = max(size.width / iw, size.height / ih)
            let dw = iw * scale
            let dh = ih * scale
            let rect = CGRect(x: (size.width - dw) * 0.5, y: (size.height - dh) * 0.5, width: dw, height: dh)
            ctx.draw(Image(nsImage: nsImage), in: rect)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Multi-pass hand-inked outline + carved shadow display text (Corsair Winds MENU / SET SAIL / Title style).
public struct OutlinedNauticalText<Fill: ShapeStyle>: View {
    let text: String
    let font: Font
    let fill: Fill
    let outlineColor: Color
    let outlineWidth: CGFloat
    let tracking: CGFloat

    public init(
        _ text: String,
        font: Font,
        fill: Fill,
        outlineColor: Color = MaritimeTheme.inkDark,
        outlineWidth: CGFloat = 1.6,
        tracking: CGFloat = 0.8
    ) {
        self.text = text
        self.font = font
        self.fill = fill
        self.outlineColor = outlineColor
        self.outlineWidth = outlineWidth
        self.tracking = tracking
    }

    public var body: some View {
        ZStack {
            outlineCopy(dx: -outlineWidth, dy: -outlineWidth)
            outlineCopy(dx: outlineWidth, dy: -outlineWidth)
            outlineCopy(dx: -outlineWidth, dy: outlineWidth)
            outlineCopy(dx: outlineWidth, dy: outlineWidth)
            outlineCopy(dx: 0, dy: outlineWidth * 1.2)
            Text(text)
                .font(font)
                .tracking(tracking)
                .foregroundStyle(fill)
        }
        .shadow(color: .black.opacity(0.65), radius: 2.5, x: 0, y: 2)
    }

    private func outlineCopy(dx: CGFloat, dy: CGFloat) -> some View {
        Text(text)
            .font(font)
            .tracking(tracking)
            .foregroundStyle(outlineColor)
            .offset(x: dx, y: dy)
            .accessibilityHidden(true)
    }
}

/// Real hand-painted weathered oak/mahogany plank backdrop with plank-seam bevels.
public struct PaintedWoodPlankBackground: View {
    var darken: Double = 0.22

    public init(darken: Double = 0.22) {
        self.darken = darken
    }

    public var body: some View {
        ZStack {
            BoundedTextureImage("ui_wood_planks")
            Color.black.opacity(darken)
            LinearGradient(
                colors: [Color.black.opacity(0.24), .clear, Color.black.opacity(0.32)],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
}

/// Chunky segmented timber-plank border around Corsair Winds dialogs (vertical planks top/bottom, horizontal sides).
public struct PlankedTimberFrameBackground: View {
    public init() {}

    public var body: some View {
        ZStack {
            BoundedTextureImage("ui_wood_planks")
            Color.black.opacity(0.18)
            Canvas { ctx, size in
                let seamColor = Color.black.opacity(0.58)
                let highlightColor = Color(red: 0.78, green: 0.56, blue: 0.30).opacity(0.28)
                let plankStep: CGFloat = 18

                // Vertical plank joint notches along top & bottom timber beams
                var x: CGFloat = plankStep
                while x < size.width - 6 {
                    let topSeam = Path { p in
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: 14))
                    }
                    let botSeam = Path { p in
                        p.move(to: CGPoint(x: x, y: size.height - 14))
                        p.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    ctx.stroke(topSeam, with: .color(seamColor), lineWidth: 1.4)
                    ctx.stroke(botSeam, with: .color(seamColor), lineWidth: 1.4)
                    let hi = Path { p in
                        p.move(to: CGPoint(x: x + 1.5, y: 1))
                        p.addLine(to: CGPoint(x: x + 1.5, y: 13))
                    }
                    ctx.stroke(hi, with: .color(highlightColor), lineWidth: 1.0)
                    x += plankStep
                }

                // Horizontal plank seams along left & right side timber beams
                var y: CGFloat = plankStep
                while y < size.height - 6 {
                    let leftSeam = Path { p in
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: 14, y: y))
                    }
                    let rightSeam = Path { p in
                        p.move(to: CGPoint(x: size.width - 14, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    ctx.stroke(leftSeam, with: .color(seamColor), lineWidth: 1.4)
                    ctx.stroke(rightSeam, with: .color(seamColor), lineWidth: 1.4)
                    y += plankStep
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(MaritimeTheme.inkDark, lineWidth: 2.2)
        )
        .shadow(color: .black.opacity(0.68), radius: 14, y: 6)
    }
}

/// Hand-drawn curled vertical parchment scroll arrow button matching Corsair Winds log arrows.
public struct HandDrawnScrollArrowButton: View {
    let pointsUp: Bool
    let enabled: Bool
    let action: () -> Void

    public init(pointsUp: Bool, enabled: Bool, action: @escaping () -> Void) {
        self.pointsUp = pointsUp
        self.enabled = enabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                Canvas { ctx, size in
                    // Slightly wavy hand-drawn vertical parchment curl tab
                    var scroll = Path()
                    scroll.move(to: CGPoint(x: 3, y: 3))
                    scroll.addQuadCurve(to: CGPoint(x: size.width - 3, y: 2), control: CGPoint(x: size.width * 0.5, y: 0))
                    scroll.addQuadCurve(to: CGPoint(x: size.width - 2, y: size.height - 3), control: CGPoint(x: size.width, y: size.height * 0.52))
                    scroll.addQuadCurve(to: CGPoint(x: 2, y: size.height - 2), control: CGPoint(x: size.width * 0.48, y: size.height))
                    scroll.addQuadCurve(to: CGPoint(x: 3, y: 3), control: CGPoint(x: 0.5, y: size.height * 0.48))
                    scroll.closeSubpath()

                    ctx.fill(scroll, with: .linearGradient(
                        Gradient(colors: [MaritimeTheme.parchmentLight, MaritimeTheme.parchmentDark]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: size.height)
                    ))
                    ctx.stroke(scroll, with: .color(MaritimeTheme.inkDark), lineWidth: 1.4)

                    // Hand-painted cobalt-blue arrow stroke inside
                    var arrow = Path()
                    let midX = size.width * 0.5
                    if pointsUp {
                        arrow.move(to: CGPoint(x: midX, y: 7))
                        arrow.addLine(to: CGPoint(x: midX - 5.5, y: 15))
                        arrow.addLine(to: CGPoint(x: midX - 1.5, y: 15))
                        arrow.addLine(to: CGPoint(x: midX - 1.5, y: size.height - 7))
                        arrow.addLine(to: CGPoint(x: midX + 2.2, y: size.height - 7))
                        arrow.addLine(to: CGPoint(x: midX + 2.2, y: 15))
                        arrow.addLine(to: CGPoint(x: midX + 5.5, y: 15))
                        arrow.closeSubpath()
                    } else {
                        arrow.move(to: CGPoint(x: midX, y: size.height - 7))
                        arrow.addLine(to: CGPoint(x: midX - 5.5, y: size.height - 15))
                        arrow.addLine(to: CGPoint(x: midX - 1.5, y: size.height - 15))
                        arrow.addLine(to: CGPoint(x: midX - 1.5, y: 7))
                        arrow.addLine(to: CGPoint(x: midX + 2.2, y: 7))
                        arrow.addLine(to: CGPoint(x: midX + 2.2, y: size.height - 15))
                        arrow.addLine(to: CGPoint(x: midX + 5.5, y: size.height - 15))
                        arrow.closeSubpath()
                    }
                    ctx.fill(arrow, with: .linearGradient(
                        Gradient(colors: [MaritimeTheme.scrollBlueTop, MaritimeTheme.scrollBlueBottom]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: 0, y: size.height)
                    ))
                    ctx.stroke(arrow, with: .color(MaritimeTheme.inkDark), lineWidth: 1.1)
                }
                Color.white.opacity(0.001)
            }
            .frame(width: 26, height: 35)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .opacity(enabled ? 1.0 : 0.35)
        .disabled(!enabled)
    }
}

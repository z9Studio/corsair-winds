import SwiftUI

/// Classic Corsair Winds torn parchment sheet framed inside chunky notched timber planks.
public struct WoodParchmentBox<Content: View>: View {
    let padding: CGFloat
    let seed: Int
    let content: Content

    public init(padding: CGFloat = 16, seed: Int = 7, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.seed = seed
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    BoundedTextureImage("ui_parchment_tex")
                    LinearGradient(
                        colors: [MaritimeTheme.parchmentLight.opacity(0.28), MaritimeTheme.parchmentMid.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .clipShape(TornParchmentShape(seed: seed, notchDepth: 5.5))
                .overlay(
                    TornParchmentShape(seed: seed, notchDepth: 5.5)
                        .stroke(MaritimeTheme.inkDark.opacity(0.85), lineWidth: 1.5)
                )
                .allowsHitTesting(false)
            )
            .padding(11)
            .background(PlankedTimberFrameBackground().allowsHitTesting(false))
    }
}

/// Hand-painted arched parchment scroll banner (Port Royale, Select your CHARACTER, dialog titles).
public struct ScrollRibbonHeader: View {
    let title: String
    var fontSize: CGFloat = 18
    var minWidth: CGFloat = 200
    var arched: Bool = true

    public init(title: String, fontSize: CGFloat = 18, minWidth: CGFloat = 200, arched: Bool = true) {
        self.title = title
        self.fontSize = fontSize
        self.minWidth = minWidth
        self.arched = arched
    }

    public var body: some View {
        if arched {
            let dims = ArchedBannerTextView.bannerDimensions(title: title, fontSize: fontSize, minWidth: minWidth)
            ArchedBannerTextView(
                title: title,
                fontSize: fontSize,
                bannerWidth: dims.width,
                bannerHeight: dims.height
            )
        } else {
            ZStack {
                SlantedScrollRibbonShape(slant: 6)
                    .fill(
                        LinearGradient(
                            colors: [MaritimeTheme.parchmentLight, MaritimeTheme.parchmentMid, MaritimeTheme.parchmentDark],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        BoundedTextureImage("ui_parchment_tex")
                            .opacity(0.35)
                            .clipShape(SlantedScrollRibbonShape(slant: 6))
                    )
                    .overlay(SlantedScrollRibbonShape(slant: 6).stroke(MaritimeTheme.inkDark, lineWidth: 1.4))

                Text(title)
                    .font(MaritimeTheme.displayFont(fontSize, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkDark)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 5)
            }
            .frame(minWidth: minWidth)
            .fixedSize(horizontal: true, vertical: true)
            .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
        }
    }
}

/// Hand-rolled slanted Corsair Winds parchment scroll button (zero iOS capsules).
public struct ScrollButtonStyle: ButtonStyle {
    public enum Variant { case gold, skyBlue, crimson, parchment }
    let variant: Variant
    let compact: Bool

    public init(_ variant: Variant = .gold, compact: Bool = false) {
        self.variant = variant
        self.compact = compact
    }

    public func makeBody(configuration: Configuration) -> some View {
        ScrollButtonBody(variant: variant, compact: compact, isPressed: configuration.isPressed, label: configuration.label)
    }
}

private struct ScrollButtonBody<Label: View>: View {
    @Environment(\.isEnabled) private var isEnabled
    let variant: ScrollButtonStyle.Variant
    let compact: Bool
    let isPressed: Bool
    let label: Label

    var body: some View {
        label
            .font(MaritimeTheme.displayFont(compact ? 12 : 13, weight: .bold))
            .foregroundStyle(variant == .crimson ? Color(red: 1.0, green: 0.96, blue: 0.88) : MaritimeTheme.inkDark)
            .padding(.horizontal, compact ? 10 : 20)
            .padding(.vertical, compact ? 3 : 6)
            .background(
                ZStack {
                    GeometryReader { geo in
                        let curl: CGFloat = compact ? 7 : 10
                        scrollCurl(width: curl, height: curl).position(x: 4, y: geo.size.height - 4)
                        scrollCurl(width: curl, height: curl).position(x: geo.size.width - 4, y: 5)
                    }
                    SlantedScrollRibbonShape(slant: 6)
                        .fill(fillGradient)
                        .overlay(
                            BoundedTextureImage("ui_parchment_tex")
                                .opacity(variant == .crimson ? 0.14 : 0.28)
                                .blendMode(.multiply)
                                .clipShape(SlantedScrollRibbonShape(slant: 6))
                        )
                        .overlay(SlantedScrollRibbonShape(slant: 6).stroke(MaritimeTheme.inkDark.opacity(0.9), lineWidth: 1.45))
                        .overlay(SlantedScrollRibbonShape(slant: 6).stroke(Color.white.opacity(0.32), lineWidth: 0.8).padding(1.6))
                }
                .allowsHitTesting(false)
            )
            .contentShape(Rectangle())
            .shadow(color: .black.opacity(isEnabled ? 0.36 : 0.15), radius: 3, y: 2)
            .saturation(isEnabled ? 1.0 : 0.4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .opacity(isEnabled ? (isPressed ? 0.88 : 1.0) : 0.48)
    }

    private func scrollCurl(width: CGFloat, height: CGFloat) -> some View {
        Circle().fill(curlColor).frame(width: width, height: height).overlay(Circle().stroke(MaritimeTheme.inkDark, lineWidth: 1.2))
    }

    private var curlColor: Color {
        switch variant {
        case .gold: return Color(red: 0.72, green: 0.45, blue: 0.11)
        case .skyBlue: return Color(red: 0.22, green: 0.46, blue: 0.74)
        case .crimson: return Color(red: 0.42, green: 0.06, blue: 0.05)
        case .parchment: return Color(red: 0.66, green: 0.56, blue: 0.36)
        }
    }

    private var fillGradient: LinearGradient {
        switch variant {
        case .gold: return LinearGradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom], startPoint: .top, endPoint: .bottom)
        case .skyBlue: return LinearGradient(colors: [MaritimeTheme.scrollBlueTop, MaritimeTheme.scrollBlueBottom], startPoint: .top, endPoint: .bottom)
        case .crimson: return LinearGradient(colors: [MaritimeTheme.crimsonAlert, MaritimeTheme.inkCrimson], startPoint: .top, endPoint: .bottom)
        case .parchment: return LinearGradient(colors: [MaritimeTheme.parchmentLight, MaritimeTheme.parchmentDark], startPoint: .top, endPoint: .bottom)
        }
    }
}

/// Ornate scalloped Baroque pewter portrait medallion with curled golden lower scrolls (Corsair Winds style).
public struct OvalPortraitFrame: View {
    let artKey: String
    var width: CGFloat = 132
    var height: CGFloat = 152
    var isSelected: Bool = false
    var showBottomScrolls: Bool = true

    public var body: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                BaroqueMirrorFrameShape()
                    .fill(LinearGradient(
                        colors: isSelected
                            ? [MaritimeTheme.brassBright, MaritimeTheme.brassGold, Color(red: 0.52, green: 0.36, blue: 0.12)]
                            : [Color(red: 0.56, green: 0.55, blue: 0.62), Color(red: 0.31, green: 0.30, blue: 0.38), Color(red: 0.18, green: 0.17, blue: 0.22)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: width + 32, height: height + 28)
                    .overlay(BaroqueMirrorFrameShape().stroke(MaritimeTheme.inkDark, lineWidth: 2.2))
                    .overlay(BaroqueMirrorFrameShape().stroke(Color.white.opacity(isSelected ? 0.45 : 0.24), lineWidth: 1.1).padding(3))
                    .shadow(color: isSelected ? MaritimeTheme.brassBright.opacity(0.65) : .black.opacity(0.62), radius: isSelected ? 12 : 6, y: 4)

                BoundedTextureImage(artKey)
                    .frame(width: width, height: height).clipShape(Ellipse())
                    .overlay(Ellipse().stroke(MaritimeTheme.inkDark, lineWidth: 2.2))
            }

            if showBottomScrolls {
                HStack(spacing: width * 0.48) {
                    curledCornerScroll(mirrored: false)
                    curledCornerScroll(mirrored: true)
                }
                .offset(y: 7)
            }
        }
        .allowsHitTesting(false)
    }

    private func curledCornerScroll(mirrored: Bool) -> some View {
        Canvas { ctx, size in
            var ribbon = Path()
            ribbon.move(to: CGPoint(x: size.width - 2, y: 8))
            ribbon.addQuadCurve(to: CGPoint(x: 9, y: 4), control: CGPoint(x: size.width * 0.45, y: 1))
            ribbon.addQuadCurve(to: CGPoint(x: 3, y: size.height - 7), control: CGPoint(x: 1, y: size.height * 0.5))
            ribbon.addQuadCurve(to: CGPoint(x: size.width - 4, y: size.height - 5), control: CGPoint(x: size.width * 0.5, y: size.height + 1))
            ribbon.addQuadCurve(to: CGPoint(x: size.width - 2, y: 8), control: CGPoint(x: size.width, y: size.height * 0.55))
            ribbon.closeSubpath()

            ctx.fill(ribbon, with: .linearGradient(
                Gradient(colors: [MaritimeTheme.parchmentLight, MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: 0, y: size.height)
            ))
            ctx.stroke(ribbon, with: .color(MaritimeTheme.inkDark), lineWidth: 1.5)

            // Graceful hand-inked spiral scroll curl at outer end
            var spiral = Path()
            spiral.move(to: CGPoint(x: 5, y: size.height - 7))
            spiral.addCurve(
                to: CGPoint(x: 14, y: size.height - 13),
                control1: CGPoint(x: 7, y: size.height - 17),
                control2: CGPoint(x: 15, y: size.height - 16)
            )
            spiral.addQuadCurve(to: CGPoint(x: 10, y: size.height - 10), control: CGPoint(x: 12, y: size.height - 9))
            ctx.stroke(spiral, with: .color(MaritimeTheme.inkDark.opacity(0.85)), lineWidth: 1.3)
        }
        .frame(width: 30, height: 28)
        .scaleEffect(x: mirrored ? -1 : 1, y: 1)
        .shadow(color: .black.opacity(0.45), radius: 3, y: 2)
    }
}
